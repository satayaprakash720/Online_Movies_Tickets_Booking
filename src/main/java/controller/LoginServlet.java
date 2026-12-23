package controller;

import dao.UserDAO;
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

/**
 * Unified login for customers and administrators.
 *
 * One page (login.jsp) and one endpoint (/login) handle every account:
 * credentials are checked against the administrators table first, then the
 * customers table. Administrators are sent to the dashboard, customers go
 * back to the page they originally requested (or the home page).
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = Validation.trim(request.getParameter("email"));
        String password = request.getParameter("password");
        String redirect = Validation.trim(request.getParameter("redirect"));

        if (Validation.isBlank(email) || Validation.isBlank(password)) {
            forwardWithError(request, response,
                    "Please enter your email and password.", email, redirect);
            return;
        }

        // 1. Administrator account?
        User admin = new adminDao().authenticateAdmin(email, password);
        if (admin != null) {
            HttpSession session = startFreshSession(request);
            session.setAttribute("adminId", admin.getId());
            session.setAttribute("adminName", admin.getFullName());
            session.setAttribute("adminEmail", admin.getEmail());
            session.setAttribute("adminRole", "admin");
            session.setMaxInactiveInterval(30 * 60);

            response.setHeader("Cache-Control", "no-store");
            response.sendRedirect("AdminDashboardServlet");
            return;
        }

        // 2. Customer account?
        User user = new UserDAO().authenticateUser(email, password);
        if (user == null) {
            forwardWithError(request, response,
                    "Invalid email or password. Please check your details and try again.",
                    email, redirect);
            return;
        }

        HttpSession session = startFreshSession(request);
        session.setAttribute("userId", user.getId());
        session.setAttribute("userName", user.getFullName());
        session.setAttribute("userEmail", user.getEmail());
        session.setAttribute("userRole", user.getRole());
        session.setAttribute("user", user);
        session.setMaxInactiveInterval(30 * 60);

        response.setHeader("Cache-Control", "no-store");
        String target = Validation.safeRedirect(redirect, "index.jsp");
        response.sendRedirect(target);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("adminId") != null) {
            response.sendRedirect("AdminDashboardServlet");
            return;
        }
        if (session != null && session.getAttribute("userId") != null) {
            String target = Validation.safeRedirect(request.getParameter("redirect"), "index.jsp");
            response.sendRedirect(target);
            return;
        }
        request.getRequestDispatcher("login.jsp").forward(request, response);
    }

    /** Prevent session fixation: discard any pre-login session and create a fresh one. */
    private HttpSession startFreshSession(HttpServletRequest request) {
        HttpSession oldSession = request.getSession(false);
        if (oldSession != null) {
            oldSession.invalidate();
        }
        return request.getSession(true);
    }

    private void forwardWithError(HttpServletRequest request, HttpServletResponse response,
                                  String message, String email, String redirect)
            throws ServletException, IOException {
        request.setAttribute("errorMessage", message);
        request.setAttribute("email", email);
        request.setAttribute("redirect", redirect);
        request.getRequestDispatcher("login.jsp").forward(request, response);
    }
}
