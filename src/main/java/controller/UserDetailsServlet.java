package controller;

import dao.adminDao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.User;
import util.Validation;

import java.io.IOException;
import java.util.List;

@WebServlet("/UserDetailsServlet")
public class UserDetailsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int userId = Validation.parseInt(request.getParameter("id"), -1);
        adminDao dao = new adminDao();
        User user = userId > 0 ? dao.getUserById(userId) : null;

        if (user == null) {
            response.sendRedirect("AdminDashboardServlet?error=User+not+found");
            return;
        }

        List<Object[]> userBookings = dao.getUserBookings(userId);
        double totalSpent = 0.0;
        for (Object[] booking : userBookings) {
            if (booking.length > 2 && booking[2] instanceof Number) {
                totalSpent += ((Number) booking[2]).doubleValue();
            }
        }

        request.setAttribute("user", user);
        request.setAttribute("userBookings", userBookings);
        request.setAttribute("totalSpent", totalSpent);
        response.setHeader("Cache-Control", "no-store");
        request.getRequestDispatcher("userDetails.jsp").forward(request, response);
    }
}
