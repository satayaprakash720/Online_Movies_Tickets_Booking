package dao;

import model.Movie;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * Small read-only movie helper kept for compatibility.
 * New code should use {@link cinemaDAO}.
 */
public class MovieDAO {
    private final Connection connection;

    public MovieDAO(Connection connection) {
        this.connection = connection;
    }

    public List<Movie> getAllMovies() {
        List<Movie> movies = new ArrayList<>();
        String sql = "SELECT id, title, genre, rating, description, poster_url, duration, "
                + "release_date, language, director, cast_members, age_rating, created_at "
                + "FROM movies ORDER BY title";
        try (Statement stmt = connection.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                movies.add(mapMovie(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return movies;
    }

    public Movie getMovieById(int movieId) {
        String sql = "SELECT id, title, genre, rating, description, poster_url, duration, "
                + "release_date, language, director, cast_members, age_rating, created_at "
                + "FROM movies WHERE id = ?";
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setInt(1, movieId);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next() ? mapMovie(rs) : null;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
    }

    public List<String> getShowTimes(int movieId) {
        List<String> showTimes = new ArrayList<>();
        String sql = "SELECT DISTINCT show_time FROM showtimes WHERE movie_id = ? ORDER BY show_time";
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setInt(1, movieId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    showTimes.add(rs.getString("show_time"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return showTimes;
    }

    public List<String> getTheaters(int movieId, String showTime) {
        List<String> theaters = new ArrayList<>();
        String sql = "SELECT DISTINCT theater FROM showtimes WHERE movie_id = ? AND show_time = ?";
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setInt(1, movieId);
            stmt.setString(2, showTime);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    theaters.add(rs.getString("theater"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return theaters;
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
}
