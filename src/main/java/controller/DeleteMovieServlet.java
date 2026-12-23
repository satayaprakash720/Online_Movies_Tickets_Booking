package controller;

import dao.cinemaDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import util.Validation;

import java.io.IOException;

@WebServlet("/DeleteMovieServlet")
public class DeleteMovieServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int movieId = Validation.parseInt(request.getParameter("id"), -1);
        if (movieId <= 0) {
            response.sendRedirect("AdminDashboardServlet?error=Invalid+movie+id");
            return;
        }
        boolean deleted = new cinemaDAO().deleteMovie(movieId);
        response.sendRedirect("AdminDashboardServlet?"
                + (deleted ? "success=Movie+deleted" : "error=Could+not+delete+movie"));
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "Use POST to delete a movie.");
    }
}
