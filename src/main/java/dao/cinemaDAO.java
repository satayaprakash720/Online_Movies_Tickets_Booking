package dao;

import model.Movie;
import model.UserRating;
import util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

public class cinemaDAO {

    public static Connection getConnection() throws SQLException {
        return DBConnection.getConnection();
    }

    private static final String MOVIE_COLUMNS =
            "id, title, genre, rating, description, poster_url, duration, release_date, "
            + "language, director, cast_members, age_rating, created_at";

    // ==================== MOVIES ====================

    public List<Movie> getAllMovies() {
        List<Movie> list = new ArrayList<>();
        String sql = "SELECT " + MOVIE_COLUMNS + " FROM movies ORDER BY created_at DESC, id DESC";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                list.add(mapMovie(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean addMovie(Movie movie) {
        return addMovieReturnId(movie) > 0;
    }

    /** Inserts a movie and returns its generated id (-1 on failure). */
    public int addMovieReturnId(Movie movie) {
        String sql = "INSERT INTO movies (title, genre, rating, description, poster_url, duration, "
                + "release_date, language, director, cast_members, age_rating) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            bindMovie(stmt, movie);
            if (stmt.executeUpdate() == 0) {
                return -1;
            }
            try (ResultSet rs = stmt.getGeneratedKeys()) {
                return rs.next() ? rs.getInt(1) : -1;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return -1;
        }
    }

    public Movie getMovieById(int id) {
        String sql = "SELECT " + MOVIE_COLUMNS + " FROM movies WHERE id = ?";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next() ? mapMovie(rs) : null;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
    }

    public Movie getMovieById(String movieId) {
        try {
            return getMovieById(Integer.parseInt(movieId));
        } catch (Exception e) {
            return null;
        }
    }

    public boolean updateMovie(Movie movie) {
        String sql = "UPDATE movies SET title = ?, genre = ?, rating = ?, description = ?, "
                + "poster_url = ?, duration = ?, release_date = ?, language = ?, director = ?, "
                + "cast_members = ?, age_rating = ? WHERE id = ?";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            bindMovie(stmt, movie);
            stmt.setInt(12, movie.getId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean deleteMovie(int id) {
        String sql = "DELETE FROM movies WHERE id = ?";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    private void bindMovie(PreparedStatement stmt, Movie movie) throws SQLException {
        stmt.setString(1, movie.getTitle());
        stmt.setString(2, movie.getGenre());
        if (movie.getRating() == null) {
            stmt.setNull(3, Types.DECIMAL);
        } else {
            stmt.setDouble(3, movie.getRating());
        }
        stmt.setString(4, movie.getDescription());
        stmt.setString(5, movie.getPosterUrl());
        stmt.setString(6, movie.getDuration());
        stmt.setString(7, movie.getReleaseDate());
        stmt.setString(8, movie.getLanguage());
        stmt.setString(9, movie.getDirector());
        stmt.setString(10, movie.getCast());
        stmt.setString(11, movie.getAgeRating());
    }

    private Movie mapMovie(ResultSet rs) throws SQLException {
        Movie movie = new Movie();
        movie.setId(rs.getInt("id"));
        movie.setTitle(rs.getString("title"));
        movie.setGenre(rs.getString("genre"));
        double rating = rs.getDouble("rating");
        movie.setRating(rs.wasNull() ? null : rating);
        movie.setDescription(rs.getString("description"));
        movie.setPosterUrl(rs.getString("poster_url"));
        movie.setDuration(rs.getString("duration"));
        movie.setReleaseDate(rs.getString("release_date"));
        movie.setLanguage(rs.getString("language"));
        movie.setDirector(rs.getString("director"));
        movie.setCast(rs.getString("cast_members"));
        movie.setAgeRating(rs.getString("age_rating"));
        movie.setCreatedAt(rs.getTimestamp("created_at"));
        return movie;
    }

    // ==================== RATINGS ====================

    public List<UserRating> getMovieRatings(int movieId) {
        List<UserRating> ratings = new ArrayList<>();
        String sql = "SELECT r.id, r.user_id, r.movie_id, r.rating, r.comment, r.created_at, "
                + "u.full_name AS user_name FROM user_ratings r "
                + "LEFT JOIN users u ON r.user_id = u.id "
                + "WHERE r.movie_id = ? ORDER BY r.created_at DESC";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, movieId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    UserRating rating = new UserRating();
                    rating.setId(rs.getInt("id"));
                    rating.setUserId(rs.getInt("user_id"));
                    rating.setMovieId(rs.getInt("movie_id"));
                    rating.setRating(rs.getInt("rating"));
                    rating.setComment(rs.getString("comment"));
                    rating.setCreatedAt(rs.getTimestamp("created_at"));
                    rating.setUserName(rs.getString("user_name"));
                    ratings.add(rating);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ratings;
    }

    public UserRating getUserRatingForMovie(int userId, int movieId) {
        String sql = "SELECT id, user_id, movie_id, rating, comment, created_at "
                + "FROM user_ratings WHERE user_id = ? AND movie_id = ?";
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            stmt.setInt(2, movieId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    UserRating rating = new UserRating();
                    rating.setId(rs.getInt("id"));
                    rating.setUserId(rs.getInt("user_id"));
                    rating.setMovieId(rs.getInt("movie_id"));
                    rating.setRating(rs.getInt("rating"));
                    rating.setComment(rs.getString("comment"));
                    rating.setCreatedAt(rs.getTimestamp("created_at"));
                    return rating;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Stores a rating (one per user/movie) and refreshes the movie's average.
     * Returns false when the user has already rated the movie.
     */
    public boolean submitUserRating(int userId, int movieId, int rating, String comment) {
        if (rating < 1 || rating > 10) {
            return false;
        }
        String sql = "INSERT INTO user_ratings (user_id, movie_id, rating, comment) VALUES (?, ?, ?, ?)";
        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                    stmt.setInt(1, userId);
                    stmt.setInt(2, movieId);
                    stmt.setInt(3, rating);
                    stmt.setString(4, comment);
                    if (stmt.executeUpdate() == 0) {
                        conn.rollback();
                        return false;
                    }
                }
                refreshAverageRating(conn, movieId);
                conn.commit();
                return true;
            } catch (SQLException e) {
                conn.rollback();
                if (e.getErrorCode() != 1062) {
                    e.printStackTrace();
                }
                return false;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    private void refreshAverageRating(Connection conn, int movieId) throws SQLException {
        String sql = "UPDATE movies SET rating = (SELECT AVG(rating) FROM user_ratings WHERE movie_id = ?) "
                + "WHERE id = ?";
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, movieId);
            stmt.setInt(2, movieId);
            stmt.executeUpdate();
        }
    }
}
