package controller;

import dao.ContactDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.ContactMessage;
import util.Validation;

import java.io.IOException;

@WebServlet("/ContactServlet")
public class ContactServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String name = Validation.trim(request.getParameter("name"));
        String email = Validation.trim(request.getParameter("email"));
        String subject = Validation.trim(request.getParameter("subject"));
        String messageText = Validation.trim(request.getParameter("message"));

        String error = null;
        if (Validation.isBlank(name) || name.length() > 120) {
            error = "Please enter your name.";
        } else if (!Validation.isEmail(email)) {
            error = "Please enter a valid email address.";
        } else if (Validation.isBlank(subject) || subject.length() > 200) {
            error = "Please enter a subject.";
        } else if (Validation.isBlank(messageText) || messageText.length() > 4000) {
            error = "Please enter a message (up to 4000 characters).";
        }

        if (error != null) {
            request.setAttribute("message", error);
            request.setAttribute("messageType", "error");
            request.getRequestDispatcher("Contact.jsp").forward(request, response);
            return;
        }

        HttpSession session = request.getSession(false);
        Integer userId = null;
        if (session != null && session.getAttribute("userId") instanceof Integer) {
            userId = (Integer) session.getAttribute("userId");
        }

        ContactMessage message = new ContactMessage();
        message.setName(name);
        message.setEmail(email);
        message.setSubject(subject);
        message.setMessage(messageText);
        message.setUserId(userId);

        boolean saved = new ContactDAO().saveContactMessage(message);
        request.setAttribute("message", saved
                ? "Thank you for your message. We will get back to you soon."
                : "Sorry, your message could not be sent. Please try again.");
        request.setAttribute("messageType", saved ? "success" : "error");
        request.getRequestDispatcher("Contact.jsp").forward(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("Contact.jsp");
    }
}
