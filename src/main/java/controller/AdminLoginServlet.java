package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

/**
 * Legacy administrator login endpoint kept for old links/bookmarks.
 * Every login now goes through the single unified page (login.jsp) and
 * LoginServlet, which detects administrators automatically.
 */
@WebServlet("/AdminLoginServlet")
public class AdminLoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("adminId") != null) {
            response.sendRedirect("AdminDashboardServlet");
            return;
        }
        String error = request.getParameter("error");
        String target = request.getContextPath() + "/login.jsp";
        if (error != null && !error.trim().isEmpty()) {
            target += "?error=" + URLEncoder.encode(error, StandardCharsets.UTF_8);
        }
        response.sendRedirect(target);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Delegate to the unified login servlet.
        request.getRequestDispatcher("/login").forward(request, response);
    }
}
