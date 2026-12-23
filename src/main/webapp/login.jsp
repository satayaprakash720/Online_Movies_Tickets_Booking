<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="util.Csrf, util.Validation" %>
<%
    String redirectParam = Validation.trim(request.getParameter("redirect"));
    String redirectValue = Validation.trim((String) request.getAttribute("redirect"));
    if (redirectValue == null || redirectValue.isEmpty()) {
        redirectValue = redirectParam;
    }

    // Already signed in? Admins go to the dashboard, customers back to where they were headed.
    // Exception: a customer opening an admin URL may sign in with an admin account here,
    // and the old customer session is replaced on success.
    if (session.getAttribute("adminId") != null) {
        response.sendRedirect("AdminDashboardServlet");
        return;
    }
    boolean adminTarget = redirectValue != null
            && (redirectValue.startsWith("AdminDashboardServlet")
                || redirectValue.startsWith("addMovie.jsp")
                || redirectValue.startsWith("editMovie.jsp")
                || redirectValue.startsWith("userDetails.jsp")
                || redirectValue.startsWith("/admin")
                || redirectValue.contains("EditMovieServlet")
                || redirectValue.contains("UserDetailsServlet"));
    if (session.getAttribute("userId") != null && !adminTarget) {
        response.sendRedirect(Validation.safeRedirect(redirectValue, "index.jsp"));
        return;
    }
    String customerNotice = (session.getAttribute("userId") != null)
            ? "You're currently signed in as a customer. Sign in with an administrator account below to open the admin dashboard — this will switch accounts."
            : null;

    String errorMessage = (String) request.getAttribute("errorMessage");
    if (errorMessage == null) {
        errorMessage = Validation.trim(request.getParameter("error"));
    }
    String successMessage = "registered".equals(request.getParameter("success"))
            ? "Account created successfully. Sign in to continue." : null;

    String emailValue = request.getAttribute("email") != null
            ? String.valueOf(request.getAttribute("email"))
            : (request.getParameter("email") != null ? request.getParameter("email") : "");

    String csrfToken = Csrf.token(request.getSession());
    String ctx = request.getContextPath();
    request.setAttribute("activeNav", "");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Sign in — Cinema</title>
    <%@ include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<%@ include file="/WEB-INF/jspf/site-header.jspf" %>

<main id="main">
    <div class="auth-wrap">
        <section class="auth-visual" aria-hidden="true">
            <div class="auth-visual-bg" style="background-image:url('<%= ctx %>/poster/main.jpg')"></div>
            <div class="auth-visual-content">
                <span class="hero-badge"><span class="pulse-dot"></span> One login for everyone</span>
                <h2>Your seat is just<br><span class="gradient-text">one sign-in away.</span></h2>
                <p>Customers and administrators use the same secure sign-in. We detect your account type and take you to the right place automatically.</p>
                <ul class="auth-points">
                    <li>Book tickets and manage your bookings</li>
                    <li>Administrators land straight on the dashboard</li>
                    <li>Protected with CSRF tokens and hashed passwords</li>
                </ul>
            </div>
        </section>

        <section class="auth-card card">
            <span class="eyebrow">Welcome back</span>
            <h1>Sign in to Cinema</h1>
            <p class="auth-sub">Enter your account details below to continue.</p>

            <% if (successMessage != null) { %>
                <div class="alert alert-success" role="status"><%= Validation.escapeHtml(successMessage) %></div>
            <% } %>
            <% if (errorMessage != null && !errorMessage.isEmpty()) { %>
                <div class="alert alert-error" role="alert"><%= Validation.escapeHtml(errorMessage) %></div>
            <% } %>
            <% if (customerNotice != null) { %>
                <div class="alert alert-info" role="status"><%= Validation.escapeHtml(customerNotice) %></div>
            <% } %>

            <form method="POST" action="<%= ctx %>/login" class="auth-form" novalidate>
                <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
                <% if (redirectValue != null && !redirectValue.isEmpty()) { %>
                    <input type="hidden" name="redirect" value="<%= Validation.escapeHtml(redirectValue) %>">
                <% } %>

                <div class="form-group">
                    <label for="email">Email address</label>
                    <input type="email" id="email" name="email" placeholder="you@example.com"
                           value="<%= Validation.escapeHtml(emailValue) %>" required autocomplete="email" autofocus>
                </div>

                <div class="form-group">
                    <label for="password">Password</label>
                    <div class="pw-wrap">
                        <input type="password" id="password" name="password" placeholder="Enter your password"
                               required autocomplete="current-password">
                        <button type="button" class="pw-toggle" data-toggle-password="#password" aria-label="Show password">Show</button>
                    </div>
                </div>

                <button type="submit" class="btn btn-primary btn-lg btn-block">Sign in <span aria-hidden="true">→</span></button>
            </form>

            <div class="auth-note">
                <span class="badge badge-mint">Customers</span>
                <span class="badge badge-admin">Administrators</span>
                <p>Both account types use this same form — no separate admin login needed.</p>
            </div>

            <div class="auth-alt">
                New to Cinema? <a href="<%= ctx %>/register.jsp">Create an account</a>
            </div>
        </section>
    </div>
</main>

<%@ include file="/WEB-INF/jspf/site-footer.jspf" %>
</body>
</html>
