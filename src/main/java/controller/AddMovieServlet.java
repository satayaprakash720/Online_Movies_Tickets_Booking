package controller;

import dao.ShowtimeDAO;
import dao.cinemaDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Movie;
import model.Showtime;
import util.Validation;

import java.io.IOException;

@WebServlet("/AddMovieServlet")
public class AddMovieServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final cinemaDAO movieDao = new cinemaDAO();
    private final ShowtimeDAO showtimeDao = new ShowtimeDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String title = Validation.trim(request.getParameter("title"));
        String genre = Validation.trim(request.getParameter("genre"));
        String ratingText = Validation.trim(request.getParameter("rating"));
        String description = Validation.trim(request.getParameter("description"));
        String posterUrl = Validation.trim(request.getParameter("posterUrl"));

        if (Validation.isBlank(title)) {
            request.setAttribute("errorMessage", "Movie title is required.");
            request.getRequestDispatcher("addMovie.jsp").forward(request, response);
            return;
        }

        Double rating = null;
        if (!Validation.isBlank(ratingText)) {
            double value = Validation.parseDouble(ratingText, -1);
            if (value < 0 || value > 10) {
                request.setAttribute("errorMessage", "Rating must be between 0 and 10.");
                request.getRequestDispatcher("addMovie.jsp").forward(request, response);
                return;
            }
            rating = value;
        }

        Movie movie = new Movie();
        movie.setTitle(title);
        movie.setGenre(genre);
        movie.setRating(rating);
        movie.setDescription(description);
        movie.setPosterUrl(posterUrl);
        movie.setDuration(Validation.trim(request.getParameter("duration")));
        movie.setReleaseDate(Validation.trim(request.getParameter("releaseDate")));
        movie.setLanguage(Validation.trim(request.getParameter("language")));
        movie.setDirector(Validation.trim(request.getParameter("director")));
        movie.setCast(Validation.trim(request.getParameter("cast")));
        movie.setAgeRating(Validation.trim(request.getParameter("ageRating")));

        int movieId = movieDao.addMovieReturnId(movie);
        if (movieId <= 0) {
            request.setAttribute("errorMessage", "Could not save the movie. Check the database connection.");
            request.getRequestDispatcher("addMovie.jsp").forward(request, response);
            return;
        }

        saveShowtimes(request, movieId);
        response.sendRedirect("AdminDashboardServlet?success=Movie+added+successfully");
    }

    private void saveShowtimes(HttpServletRequest request, int movieId) {
        String[] dates = request.getParameterValues("show_date[]");
        String[] times = request.getParameterValues("show_time[]");
        if (dates == null || times == null) {
            return;
        }
        int count = Math.min(dates.length, times.length);
        for (int i = 0; i < count; i++) {
            String date = Validation.trim(dates[i]);
            String time = Validation.trim(times[i]);
            if (Validation.parseDate(date) == null || Validation.normalizeTime(time) == null) {
                continue;
            }
            Showtime showtime = new Showtime();
            showtime.setMovieId(movieId);
            showtime.setShowDate(java.sql.Date.valueOf(date));
            showtime.setShowTime(java.sql.Time.valueOf(Validation.normalizeTime(time)));
            showtime.setTheater("Main Hall");
            showtimeDao.addShowtime(showtime);
        }
    }
}
