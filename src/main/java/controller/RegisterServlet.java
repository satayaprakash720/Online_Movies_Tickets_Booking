package controller;

import dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.User;
import util.Validation;

import java.io.IOException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String fullName = Validation.trim(request.getParameter("fullName"));
        if (fullName == null) {
            fullName = Validation.trim(request.getParameter("fullname")); // legacy field name
        }
        String email = Validation.trim(request.getParameter("email"));
        String password = request.getParameter("password");
        String confirm = request.getParameter("confirmPassword");
        String phone = Validation.trim(request.getParameter("phone"));

        String error = null;
        if (Validation.isBlank(fullName) || fullName.length() < 2 || fullName.length() > 120) {
            error = "Please enter your full name (2-120 characters).";
        } else if (!Validation.isEmail(email)) {
            error = "Please enter a valid email address.";
        } else if (password == null || password.length() < 8 || password.length() > 72) {
            error = "Password must be between 8 and 72 characters.";
        } else if (confirm != null && !password.equals(confirm)) {
            error = "The two passwords do not match.";
        } else if (!Validation.isPhone(phone)) {
            error = "Please enter a valid phone number.";
        }

        UserDAO dao = new UserDAO();
        if (error == null && dao.emailExists(email)) {
            error = "That email address is already registered.";
        }

        request.setAttribute("fullName", fullName);
        request.setAttribute("email", email);
        request.setAttribute("phone", phone);
        if (error != null) {
            request.setAttribute("errorMessage", error);
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        User user = new User();
        user.setFullName(fullName);
        user.setEmail(email);
        user.setPasswordHash(password); // UserDAO hashes this value
        user.setPhone(phone);
        user.setRole("user");

        if (dao.register(user)) {
            response.sendRedirect("login.jsp?success=registered");
        } else {
            request.setAttribute("errorMessage", "Registration failed. Please try again.");
            request.getRequestDispatcher("register.jsp").forward(request, response);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("register.jsp").forward(request, response);
    }
}
