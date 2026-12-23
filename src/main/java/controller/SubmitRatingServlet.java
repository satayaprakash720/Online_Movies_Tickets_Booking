package controller;

import dao.cinemaDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.UserRating;
import util.Validation;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@WebServlet("/SubmitRatingServlet")
public class SubmitRatingServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("userId") instanceof Integer)) {
            response.sendRedirect("login.jsp?redirect=Movies.jsp");
            return;
        }
        int userId = (Integer) session.getAttribute("userId");
        int movieId = Validation.parseInt(request.getParameter("movieId"), -1);
        int rating = Validation.parseInt(request.getParameter("rating"), -1);
        String comment = Validation.trim(request.getParameter("comment"));

        if (movieId <= 0 || rating < 1 || rating > 10) {
            redirectBack(response, movieId, "Rating must be between 1 and 10.");
            return;
        }

        cinemaDAO dao = new cinemaDAO();
        UserRating existing = dao.getUserRatingForMovie(userId, movieId);
        if (existing != null) {
            redirectBack(response, movieId, "You have already rated this movie.");
            return;
        }

        boolean saved = dao.submitUserRating(userId, movieId, rating, comment);
        redirectBack(response, movieId, saved ? "Thanks for your rating!" : "Could not save your rating.");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int movieId = Validation.parseInt(request.getParameter("movieId"), -1);
        response.sendRedirect(movieId > 0 ? "movieDetails.jsp?id=" + movieId : "Movies.jsp");
    }

    private void redirectBack(HttpServletResponse response, int movieId, String message) throws IOException {
        String encoded = URLEncoder.encode(message, StandardCharsets.UTF_8);
        response.sendRedirect("movieDetails.jsp?id=" + movieId + "&ratingMessage=" + encoded);
    }
}
