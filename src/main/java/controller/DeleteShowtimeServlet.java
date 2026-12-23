package controller;

import dao.ShowtimeDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import util.Validation;

import java.io.IOException;

@WebServlet("/DeleteShowtimeServlet")
public class DeleteShowtimeServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int showtimeId = Validation.parseInt(request.getParameter("id"), -1);
        int movieId = Validation.parseInt(request.getParameter("movieId"), -1);
        if (showtimeId > 0) {
            new ShowtimeDAO().deleteShowtime(showtimeId);
        }
        response.sendRedirect(movieId > 0
                ? "EditMovieServlet?id=" + movieId
                : "AdminDashboardServlet");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "Use POST to delete a showtime.");
    }
}
