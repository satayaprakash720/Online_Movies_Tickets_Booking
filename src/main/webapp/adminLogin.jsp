<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="util.Csrf, util.Validation" %>
<%
    String errorMessage = (String) request.getAttribute("errorMessage");
    if (errorMessage == null) {
        errorMessage = Validation.trim(request.getParameter("error"));
    }
    String csrfToken = Csrf.token(request.getSession());
    String emailValue = request.getAttribute("email") != null
            ? String.valueOf(request.getAttribute("email")) : "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login - Cinema</title>
    <style>
        body {
            margin:0;
            font-family: Arial, sans-serif;
            background-color: #0f1624;
            color: #dde4ee;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
        }
        .login-container {
            background-color: #1a2739;
            padding: 2rem;
            border-radius: 12px;
            width: 350px;
            box-shadow: 0 0 20px rgba(0,0,0,0.5);
        }
        h2 {
            color: #ffda00;
            text-align: center;
            margin-bottom: 1.5rem;
        }
        input[type="email"], input[type="password"] {
            width: 100%;
            padding: 0.75rem;
            margin-bottom: 1rem;
            border-radius: 6px;
            border: 1px solid #2a3a4d;
            background-color: #0f1624;
            color: #dde4ee;
        }
        button {
            width: 100%;
            padding: 0.75rem;
            background-color: #ffda00;
            border: none;
            border-radius: 6px;
            font-weight: bold;
            color: #0f1624;
            cursor: pointer;
            font-size: 1rem;
        }
        button:hover {
            filter: brightness(1.15);
        }
        .error {
            color: #ff6b6b;
            margin-bottom: 1rem;
            text-align: center;
        }
        .back-link {
            display: block;
            text-align: center;
            margin-top: 1rem;
            color: #16c79c;
            text-decoration: none;
        }
    </style>
</head>
<body>
    <div class="login-container">
        <h2>Admin Login</h2>
        <% if(errorMessage != null) { %>
            <div class="error"><%= Validation.escapeHtml(errorMessage) %></div>
        <% } %>
        <form action="<%= request.getContextPath() %>/AdminLoginServlet" method="post">
            <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
            <input type="email" name="email" placeholder="Email" value="<%= Validation.escapeHtml(emailValue) %>" required autocomplete="username">
            <input type="password" name="password" placeholder="Password" required autocomplete="current-password">
            <button type="submit">Login</button>
        </form>
        <a class="back-link" href="<%= request.getContextPath() %>/index.jsp">Back to Home</a>
    </div>
</body>
</html>
