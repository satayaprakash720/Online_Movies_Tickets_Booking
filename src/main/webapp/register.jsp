<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="util.Csrf, util.Validation" %>
<%
    // Already logged in? Go home.
    if (session.getAttribute("userId") != null) {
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
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Sign Up - Cinema Myanmar</title>
<link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;700&display=swap" rel="stylesheet" />
<style>
/* reuse login.css */
*{box-sizing:border-box;}
body {margin:0;padding:0;font-family:"Montserrat",sans-serif;
      background-image:url('poster/main.jpg');background-size:cover;
      background-position:center;color:#e0e6f0;min-height:100vh;
      display:flex;justify-content:center;align-items:center;padding:2rem;}
.login-container {background:rgba(17,34,51,0.95);border-radius:16px;
                  max-width:400px;width:100%;padding:2.5rem 2rem;
                  display:flex;flex-direction:column;gap:1.5rem;box-shadow:0 0 30px #02e296aa;}
h1 {font-weight:700;font-size:2rem;color:#02e296;text-align:center;text-shadow:0 0 8px #02e296aa;margin-bottom:1rem;}
label {display:block;margin-bottom:0.4rem;font-weight:600;color:#02e296;}
input[type=text],input[type=email],input[type=password]{width:100%;padding:0.6rem 1rem;font-size:1rem;
    border-radius:8px;border:2px solid #02e296;background:#142233;color:#e0e6f0;
    box-shadow:inset 0 0 6px #02e296bb;outline:none;transition:border-color 0.3s;}
input:focus{border-color:#00f0c0;box-shadow:0 0 10px #00f0c0;}
.error {color:#ff4c4c;font-weight:700;text-align:center;text-shadow:0 0 3px #ff4c4cbb;}
.success {color:#02e296;font-weight:700;text-align:center;text-shadow:0 0 3px #02e296bb;}
button.login-btn {margin-top:1rem;width:100%;background:linear-gradient(90deg,#02e296,#00f0c0);
    border:none;border-radius:12px;padding:1rem;font-weight:700;font-size:1.2rem;color:#0d111e;cursor:pointer;
    box-shadow:0 0 20px #02e296cc;}
button.login-btn:hover{background:linear-gradient(90deg,#00f0c0,#02e296);}
.signup-link{text-align:center;margin-top:1rem;font-size:0.9rem;color:#a0d9c8;}
.signup-link a{color:#02e296;font-weight:600;text-decoration:none;}
.signup-link a:hover{text-decoration:underline;color:#00f0c0;}
</style>
</head>
<body>
<main class="login-container">
<h1>Sign Up for Cinema Myanmar</h1>
<% if(errorMessage!=null){ %><div class="error"><%= Validation.escapeHtml(errorMessage) %></div><% } %>
<form method="POST" action="<%= request.getContextPath() %>/register">
    <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>"/>

    <label for="fullName">Full Name</label>
    <input type="text" id="fullName" name="fullName" placeholder="Your full name" required maxlength="120"
           value="<%= Validation.escapeHtml(fullNameValue) %>"/>

    <label for="email">Email Address</label>
    <input type="email" id="email" name="email" placeholder="you@example.com" required maxlength="190"
           value="<%= Validation.escapeHtml(emailValue) %>"/>

    <label for="phone">Phone</label>
    <input type="text" id="phone" name="phone" placeholder="09xxxxxxx" maxlength="30"
           value="<%= Validation.escapeHtml(phoneValue) %>"/>

    <label for="password">Password</label>
    <input type="password" id="password" name="password" placeholder="At least 8 characters" required minlength="8" maxlength="72" autocomplete="new-password"/>

    <label for="confirmPassword">Confirm Password</label>
    <input type="password" id="confirmPassword" name="confirmPassword" placeholder="Re-enter your password" required minlength="8" maxlength="72" autocomplete="new-password"/>

    <button type="submit" class="login-btn">Sign Up</button>
</form>
<div class="signup-link">
    Already have an account? <a href="login.jsp">Log in here</a> <br>
        Admin? Login as Admin <a href="adminLogin.jsp">Admin</a>
</div>
</main>
</body>
</html>
