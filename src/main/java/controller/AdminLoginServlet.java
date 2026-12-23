package controller;

import dao.adminDao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.User;
import util.Validation;

import java.io.IOException;

@WebServlet("/AdminLoginServlet")
public class AdminLoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = Validation.trim(request.getParameter("email"));
        String password = request.getParameter("password");

        if (Validation.isBlank(email) || Validation.isBlank(password)) {
            request.setAttribute("errorMessage", "Please enter your email and password.");
            request.getRequestDispatcher("adminLogin.jsp").forward(request, response);
            return;
        }

        User admin = new adminDao().authenticateAdmin(email, password);
        if (admin == null) {
            request.setAttribute("errorMessage", "Invalid administrator credentials.");
            request.getRequestDispatcher("adminLogin.jsp").forward(request, response);
            return;
        }

        HttpSession oldSession = request.getSession(false);
        if (oldSession != null) {
            oldSession.invalidate();
        }
        HttpSession session = request.getSession(true);
        session.setAttribute("adminId", admin.getId());
        session.setAttribute("adminName", admin.getFullName());
        session.setAttribute("adminEmail", admin.getEmail());
        session.setAttribute("adminRole", "admin");
        session.setMaxInactiveInterval(30 * 60);

        response.setHeader("Cache-Control", "no-store");
        response.sendRedirect("AdminDashboardServlet");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("adminId") != null) {
            response.sendRedirect("AdminDashboardServlet");
            return;
        }
        request.getRequestDispatcher("adminLogin.jsp").forward(request, response);
    }
}
