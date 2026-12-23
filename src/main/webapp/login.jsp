<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="util.Csrf, util.Validation" %>
<%
    // Already logged in? Go home.
    if (session.getAttribute("userId") != null) {
        String target = Validation.safeRedirect(request.getParameter("redirect"), "index.jsp");
        response.sendRedirect(target);
        return;
    }

    String errorMessage = (String) request.getAttribute("errorMessage");
    String csrfToken = Csrf.token(request.getSession());
    String emailValue = request.getParameter("email") != null ? request.getParameter("email") : "";
    String redirect = Validation.trim(request.getParameter("redirect"));
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Login - Cinema Myanmar</title>
<link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;700&display=swap" rel="stylesheet" />
<style>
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
    input[type=email],input[type=password] {width:100%;padding:0.6rem 1rem;font-size:1rem;
        border-radius:8px;border:2px solid #02e296;background:#142233;color:#e0e6f0;
        box-shadow:inset 0 0 6px #02e296bb;outline:none;transition:border-color 0.3s;}
    input[type=email]:focus,input[type=password]:focus {border-color:#00f0c0;box-shadow:0 0 10px #00f0c0;}
    .error {color:#ff4c4c;font-weight:700;text-align:center;text-shadow:0 0 3px #ff4c4cbb;}
    .success {color:#02e296;font-weight:700;text-align:center;text-shadow:0 0 3px #02e296bb;}
    button.login-btn {margin-top:1rem;width:100%;background:linear-gradient(90deg,#02e296,#00f0c0);
        border:none;border-radius:12px;padding:1rem;font-weight:700;font-size:1.2rem;color:#0d111e;cursor:pointer;
        box-shadow:0 0 20px #02e296cc;}
    button.login-btn:hover {background:linear-gradient(90deg,#00f0c0,#02e296);}
    .signup-link {text-align:center;margin-top:1rem;font-size:0.9rem;color:#a0d9c8;}
    .signup-link a {color:#02e296;font-weight:600;text-decoration:none;}
    .signup-link a:hover {text-decoration:underline;color:#00f0c0;}
</style>
</head>
<body>
<main class="login-container">
    <h1>Login to Cinema Myanmar</h1>
    <% if(errorMessage != null){ %><div class="error"><%= Validation.escapeHtml(errorMessage) %></div><% } %>
    <% if("registered".equals(request.getParameter("success"))){ %>
        <div class="success">Registration successful! Please login to continue.</div>
    <% } %>
    <form method="POST" action="<%= request.getContextPath() %>/login">
        <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>"/>
        <% if(redirect != null && !redirect.isEmpty()){ %>
            <input type="hidden" name="redirect" value="<%= Validation.escapeHtml(redirect) %>"/>
        <% } %>
        <label for="email">Email Address</label>
        <input type="email" id="email" name="email" placeholder="you@example.com" 
               value="<%= Validation.escapeHtml(emailValue) %>" required autocomplete="email"/>
        <label for="password">Password</label>
        <input type="password" id="password" name="password" placeholder="Enter your password" required autocomplete="current-password"/>
        <button type="submit" class="login-btn">Log In</button>
    </form>
    <div class="signup-link">
        Don't have an account? <a href="register.jsp">Sign up here</a><br>
        Admin? Login as Admin <a href="adminLogin.jsp">Admin</a>
    </div>
</main>
</body>
</html>
