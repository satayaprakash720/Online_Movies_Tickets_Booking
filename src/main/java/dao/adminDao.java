package dao;

import model.Booking;
import model.Movie;
import model.User;
import util.DBConnection;
import util.PasswordUtil;
import util.Validation;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class adminDao {

    public static Connection getConnection() throws SQLException {
        return DBConnection.getConnection();
    }

    // ==================== AUTHENTICATION ====================

    /** Authenticates an administrator from the `admins` table only. */
    public User authenticateAdmin(String email, String password) {
        if (Validation.isBlank(email) || Validation.isBlank(password)) {
            return null;
        }
        String sql = "SELECT id, email, password_hash, full_name, created_at "
                + "FROM admins WHERE email = ? LIMIT 1";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email.trim().toLowerCase());
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                String stored = rs.getString("password_hash");
                if (!PasswordUtil.verify(password, stored)) {
                    return null;
                }
                User admin = new User();
                admin.setId(rs.getInt("id"));
                admin.setEmail(rs.getString("email"));
                admin.setPasswordHash(stored);
                admin.setFullName(rs.getString("full_name"));
                admin.setCreatedAt(rs.getTimestamp("created_at"));
                admin.setRole("admin");
                if (!PasswordUtil.isHashed(stored)) {
                    upgradePassword(admin.getId(), password);
                }
                return admin;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
    }

    private void upgradePassword(int adminId, String rawPassword) {
        String sql = "UPDATE admins SET password_hash = ? WHERE id = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, PasswordUtil.hash(rawPassword));
            ps.setInt(2, adminId);
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("[adminDao] Could not upgrade admin password hash: " + e.getMessage());
        }
    }

    // ==================== USERS ====================

    public List<User> getAllUsers() {
        List<User> users = new ArrayList<>();
        String sql = "SELECT id, email, password_hash, full_name, phone, role, created_at "
                + "FROM users ORDER BY created_at DESC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                User user = new User();
                user.setId(rs.getInt("id"));
                user.setEmail(rs.getString("email"));
                user.setPasswordHash(rs.getString("password_hash"));
                user.setFullName(rs.getString("full_name"));
                user.setPhone(rs.getString("phone"));
                user.setRole(rs.getString("role"));
                user.setCreatedAt(rs.getTimestamp("created_at"));
                users.add(user);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return users;
    }

    public User getUserById(int userId) {
        String sql = "SELECT id, email, password_hash, full_name, phone, role, created_at "
                + "FROM users WHERE id = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    User user = new User();
                    user.setId(rs.getInt("id"));
                    user.setEmail(rs.getString("email"));
                    user.setPasswordHash(rs.getString("password_hash"));
                    user.setFullName(rs.getString("full_name"));
                    user.setPhone(rs.getString("phone"));
                    user.setRole(rs.getString("role"));
                    user.setCreatedAt(rs.getTimestamp("created_at"));
                    return user;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Deletes a normal user; bookings and ratings cascade at database level.
     * Movies the user had rated have their average rating recalculated.
     */
    public boolean deleteUser(int userId) {
        String selectRated = "SELECT DISTINCT movie_id FROM user_ratings WHERE user_id = ?";
        String deleteSql = "DELETE FROM users WHERE id = ? AND role = 'user'";
        String refreshSql = "UPDATE movies SET rating = (SELECT AVG(rating) FROM user_ratings WHERE movie_id = ?) "
                + "WHERE id = ?";
        Connection conn = null;
        try {
            conn = getConnection();
            conn.setAutoCommit(false);
            List<Integer> movieIds = new ArrayList<>();
            try (PreparedStatement ps = conn.prepareStatement(selectRated)) {
                ps.setInt(1, userId);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        movieIds.add(rs.getInt("movie_id"));
                    }
                }
            }
            int deleted;
            try (PreparedStatement ps = conn.prepareStatement(deleteSql)) {
                ps.setInt(1, userId);
                deleted = ps.executeUpdate();
            }
            if (deleted > 0 && !movieIds.isEmpty()) {
                try (PreparedStatement ps = conn.prepareStatement(refreshSql)) {
                    for (int movieId : movieIds) {
                        ps.setInt(1, movieId);
                        ps.setInt(2, movieId);
                        ps.addBatch();
                    }
                    ps.executeBatch();
                }
            }
            conn.commit();
            return deleted > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ignored) {
                    // ignore rollback failure
                }
            }
            return false;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ignored) {
                    // ignore close failure
                }
            }
        }
    }

    // ==================== BOOKINGS ====================

    public List<Booking> getAllBookings() {
        List<Booking> bookings = new ArrayList<>();
        String sql = "SELECT b.id, b.user_id, b.movie_id, b.showtime_id, b.show_date, b.show_time, "
                + "b.theater, b.seats, b.seat_ids, b.total_price, b.booking_date, b.status, "
                + "b.payment_method, b.transaction_id, m.title AS movie_title, u.full_name AS user_name "
                + "FROM bookings b "
                + "LEFT JOIN movies m ON b.movie_id = m.id "
                + "LEFT JOIN users u ON b.user_id = u.id "
                + "ORDER BY b.booking_date DESC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                bookings.add(mapBooking(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return bookings;
    }

    public List<Object[]> getUserBookings(int userId) {
        List<Object[]> bookings = new ArrayList<>();
        String sql = "SELECT b.id, m.title, b.total_price, b.booking_date, b.status "
                + "FROM bookings b JOIN movies m ON b.movie_id = m.id "
                + "WHERE b.user_id = ? ORDER BY b.booking_date DESC";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    bookings.add(new Object[]{
                            rs.getInt("id"),
                            rs.getString("title"),
                            rs.getDouble("total_price"),
                            rs.getTimestamp("booking_date"),
                            rs.getString("status")
                    });
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return bookings;
    }

    public String getMovieTitleById(int movieId) {
        return singleString("SELECT title FROM movies WHERE id = ?", movieId, "Unknown Movie");
    }

    public String getUserNameById(int userId) {
        return singleString("SELECT full_name FROM users WHERE id = ?", userId, "Unknown User");
    }

    private String singleString(String sql, int id, String fallback) {
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getString(1) : fallback;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return fallback;
        }
    }

    // ==================== STATISTICS ====================

    public int getTotalUsers() {
        return count("SELECT COUNT(*) FROM users WHERE role = 'user'");
    }

    public int getTotalMovies() {
        return count("SELECT COUNT(*) FROM movies");
    }

    public int getTotalBookings() {
        return count("SELECT COUNT(*) FROM bookings WHERE status = 'confirmed'");
    }

    public double getTotalRevenue() {
        String sql = "SELECT COALESCE(SUM(total_price), 0) FROM bookings WHERE status = 'confirmed'";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getDouble(1) : 0.0;
        } catch (SQLException e) {
            e.printStackTrace();
            return 0.0;
        }
    }

    private int count(String sql) {
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return 0;
        }
    }

    private Booking mapBooking(ResultSet rs) throws SQLException {
        Booking booking = new Booking();
        booking.setId(rs.getInt("id"));
        booking.setUserId(rs.getInt("user_id"));
        booking.setMovieId(rs.getInt("movie_id"));
        booking.setShowtimeId(rs.getInt("showtime_id"));
        booking.setShowDate(rs.getString("show_date"));
        booking.setShowTime(rs.getString("show_time"));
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
}
