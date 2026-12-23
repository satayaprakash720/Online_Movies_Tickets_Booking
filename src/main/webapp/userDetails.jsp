<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="java.util.List, java.util.Collections, model.User, util.Csrf, util.Validation" %>
<%
    // Data is loaded by UserDetailsServlet (AdminFilter protects this page).
    User user = (User) request.getAttribute("user");
    if (user == null) {
        int id = Validation.parseInt(request.getParameter("id"), -1);
        response.sendRedirect(id > 0
                ? "UserDetailsServlet?id=" + id
                : "AdminDashboardServlet?error=User+not+found");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Object[]> userBookings = (List<Object[]>) request.getAttribute("userBookings");
    if (userBookings == null) userBookings = Collections.emptyList();
    double totalSpent = request.getAttribute("totalSpent") instanceof Number
            ? ((Number) request.getAttribute("totalSpent")).doubleValue() : 0.0;

    String csrfToken = Csrf.token(request.getSession());
    String success = Validation.trim(request.getParameter("success"));
    String error = Validation.trim(request.getParameter("error"));
    String role = user.getRole() != null ? user.getRole() : "user";
    String fullName = user.getFullName() != null ? user.getFullName() : "N/A";
    java.text.SimpleDateFormat fmt = new java.text.SimpleDateFormat("MMM dd, yyyy HH:mm");
    String ctx = request.getContextPath();
    String initials = fullName.trim().isEmpty() ? "U" : fullName.trim().substring(0, 1).toUpperCase();
    request.setAttribute("activeNav", "");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>User details — Cinema admin</title>
    <%@ include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<%@ include file="/WEB-INF/jspf/site-header.jspf" %>

<main id="main" class="container page-pad">
    <div class="form-page">
        <a href="<%= ctx %>/AdminDashboardServlet" class="back-link">← Back to dashboard</a>

        <% if (success != null && !success.isEmpty()) { %>
            <div class="alert alert-success" role="status"><%= Validation.escapeHtml(success) %></div>
        <% } %>
        <% if (error != null && !error.isEmpty()) { %>
            <div class="alert alert-error" role="alert"><%= Validation.escapeHtml(error) %></div>
        <% } %>

        <section class="card profile-card">
            <span class="avatar avatar-lg" aria-hidden="true"><%= Validation.escapeHtml(initials) %></span>
            <div class="profile-main">
                <span class="eyebrow" style="margin-bottom:6px;">User details</span>
                <h1><%= Validation.escapeHtml(fullName) %></h1>
                <p class="profile-email"><%= Validation.escapeHtml(user.getEmail() != null ? user.getEmail() : "N/A") %></p>
                <span class="badge <%= "admin".equalsIgnoreCase(role) ? "badge-admin" : "badge-mint" %>"><%= Validation.escapeHtml(role.toUpperCase()) %></span>
            </div>
        </section>

        <div class="admin-stats" style="margin-top:0;">
            <div class="stat-card violet">
                <div class="stat-label">Total bookings</div>
                <div class="stat-number"><%= userBookings.size() %></div>
            </div>
            <div class="stat-card mint">
                <div class="stat-label">Total spent</div>
                <div class="stat-number"><%= String.format("%,.0f", totalSpent) %> <span style="font-size:0.55em;font-weight:700;color:var(--muted);">MMK</span></div>
            </div>
            <div class="stat-card accent">
                <div class="stat-label">User role</div>
                <div class="stat-number" style="font-size:1.35rem;"><%= Validation.escapeHtml(role.toUpperCase()) %></div>
            </div>
        </div>

        <div class="profile-info-grid">
            <div class="profile-info-item"><small>User ID</small><strong>#<%= user.getId() %></strong></div>
            <div class="profile-info-item"><small>Full name</small><strong><%= Validation.escapeHtml(fullName) %></strong></div>
            <div class="profile-info-item"><small>Email</small><strong><%= Validation.escapeHtml(user.getEmail() != null ? user.getEmail() : "N/A") %></strong></div>
            <div class="profile-info-item"><small>Phone</small><strong><%= Validation.escapeHtml(user.getPhone() != null && !user.getPhone().isEmpty() ? user.getPhone() : "Not provided") %></strong></div>
            <div class="profile-info-item"><small>Role</small><strong><%= Validation.escapeHtml(role.toUpperCase()) %></strong></div>
            <div class="profile-info-item"><small>Registered</small><strong><%= user.getCreatedAt() != null ? fmt.format(user.getCreatedAt()) : "N/A" %></strong></div>
        </div>

        <section class="card admin-table-card">
            <h2>Booking history</h2>
            <% if (!userBookings.isEmpty()) { %>
                <div class="table-wrap">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Booking ID</th>
                                <th>Movie</th>
                                <th>Total price</th>
                                <th>Booking date</th>
                                <th>Status</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Object[] booking : userBookings) {
                                String bMovie = booking.length > 1 && booking[1] != null ? String.valueOf(booking[1]) : "Unknown Movie";
                                double bPrice = booking.length > 2 && booking[2] instanceof Number ? ((Number) booking[2]).doubleValue() : 0.0;
                                String bDate = booking.length > 3 && booking[3] != null ? fmt.format(booking[3]) : "-";
                                String bStatus = booking.length > 4 && booking[4] != null ? String.valueOf(booking[4]).toLowerCase() : "pending";
                                String bStatusClass = "cancelled".equals(bStatus) ? "status-cancelled"
                                        : ("confirmed".equals(bStatus) ? "status-confirmed" : "status-pending");
                            %>
                            <tr>
                                <td><strong>#<%= booking[0] %></strong></td>
                                <td><strong><%= Validation.escapeHtml(bMovie) %></strong></td>
                                <td class="price-cell"><%= String.format("%,.0f", bPrice) %> MMK</td>
                                <td class="cell-nowrap"><%= bDate %></td>
                                <td><span class="status <%= bStatusClass %>"><%= Validation.escapeHtml(bStatus.toUpperCase()) %></span></td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            <% } else { %>
                <div class="empty-state" style="padding:34px 20px;">
                    <div class="empty-icon" aria-hidden="true">🎬</div>
                    <h3>No bookings yet</h3>
                    <p>This user hasn't made any movie bookings.</p>
                </div>
            <% } %>
        </section>

        <div class="form-actions" style="border-top:none;padding-top:0;margin-top:8px;">
            <a href="<%= ctx %>/AdminDashboardServlet" class="btn btn-secondary">← Back to dashboard</a>
            <form action="<%= ctx %>/DeleteUserServlet" method="post" style="margin:0;" onsubmit="return confirm('Permanently delete this user? ALL their bookings will also be deleted!');">
                <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
                <input type="hidden" name="user_id" value="<%= user.getId() %>">
                <button type="submit" class="btn btn-danger-soft">Delete user</button>
            </form>
        </div>
    </div>
</main>

<%@ include file="/WEB-INF/jspf/site-footer.jspf" %>
</body>
</html>
