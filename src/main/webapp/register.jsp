<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="util.Csrf, util.Validation" %>
<%
    // Already signed in? Go home.
    if (session.getAttribute("userId") != null || session.getAttribute("adminId") != null) {
        response.sendRedirect("index.jsp");
        return;
    }

    String errorMessage = (String) request.getAttribute("errorMessage");
    String csrfToken = Csrf.token(request.getSession());
    String fullNameValue = request.getAttribute("fullName") != null
            ? String.valueOf(request.getAttribute("fullName")) : "";
    String emailValue = request.getAttribute("email") != null
            ? String.valueOf(request.getAttribute("email")) : "";
    String phoneValue = request.getAttribute("phone") != null
            ? String.valueOf(request.getAttribute("phone")) : "";
    String ctx = request.getContextPath();
    request.setAttribute("activeNav", "");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Create account — Cinema</title>
    <%@ include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<%@ include file="/WEB-INF/jspf/site-header.jspf" %>

<main id="main">
    <div class="auth-wrap">
        <section class="auth-visual" aria-hidden="true">
            <div class="auth-visual-bg" style="background-image:url('<%= ctx %>/poster/main2.jpeg')"></div>
            <div class="auth-visual-content">
                <span class="hero-badge"><span class="pulse-dot"></span> Join Cinema</span>
                <h2>Movie nights<br><span class="gradient-text">start here.</span></h2>
                <p>Create a free account to reserve seats, pay with your favourite wallet and keep every booking in one place.</p>
                <ul class="auth-points">
                    <li>Pick your exact seat from a live seat map</li>
                    <li>Pay quickly with KPay, Wave Pay or CB Pay</li>
                    <li>View or cancel bookings at any time</li>
                </ul>
            </div>
        </section>

        <section class="auth-card card">
            <span class="eyebrow">Get started</span>
            <h1>Create your account</h1>
            <p class="auth-sub">It only takes a minute — and it's free.</p>

            <% if (errorMessage != null && !errorMessage.trim().isEmpty()) { %>
                <div class="alert alert-error" role="alert"><%= Validation.escapeHtml(errorMessage) %></div>
            <% } %>

            <form method="POST" action="<%= ctx %>/register" class="auth-form" novalidate>
                <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">

                <div class="form-grid-2">
                    <div class="form-group">
                        <label for="fullName">Full name</label>
                        <input type="text" id="fullName" name="fullName" placeholder="Your full name" required maxlength="120"
                               value="<%= Validation.escapeHtml(fullNameValue) %>" autocomplete="name">
                    </div>
                    <div class="form-group">
                        <label for="phone">Phone number</label>
                        <input type="tel" id="phone" name="phone" placeholder="09xxxxxxxxx" maxlength="30"
                               value="<%= Validation.escapeHtml(phoneValue) %>" autocomplete="tel">
                    </div>
                </div>

                <div class="form-group">
                    <label for="email">Email address</label>
                    <input type="email" id="email" name="email" placeholder="you@example.com" required maxlength="190"
                           value="<%= Validation.escapeHtml(emailValue) %>" autocomplete="email">
                </div>

                <div class="form-group">
                    <label for="password">Password</label>
                    <div class="pw-wrap">
                        <input type="password" id="password" name="password" placeholder="At least 8 characters"
                               required minlength="8" maxlength="72" autocomplete="new-password">
                        <button type="button" class="pw-toggle" data-toggle-password="#password" aria-label="Show password">Show</button>
                    </div>
                </div>

                <div class="form-group">
                    <label for="confirmPassword">Confirm password</label>
                    <div class="pw-wrap">
                        <input type="password" id="confirmPassword" name="confirmPassword" placeholder="Re-enter your password"
                               required minlength="8" maxlength="72" autocomplete="new-password">
                        <button type="button" class="pw-toggle" data-toggle-password="#confirmPassword" aria-label="Show password">Show</button>
                    </div>
                    <span class="form-hint" id="pwMatchHint" aria-live="polite"></span>
                </div>

                <button type="submit" class="btn btn-primary btn-lg btn-block">Create account <span aria-hidden="true">→</span></button>
            </form>

            <div class="auth-alt">
                Already have an account? <a href="<%= ctx %>/login.jsp">Sign in here</a>
            </div>
        </section>
    </div>
</main>

<%@ include file="/WEB-INF/jspf/site-footer.jspf" %>
<script>
    (function () {
        var pw = document.getElementById("password");
        var confirm = document.getElementById("confirmPassword");
        var hint = document.getElementById("pwMatchHint");
        if (!pw || !confirm || !hint) return;
        function check() {
            if (!confirm.value) { hint.textContent = ""; return; }
            var match = pw.value === confirm.value;
            hint.textContent = match ? "Passwords match." : "Passwords do not match yet.";
            hint.style.color = match ? "var(--mint)" : "var(--rose)";
        }
        pw.addEventListener("input", check);
        confirm.addEventListener("input", check);
    })();
</script>
</body>
</html>
