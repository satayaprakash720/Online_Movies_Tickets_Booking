package dao;

import model.Showtime;
import util.DBConnection;
import util.Validation;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class ShowtimeDAO {

    public static Connection getConnection() throws SQLException {
        return DBConnection.getConnection();
    }

    public boolean addShowtime(Showtime showtime) {
        String sql = "INSERT INTO showtimes (movie_id, show_date, show_time, theater) VALUES (?, ?, ?, ?)";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, showtime.getMovieId());
            stmt.setDate(2, showtime.getShowDate());
            stmt.setTime(3, showtime.getShowTime());
            stmt.setString(4, showtime.getTheater() == null ? "Main Hall" : showtime.getTheater());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            // 1062 = duplicate showtime, which is harmless when editing
            if (e.getErrorCode() != 1062) {
                e.printStackTrace();
            }
            return false;
        }
    }

    public boolean updateShowtime(Showtime showtime) {
        String sql = "UPDATE showtimes SET movie_id = ?, show_date = ?, show_time = ?, theater = ? WHERE id = ?";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, showtime.getMovieId());
            stmt.setDate(2, showtime.getShowDate());
            stmt.setTime(3, showtime.getShowTime());
            stmt.setString(4, showtime.getTheater() == null ? "Main Hall" : showtime.getTheater());
            stmt.setInt(5, showtime.getId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean existsByMovieId(int movieId) {
        String sql = "SELECT 1 FROM showtimes WHERE movie_id = ? LIMIT 1";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, movieId);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<Showtime> getShowtimesByMovieId(int movieId) {
        List<Showtime> list = new ArrayList<>();
        String sql = "SELECT id, movie_id, show_date, show_time, theater FROM showtimes "
                + "WHERE movie_id = ? ORDER BY show_date, show_time";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, movieId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapShowtime(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Showtime getShowtimeById(int id) {
        String sql = "SELECT id, movie_id, show_date, show_time, theater FROM showtimes WHERE id = ?";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next() ? mapShowtime(rs) : null;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
    }

    public boolean deleteShowtime(int id) {
        String sql = "DELETE FROM showtimes WHERE id = ?";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean deleteByMovieId(int movieId) {
        String sql = "DELETE FROM showtimes WHERE movie_id = ?";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, movieId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** Distinct dates that still have a show today or later. */
    public List<String> getShowDatesByMovie(int movieId) {
        List<String> dates = new ArrayList<>();
        String sql = "SELECT DISTINCT show_date FROM showtimes "
                + "WHERE movie_id = ? AND show_date >= CURDATE() ORDER BY show_date";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, movieId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    dates.add(rs.getDate("show_date").toString());
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return dates;
    }

    /** Display-ready ("h:mm AM/PM") show times for a movie/date. */
    public List<String> getShowTimesByMovieAndDate(int movieId, String showDate) {
        List<String> times = new ArrayList<>();
        if (Validation.parseDate(showDate) == null) {
            return times;
        }
        String sql = "SELECT show_time FROM showtimes WHERE movie_id = ? AND show_date = ? "
                + "ORDER BY show_time";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, movieId);
            stmt.setDate(2, Date.valueOf(showDate));
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    times.add(Validation.toDisplayTime(rs.getString("show_time")));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return times;
    }

    /** Returns the showtime id or -1 when no matching show exists. */
    public int getShowtimeId(int movieId, String showDate, String showTime, String theater) {
        if (Validation.parseDate(showDate) == null || Validation.normalizeTime(showTime) == null) {
            return -1;
        }
        String sql = "SELECT id FROM showtimes WHERE movie_id = ? AND show_date = ? "
                + "AND show_time = ? AND theater = ?";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, movieId);
            stmt.setDate(2, Date.valueOf(showDate));
            stmt.setTime(3, Validation.toSqlTime(showTime));
            stmt.setString(4, theater == null ? "Main Hall" : theater);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next() ? rs.getInt(1) : -1;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return -1;
        }
    }

    /** Occupied seat labels for one showtime. */
    public List<String> getOccupiedSeats(int showtimeId) {
        List<String> seats = new ArrayList<>();
        String sql = "SELECT seat_number FROM booking_seats WHERE showtime_id = ?";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, showtimeId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    seats.add(rs.getString("seat_number"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return seats;
    }

    public List<String> getOccupiedSeats(int movieId, String showDate, String showTime, String theater) {
        int showtimeId = getShowtimeId(movieId, showDate, showTime, theater);
        return showtimeId < 0 ? new ArrayList<>() : getOccupiedSeats(showtimeId);
    }

    public List<String> getTheatersByMovie(int movieId, String showDate, String showTime) {
        List<String> theaters = new ArrayList<>();
        String sql = "SELECT DISTINCT theater FROM showtimes WHERE movie_id = ? AND show_date = ? "
                + "AND show_time = ? ORDER BY theater";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, movieId);
            stmt.setDate(2, Date.valueOf(showDate));
            stmt.setTime(3, Validation.toSqlTime(showTime));
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    theaters.add(rs.getString("theater"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return theaters;
    }

    private Showtime mapShowtime(ResultSet rs) throws SQLException {
        Showtime showtime = new Showtime();
        showtime.setId(rs.getInt("id"));
        showtime.setMovieId(rs.getInt("movie_id"));
        showtime.setShowDate(rs.getDate("show_date"));
        showtime.setShowTime(rs.getTime("show_time"));
        showtime.setTheater(rs.getString("theater"));
        return showtime;
    }
}
