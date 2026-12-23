<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="java.net.URLEncoder, java.nio.charset.StandardCharsets" %>
<%
    // Admin login was merged into the single unified login page.
    if (session.getAttribute("adminId") != null) {
        response.sendRedirect("AdminDashboardServlet");
        return;
    }

    StringBuilder target = new StringBuilder("login.jsp");
    String error = request.getParameter("error");
    String redirect = request.getParameter("redirect");
    String separator = "?";
    if (error != null && !error.trim().isEmpty()) {
        target.append(separator).append("error=").append(URLEncoder.encode(error, StandardCharsets.UTF_8));
        separator = "&";
    }
    if (redirect != null && !redirect.trim().isEmpty()) {
        target.append(separator).append("redirect=").append(URLEncoder.encode(redirect, StandardCharsets.UTF_8));
    }
    response.sendRedirect(target.toString());
%>
