package controller;

import dao.ContactDAO;
import dao.adminDao;
import dao.cinemaDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Booking;
import model.Movie;
import model.User;
import util.Validation;

import java.io.IOException;
import java.util.List;

@WebServlet("/AdminDashboardServlet")
public class AdminDashboardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        adminDao adminDao = new adminDao();
        cinemaDAO cinemaDao = new cinemaDAO();

        List<Movie> movies = cinemaDao.getAllMovies();
        List<User> users = adminDao.getAllUsers();
        List<Booking> bookings = adminDao.getAllBookings();

        request.setAttribute("movies", movies);
        request.setAttribute("users", users);
        request.setAttribute("bookings", bookings);
        request.setAttribute("totalMovies", adminDao.getTotalMovies());
        request.setAttribute("totalUsers", adminDao.getTotalUsers());
        request.setAttribute("totalBookings", adminDao.getTotalBookings());
        request.setAttribute("totalRevenue", adminDao.getTotalRevenue());
        request.setAttribute("messages", new ContactDAO().getAllContactMessages());
        request.setAttribute("successMessage", Validation.trim(request.getParameter("success")));
        request.setAttribute("errorMessage", Validation.trim(request.getParameter("error")));

        response.setHeader("Cache-Control", "no-store");
        request.getRequestDispatcher("adminDashboard.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
