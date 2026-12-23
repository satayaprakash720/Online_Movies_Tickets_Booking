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

@WebServlet("/EditMovieServlet")
public class EditMovieServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final cinemaDAO movieDao = new cinemaDAO();
    private final ShowtimeDAO showtimeDao = new ShowtimeDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Validation.parseInt(request.getParameter("id"), -1);
        Movie movie = id > 0 ? movieDao.getMovieById(id) : null;
        if (movie == null) {
            response.sendRedirect("AdminDashboardServlet?error=Movie+not+found");
            return;
        }
        request.setAttribute("movie", movie);
        request.setAttribute("showtimes", showtimeDao.getShowtimesByMovieId(id));
        request.getRequestDispatcher("editMovie.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Validation.parseInt(request.getParameter("id"), -1);
        String title = Validation.trim(request.getParameter("title"));
        if (id <= 0 || Validation.isBlank(title)) {
            response.sendRedirect("AdminDashboardServlet?error=Invalid+movie+data");
            return;
        }

        Double rating = null;
        String ratingText = Validation.trim(request.getParameter("rating"));
        if (!Validation.isBlank(ratingText)) {
            double value = Validation.parseDouble(ratingText, -1);
            if (value >= 0 && value <= 10) {
                rating = value;
            }
        }

        Movie movie = new Movie();
        movie.setId(id);
        movie.setTitle(title);
        movie.setGenre(Validation.trim(request.getParameter("genre")));
        movie.setRating(rating);
        movie.setDescription(Validation.trim(request.getParameter("description")));
        movie.setPosterUrl(Validation.trim(request.getParameter("posterUrl")));
        movie.setDuration(Validation.trim(request.getParameter("duration")));
        movie.setReleaseDate(Validation.trim(request.getParameter("releaseDate")));
        movie.setLanguage(Validation.trim(request.getParameter("language")));
        movie.setDirector(Validation.trim(request.getParameter("director")));
        movie.setCast(Validation.trim(request.getParameter("cast")));
        movie.setAgeRating(Validation.trim(request.getParameter("ageRating")));

        if (!movieDao.updateMovie(movie)) {
            response.sendRedirect("AdminDashboardServlet?error=Could+not+update+movie");
            return;
        }

        String[] dates = request.getParameterValues("show_date[]");
        String[] times = request.getParameterValues("show_time[]");
        if (dates != null && times != null) {
            int count = Math.min(dates.length, times.length);
            for (int i = 0; i < count; i++) {
                String date = Validation.trim(dates[i]);
                String time = Validation.trim(times[i]);
                if (Validation.parseDate(date) == null || Validation.normalizeTime(time) == null) {
                    continue;
                }
                Showtime showtime = new Showtime();
                showtime.setMovieId(id);
                showtime.setShowDate(java.sql.Date.valueOf(date));
                showtime.setShowTime(java.sql.Time.valueOf(Validation.normalizeTime(time)));
                showtime.setTheater("Main Hall");
                showtimeDao.addShowtime(showtime);
            }
        }

        response.sendRedirect("AdminDashboardServlet?success=Movie+updated+successfully");
    }
}
