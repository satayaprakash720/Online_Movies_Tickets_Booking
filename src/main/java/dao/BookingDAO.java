package dao;

import model.Booking;
import model.Movie;
import util.DBConnection;
import util.Validation;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class BookingDAO {

    public static Connection getConnection() throws SQLException {
        return DBConnection.getConnection();
    }

    // ==================== READ ====================

    public List<String> getShowDates(int movieId) {
        return new ShowtimeDAO().getShowDatesByMovie(movieId);
    }

    public List<String> getShowTimes(int movieId, String showDate) {
        return new ShowtimeDAO().getShowTimesByMovieAndDate(movieId, showDate);
    }

    public int getShowtimeId(int movieId, String showDate, String showTime, String theater) {
        return new ShowtimeDAO().getShowtimeId(movieId, showDate, showTime, theater);
    }

    public List<String> getOccupiedSeats(int movieId, String showDate, String showTime, String theater) {
        return new ShowtimeDAO().getOccupiedSeats(movieId, showDate, showTime, theater);
    }

    public Movie getMovieById(int movieId) {
        return new cinemaDAO().getMovieById(movieId);
    }

    public Booking getBookingById(int bookingId) {
        String sql = "SELECT b.*, m.title AS movie_title, u.full_name AS user_name "
                + "FROM bookings b LEFT JOIN movies m ON b.movie_id = m.id "
                + "LEFT JOIN users u ON b.user_id = u.id WHERE b.id = ?";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, bookingId);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next() ? mapBooking(rs) : null;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
    }

    public List<Booking> getBookingsByUser(int userId) {
        List<Booking> bookings = new ArrayList<>();
        String sql = "SELECT b.*, m.title AS movie_title, u.full_name AS user_name "
                + "FROM bookings b LEFT JOIN movies m ON b.movie_id = m.id "
                + "LEFT JOIN users u ON b.user_id = u.id "
                + "WHERE b.user_id = ? ORDER BY b.booking_date DESC";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    bookings.add(mapBooking(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return bookings;
    }

    // ==================== CREATE ====================

    /**
     * Creates the booking, its seats and its payment row in one transaction.
     * The price is calculated on the server - the client cannot change it.
     */
    public int createBooking(Booking booking) throws BookingException {
        List<String> seats;
        try {
            seats = Validation.parseSeats(booking.getSeats());
        } catch (IllegalArgumentException e) {
            throw new BookingException(e.getMessage());
        }
        if (booking.getUserId() <= 0) {
            throw new BookingException("Please sign in again.");
        }
        if (Validation.isBlank(booking.getPaymentMethod())) {
            throw new BookingException("Please choose a payment method.");
        }
        if (!Validation.isValidTransactionId(booking.getTransactionId())) {
            throw new BookingException("Enter a valid transaction ID (6-40 letters or digits).");
        }
        String showDate = booking.getShowDate();
        String showTime = Validation.normalizeTime(booking.getShowTime());
        String theater = Validation.isBlank(booking.getTheater()) ? "Main Hall" : booking.getTheater().trim();
        if (Validation.parseDate(showDate) == null || showTime == null) {
            throw new BookingException("Please choose a valid show date and time.");
        }

        double totalPrice = Validation.calculateSeatPrice(seats);
        String seatCsv = Validation.join(seats, ", ");
        String paymentMethod = normalisePaymentMethod(booking.getPaymentMethod());

        Connection conn = null;
        try {
            conn = getConnection();
            conn.setAutoCommit(false);

            int showtimeId = lockShowtime(conn, booking.getMovieId(), showDate, showTime, theater);
            if (showtimeId < 0) {
                throw new BookingException("That show is no longer available. Please choose another one.", true);
            }
            List<String> alreadyBooked = findBookedSeats(conn, showtimeId, seats);
            if (!alreadyBooked.isEmpty()) {
                throw new BookingException("Seat(s) already booked: " + String.join(", ", alreadyBooked), true);
            }
            if (transactionExists(conn, booking.getTransactionId().trim())) {
                throw new BookingException("That transaction ID has already been used. "
                        + "Please use a different transaction ID.");
            }

            String insertBooking = "INSERT INTO bookings (user_id, showtime_id, movie_id, show_date, "
                    + "show_time, theater, seats, seat_ids, total_price, status, payment_method, "
                    + "transaction_id, booking_date) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'confirmed', ?, ?, NOW())";
            int bookingId;
            try (PreparedStatement stmt = conn.prepareStatement(insertBooking, Statement.RETURN_GENERATED_KEYS)) {
                stmt.setInt(1, booking.getUserId());
                stmt.setInt(2, showtimeId);
                stmt.setInt(3, booking.getMovieId());
                stmt.setDate(4, java.sql.Date.valueOf(showDate));
                stmt.setTime(5, java.sql.Time.valueOf(showTime));
                stmt.setString(6, theater);
                stmt.setString(7, seatCsv);
                stmt.setString(8, seatCsv);
                stmt.setDouble(9, totalPrice);
                stmt.setString(10, paymentMethod);
                stmt.setString(11, booking.getTransactionId().trim());
                if (stmt.executeUpdate() == 0) {
                    throw new BookingException("Could not save the booking. Please try again.");
                }
                try (ResultSet keys = stmt.getGeneratedKeys()) {
                    if (!keys.next()) {
                        throw new BookingException("Could not save the booking. Please try again.");
                    }
                    bookingId = keys.getInt(1);
                }
            }

            String insertSeat = "INSERT INTO booking_seats (booking_id, showtime_id, seat_number) VALUES (?, ?, ?)";
            try (PreparedStatement stmt = conn.prepareStatement(insertSeat)) {
                for (String seat : seats) {
                    stmt.setInt(1, bookingId);
                    stmt.setInt(2, showtimeId);
                    stmt.setString(3, seat);
                    stmt.addBatch();
                }
                stmt.executeBatch();
            }

            String insertPayment = "INSERT INTO payments (booking_id, payment_method, transaction_id, amount, status) "
                    + "VALUES (?, ?, ?, ?, 'paid')";
            try (PreparedStatement stmt = conn.prepareStatement(insertPayment)) {
                stmt.setInt(1, bookingId);
                stmt.setString(2, paymentMethod);
                stmt.setString(3, booking.getTransactionId().trim());
                stmt.setDouble(4, totalPrice);
                stmt.executeUpdate();
            }

            conn.commit();

            booking.setId(bookingId);
            booking.setShowtimeId(showtimeId);
            booking.setShowTime(showTime);
            booking.setTheater(theater);
            booking.setSeats(seatCsv);
            booking.setSeatIds(seatCsv);
            booking.setTotalPrice(totalPrice);
            booking.setPaymentMethod(paymentMethod);
            booking.setStatus("confirmed");
            booking.setBookingDate(new Timestamp(System.currentTimeMillis()));
            return bookingId;

        } catch (BookingException e) {
            rollback(conn);
            throw e;
        } catch (SQLException e) {
            rollback(conn);
            if (e.getErrorCode() == 1062) {
                String details = String.valueOf(e.getMessage());
                if (details.contains("uq_booking_seats_slot")) {
                    throw new BookingException("One of those seats was just booked. Please choose another seat.",
                            e, true);
                }
                if (details.contains("uq_bookings_transaction") || details.contains("uq_payments_transaction")) {
                    throw new BookingException("That transaction ID has already been used. "
                            + "Please use a different transaction ID.", e);
                }
                throw new BookingException("That booking conflicts with an existing reservation. Please try again.",
                        e, true);
            }
            throw new BookingException("Could not complete the booking. Please try again.", e);
        } finally {
            close(conn);
        }
    }

    private boolean transactionExists(Connection conn, String transactionId) throws SQLException {
        String sql = "SELECT 1 FROM bookings WHERE transaction_id = ? UNION ALL "
                + "SELECT 1 FROM payments WHERE transaction_id = ? LIMIT 1";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, transactionId);
            stmt.setString(2, transactionId);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next();
            }
        }
    }

    private int lockShowtime(Connection conn, int movieId, String showDate, String showTime, String theater)
            throws SQLException {
        String sql = "SELECT id FROM showtimes WHERE movie_id = ? AND show_date = ? "
                + "AND show_time = ? AND theater = ? FOR UPDATE";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, movieId);
            stmt.setDate(2, java.sql.Date.valueOf(showDate));
            stmt.setTime(3, java.sql.Time.valueOf(showTime));
            stmt.setString(4, theater);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next() ? rs.getInt(1) : -1;
            }
        }
    }

    private List<String> findBookedSeats(Connection conn, int showtimeId, List<String> seats)
            throws SQLException {
        if (seats.isEmpty()) {
            return Collections.emptyList();
        }
        String placeholders = String.join(",", Collections.nCopies(seats.size(), "?"));
        String sql = "SELECT seat_number FROM booking_seats WHERE showtime_id = ? "
                + "AND seat_number IN (" + placeholders + ") FOR UPDATE";
        List<String> booked = new ArrayList<>();
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, showtimeId);
            for (int i = 0; i < seats.size(); i++) {
                stmt.setString(i + 2, seats.get(i));
            }
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    booked.add(rs.getString(1));
                }
            }
        }
        return booked;
    }

    private String normalisePaymentMethod(String method) {
        String value = method.trim().toLowerCase();
        switch (value) {
            case "kpay": return "KPay";
            case "wave": return "Wave Pay";
            case "cb": return "CB Pay";
            default: return method.trim();
        }
    }

    // ==================== CANCEL ====================

    public boolean cancelBooking(int bookingId, int userId) throws BookingException {
        Connection conn = null;
        try {
            conn = getConnection();
            conn.setAutoCommit(false);

            String sql = "SELECT status FROM bookings WHERE id = ? AND user_id = ? FOR UPDATE";
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setInt(1, bookingId);
                stmt.setInt(2, userId);
                try (ResultSet rs = stmt.executeQuery()) {
                    if (!rs.next()) {
                        throw new BookingException("Booking not found.");
                    }
                    if (!"confirmed".equalsIgnoreCase(rs.getString("status"))) {
                        throw new BookingException("This booking is already cancelled.");
                    }
                }
            }

            try (PreparedStatement stmt = conn.prepareStatement(
                    "UPDATE bookings SET status = 'cancelled' WHERE id = ? AND user_id = ?")) {
                stmt.setInt(1, bookingId);
                stmt.setInt(2, userId);
                stmt.executeUpdate();
            }
            try (PreparedStatement stmt = conn.prepareStatement(
                    "DELETE FROM booking_seats WHERE booking_id = ?")) {
                stmt.setInt(1, bookingId);
                stmt.executeUpdate();
            }

            conn.commit();
            return true;
        } catch (BookingException e) {
            rollback(conn);
            throw e;
        } catch (SQLException e) {
            rollback(conn);
            throw new BookingException("Could not cancel the booking.", e);
        } finally {
            close(conn);
        }
    }

    // ==================== HELPERS ====================

    private Booking mapBooking(ResultSet rs) throws SQLException {
        Booking booking = new Booking();
        booking.setId(rs.getInt("id"));
        booking.setUserId(rs.getInt("user_id"));
        booking.setMovieId(rs.getInt("movie_id"));
        booking.setShowtimeId(rs.getInt("showtime_id"));
        booking.setShowDate(rs.getString("show_date"));
        booking.setShowTime(Validation.toDisplayTime(rs.getString("show_time")));
        booking.setTheater(rs.getString("theater"));
        booking.setSeats(rs.getString("seats"));
        booking.setSeatIds(rs.getString("seat_ids"));
        booking.setTotalPrice(rs.getDouble("total_price"));
        booking.setBookingDate(rs.getTimestamp("booking_date"));
        booking.setStatus(rs.getString("status"));
        booking.setPaymentMethod(rs.getString("payment_method"));
        booking.setTransactionId(rs.getString("transaction_id"));
        booking.setMovieTitle(rs.getString("movie_title"));
        booking.setUserName(rs.getString("user_name"));
        return booking;
    }

    private void rollback(Connection conn) {
        if (conn != null) {
            try {
                conn.rollback();
            } catch (SQLException ignored) {
            }
        }
    }

    private void close(Connection conn) {
        if (conn != null) {
            try {
                conn.setAutoCommit(true);
                conn.close();
            } catch (SQLException ignored) {
            }
        }
    }
}
