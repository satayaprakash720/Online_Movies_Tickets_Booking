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
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>User Details - Admin Dashboard</title>
    <style>
        body { font-family: Arial, sans-serif; background-color: rgb(104, 119, 97); margin: 0; padding: 0; }
        .container { max-width: 1200px; margin: 20px auto; background: white; padding: 20px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        header { background: rgb(104, 119, 97); color: #fff; text-align: center; padding: 1rem; border-bottom: 3px solid #ffda00; margin-bottom: 20px; }
        header h1 { margin: 0.3rem 0; }
        header p { margin: 0; }
        .user-header { background: #34495e; color: white; padding: 20px; border-radius: 8px; margin-bottom: 20px; }
        .user-header h1 { margin: 0 0 5px 0; }
        .user-info { display: grid; grid-template-columns: 1fr 1fr; gap: 15px; margin: 20px 0; }
        .info-card { background: #f8f9fa; padding: 15px; border-radius: 5px; border-left: 4px solid #34495e; color: #222; }
        .btn { display: inline-block; padding: 10px 20px; margin: 5px; text-decoration: none; border-radius: 5px; color: white; text-align: center; transition: all 0.3s ease; border: none; cursor: pointer; font-size: 14px; }
        .btn:hover { opacity: 0.9; transform: translateY(-2px); box-shadow: 0 2px 5px rgba(0,0,0,0.2); }
        .btn-back { background: #6c757d; }
        .btn-delete { background: #dc3545; }
        .booking-section { margin-top: 30px; }
        .booking-table { width: 100%; border-collapse: collapse; margin-top: 15px; background: #fff; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }
        .booking-table th, .booking-table td { border: 1px solid #ddd; padding: 12px; text-align: left; }
        .booking-table th { background: #34495e; color: white; font-weight: bold; }
        .booking-table tr:nth-child(even) { background: #f8f9fa; }
        .no-bookings { text-align: center; padding: 30px; color: #666; background: #f8f9fa; border-radius: 5px; }
        .stats { display: flex; justify-content: space-around; margin: 20px 0; text-align: center; flex-wrap: wrap; }
        .stat-card { background: linear-gradient(135deg, #34495e, #2c3e50); color: white; padding: 25px; border-radius: 10px; flex: 1; margin: 10px; box-shadow: 0 4px 15px rgba(0,0,0,0.2); min-width: 200px; }
        .stat-number { font-size: 2.5em; font-weight: bold; color: #ffda00; margin-bottom: 10px; }
        .booking-status { padding: 6px 12px; border-radius: 20px; font-size: 12px; font-weight: bold; display: inline-block; }
        .status-confirmed { background: #d4edda; color: #155724; }
        .status-pending { background: #fff3cd; color: #856404; }
        .status-cancelled { background: #f8d7da; color: #721c24; }
        .error-message { background: #f8d7da; color: #721c24; padding: 15px; border-radius: 5px; margin: 10px 0; border: 1px solid #f5c6cb; }
        .success-message { background: #d4edda; color: #155724; padding: 15px; border-radius: 5px; margin: 10px 0; border: 1px solid #c3e6cb; }
        .action-buttons { text-align: center; margin-top: 30px; padding: 20px; background: #f8f9fa; border-radius: 8px; }
        .action-buttons form { display: inline; }
        @media (max-width: 768px) { .user-info { grid-template-columns: 1fr; } .stats { flex-direction: column; } }
    </style>
</head>
<body>
    <header>
        <h1>🎬 Admin Dashboard - User Details</h1>
        <p>Comprehensive user information and booking history</p>
    </header>

    <div class="container">
        <% if (success != null && !success.isEmpty()) { %>
            <div class="success-message">✅ <%= Validation.escapeHtml(success) %></div>
        <% } %>
        <% if (error != null && !error.isEmpty()) { %>
            <div class="error-message">❌ <%= Validation.escapeHtml(error) %></div>
        <% } %>

        <div class="user-header">
            <h1>👤 User Details</h1>
            <p>Complete information for <%= Validation.escapeHtml(fullName) %></p>
        </div>

        <div class="stats">
            <div class="stat-card">
                <div class="stat-number"><%= userBookings.size() %></div>
                <div>Total Bookings</div>
            </div>
            <div class="stat-card">
                <div class="stat-number">Ks <%= String.format("%,.0f", totalSpent) %></div>
                <div>Total Spent</div>
            </div>
            <div class="stat-card">
                <div class="stat-number"><%= "admin".equalsIgnoreCase(role) ? "👑" : "👤" %></div>
                <div>User Role</div>
            </div>
        </div>

        <div class="user-info">
            <div class="info-card"><strong>User ID:</strong> <%= user.getId() %></div>
            <div class="info-card"><strong>Full Name:</strong> <%= Validation.escapeHtml(fullName) %></div>
            <div class="info-card"><strong>Email:</strong> <%= Validation.escapeHtml(user.getEmail() != null ? user.getEmail() : "N/A") %></div>
            <div class="info-card"><strong>Phone:</strong> <%= Validation.escapeHtml(user.getPhone() != null && !user.getPhone().isEmpty() ? user.getPhone() : "Not provided") %></div>
            <div class="info-card">
                <strong>Role:</strong>
                <span class="booking-status <%= "admin".equalsIgnoreCase(role) ? "status-confirmed" : "status-pending" %>">
                    <%= Validation.escapeHtml(role.toUpperCase()) %>
                </span>
            </div>
            <div class="info-card">
                <strong>Registered:</strong>
                <%= user.getCreatedAt() != null ? fmt.format(user.getCreatedAt()) : "N/A" %>
            </div>
        </div>

        <div class="booking-section">
            <h2 style="color: #2c3e50; border-bottom: 2px solid #34495e; padding-bottom: 10px;">🎫 Booking History</h2>

            <% if (!userBookings.isEmpty()) { %>
                <div style="overflow-x: auto;">
                    <table class="booking-table">
                        <thead>
                            <tr>
                                <th>Booking ID</th>
                                <th>Movie</th>
                                <th>Total Price</th>
                                <th>Booking Date</th>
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
                                <td style="color: #28a745; font-weight: bold;">Ks <%= String.format("%,.0f", bPrice) %></td>
                                <td><%= bDate %></td>
                                <td><span class="booking-status <%= bStatusClass %>"><%= Validation.escapeHtml(bStatus.toUpperCase()) %></span></td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            <% } else { %>
                <div class="no-bookings">
                    <div style="font-size: 48px; margin-bottom: 10px;">🎬</div>
                    <h3>No Bookings Yet</h3>
                    <p>This user hasn't made any movie bookings.</p>
                </div>
            <% } %>
        </div>

        <div class="action-buttons">
            <a href="AdminDashboardServlet" class="btn btn-back">← Back to Dashboard</a>
            <form action="DeleteUserServlet" method="post" onsubmit="return confirm('Permanently delete this user? ALL their bookings will also be deleted!');">
                <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
                <input type="hidden" name="user_id" value="<%= user.getId() %>">
                <button type="submit" class="btn btn-delete">🗑️ Delete User</button>
            </form>
        </div>
    </div>
</body>
</html>
