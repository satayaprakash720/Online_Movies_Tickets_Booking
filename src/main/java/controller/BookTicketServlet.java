package controller;

import dao.BookingDAO;
import dao.ShowtimeDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Movie;
import util.Validation;

import java.io.IOException;

@WebServlet("/BookTicketServlet")
public class BookTicketServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp?redirect=Movies.jsp");
            return;
        }

        int movieId = Validation.parseInt(request.getParameter("movieId"), -1);
        if (movieId <= 0) {
            response.sendRedirect("Movies.jsp?error=Please+select+a+movie");
            return;
        }

        Movie movie = new BookingDAO().getMovieById(movieId);
        if (movie == null) {
            response.sendRedirect("Movies.jsp?error=Movie+not+found");
            return;
        }

        request.setAttribute("movie", movie);
        request.setAttribute("showDates", new ShowtimeDAO().getShowDatesByMovie(movieId));
        request.getRequestDispatcher("bookTicket.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("Movies.jsp");
    }
}
