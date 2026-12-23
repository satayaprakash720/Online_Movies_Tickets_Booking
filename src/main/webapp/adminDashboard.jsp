<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="java.util.List, java.util.Collections, model.Movie, model.User, model.Booking, util.Csrf, util.Validation" %>
<%
    // Data is loaded and forwarded by AdminDashboardServlet (AdminFilter protects this page).
    if (request.getAttribute("movies") == null) {
        response.sendRedirect("AdminDashboardServlet");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Movie> movies = (List<Movie>) request.getAttribute("movies");
    @SuppressWarnings("unchecked")
    List<User> users = (List<User>) request.getAttribute("users");
    @SuppressWarnings("unchecked")
    List<Booking> bookings = (List<Booking>) request.getAttribute("bookings");
    if (movies == null) movies = Collections.emptyList();
    if (users == null) users = Collections.emptyList();
    if (bookings == null) bookings = Collections.emptyList();

    int totalUsers = request.getAttribute("totalUsers") instanceof Number
            ? ((Number) request.getAttribute("totalUsers")).intValue() : 0;
    int totalBookings = request.getAttribute("totalBookings") instanceof Number
            ? ((Number) request.getAttribute("totalBookings")).intValue() : 0;
    double totalRevenue = request.getAttribute("totalRevenue") instanceof Number
            ? ((Number) request.getAttribute("totalRevenue")).doubleValue() : 0.0;

    String successMessage = Validation.trim((String) request.getAttribute("successMessage"));
    String errorMessage = Validation.trim((String) request.getAttribute("errorMessage"));
    String csrfToken = Csrf.token(request.getSession());
    String adminName = (String) session.getAttribute("adminName");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - Cinema Everywhere</title>
    <style>
        body { font-family: Arial, sans-serif; background-color: rgb(104, 119, 97); margin: 0; padding: 0; }
        header { background: rgb(104, 119, 97); color: #fff; text-align: center; padding: 1rem; border-bottom: 3px solid #ffda00; }
        header h1 { margin: 0.3rem 0; }
        header p { margin: 0; }
        main { padding: 1rem; max-width: 1400px; margin: 0 auto; }
        .section { background: #fff; margin: 20px 0; padding: 20px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .section h2 { color: #2c3e50; border-bottom: 2px solid #34495e; padding-bottom: 10px; margin-top: 0; font-size: 1.5em; }
        table { width: 100%; border-collapse: collapse; margin-top: 1rem; background: #fff; box-shadow: 0 1px 3px rgba(0,0,0,0.1); }
        table th, table td { border: 1px solid #ddd; padding: 10px; vertical-align: middle; text-align: center; }
        table th { background: #34495e; color: #fff; font-weight: bold; font-size: 14px; }
        table tr:nth-child(even) { background: #f8f9fa; }
        table tr:hover { background: #e9ecef; transition: background 0.3s ease; }
        .btn { display: inline-block; padding: 8px 16px; background: #28a745; color: #fff; text-decoration: none; border-radius: 4px; text-align: center; margin: 2px; font-size: 14px; border: none; cursor: pointer; transition: all 0.3s ease; }
        .btn:hover { opacity: 0.9; transform: translateY(-2px); box-shadow: 0 2px 5px rgba(0,0,0,0.2); }
        .btn-delete { background: #dc3545; }
        .btn-edit { background: #ffc107; color: #000; }
        .btn-view { background: #17a2b8; }
        .top-actions { margin-bottom: 2rem; text-align: center; padding: 20px; background: #fff; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .top-actions .btn { margin: 0 10px; padding: 12px 24px; font-size: 16px; font-weight: bold; }
        td img { display: block; margin: 0 auto; border-radius: 4px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .stats { display: flex; justify-content: space-around; margin: 20px 0; text-align: center; flex-wrap: wrap; }
        .stat-card { background: linear-gradient(135deg, #34495e, #2c3e50); color: white; padding: 25px; border-radius: 10px; flex: 1; margin: 10px; box-shadow: 0 4px 15px rgba(0,0,0,0.2); min-width: 200px; transition: transform 0.3s ease; }
        .stat-card:hover { transform: translateY(-5px); }
        .stat-number { font-size: 2.5em; font-weight: bold; color: #ffda00; margin-bottom: 10px; }
        .tab-container { margin: 20px 0; position: sticky; top: 0; z-index: 10; background: #fff; }
        .tabs { display: flex; background: #34495e; border-radius: 8px 8px 0 0; overflow: hidden; }
        .tab { padding: 15px 30px; background: #2c3e50; color: white; cursor: pointer; border: none; flex: 1; text-align: center; font-size: 16px; font-weight: bold; transition: all 0.3s ease; }
        .tab:hover { background: #3c5a7a; }
        .tab.active { background: #ffda00; color: #2c3e50; }
        .tab-content { display: none; background: white; padding: 20px; border-radius: 0 0 8px 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .tab-content.active { display: block; animation: fadeIn 0.5s ease; }
        @keyframes fadeIn { from { opacity: 0; } to { opacity: 1; } }
        .booking-status { padding: 6px 12px; border-radius: 20px; font-size: 12px; font-weight: bold; display: inline-block; }
        .status-confirmed { background: #d4edda; color: #155724; }
        .status-pending { background: #fff3cd; color: #856404; }
        .status-cancelled { background: #f8d7da; color: #721c24; }
        .error-message { background: #f8d7da; color: #721c24; padding: 15px; border-radius: 5px; margin: 10px 0; border: 1px solid #f5c6cb; }
        .success-message { background: #d4edda; color: #155724; padding: 15px; border-radius: 5px; margin: 10px 0; border: 1px solid #c3e6cb; }
        .action-buttons { display: flex; gap: 5px; flex-wrap: wrap; justify-content: center; align-items: center; }
        .action-buttons form { display: inline; margin: 0; }
        .table-responsive { overflow-x: auto; }
        .admin-bar { display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 10px; padding: 10px 1rem; background: #1a2739; }
        .admin-bar a { color: #ffda00; text-decoration: none; font-weight: 600; padding: 8px 14px; border: 1px solid #2a3a4d; border-radius: 6px; }
        .admin-bar a:hover { background: #ffda00; color: #1a2739; }
        @media (max-width: 768px) {
            .stats { flex-direction: column; }
            .stat-card { margin: 5px 0; }
            .tabs { flex-direction: column; }
            table { font-size: 14px; }
            .top-actions .btn { display: block; margin: 5px 0; width: 100%; }
        }
    </style>
</head>
<body>
<div class="admin-bar">
    <a href="Movies.jsp">← Back to Movies</a>
    <span style="color:#dde4ee;">Signed in as: <strong><%= Validation.escapeHtml(adminName != null ? adminName : "Administrator") %></strong></span>
    <form action="logout" method="post" style="margin:0;"><input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>"><button type="submit" style="background:none;border:none;color:#ffda00;font:inherit;font-weight:600;cursor:pointer;padding:8px 14px;">Logout</button></form>
</div>

<header>
    <h1>🎬 Admin Dashboard - Cinema Management System</h1>
    <p>Manage movies, users, and bookings efficiently</p>
</header>

<main>
    <% if (successMessage != null && !successMessage.isEmpty()) { %>
        <div class="success-message"><%= Validation.escapeHtml(successMessage) %></div>
    <% } %>
    <% if (errorMessage != null && !errorMessage.isEmpty()) { %>
        <div class="error-message"><%= Validation.escapeHtml(errorMessage) %></div>
    <% } %>

    <!-- Statistics Cards -->
    <div class="stats">
        <div class="stat-card">
            <div class="stat-number"><%= movies.size() %></div>
            <div>🎥 Total Movies</div>
        </div>
        <div class="stat-card">
            <div class="stat-number"><%= totalUsers %></div>
            <div>👥 Total Users</div>
        </div>
        <div class="stat-card">
            <div class="stat-number"><%= totalBookings %></div>
            <div>🎫 Confirmed Bookings</div>
        </div>
        <div class="stat-card">
            <div class="stat-number"><%= String.format("%,.0f", totalRevenue) %> MMK</div>
            <div>💰 Total Revenue</div>
        </div>
    </div>

    <!-- Quick Actions -->
    <div class="top-actions">
        <a href="addMovie.jsp" class="btn">➕ Add New Movie</a>
    </div>

    <!-- Tabs -->
    <div class="tab-container">
        <div class="tabs">
            <button type="button" class="tab active" onclick="showTab('movies', this)">🎬 Movies Management</button>
            <button type="button" class="tab" onclick="showTab('users', this)">👥 Users Management</button>
            <button type="button" class="tab" onclick="showTab('bookings', this)">🎫 View Bookings</button>
        </div>
    </div>

    <!-- Movies Tab -->
    <div id="movies" class="tab-content active">
        <div class="section">
            <h2>🎬 All Movies (<%= movies.size() %>)</h2>
            <div class="table-responsive">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Title</th>
                            <th>Genre</th>
                            <th>Rating</th>
                            <th>Description</th>
                            <th>Poster</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (!movies.isEmpty()) {
                            for (Movie m : movies) {
                                String mTitle = Validation.escapeHtml(m.getTitle());
                                String mDesc = m.getDescription();
                                if (mDesc != null && mDesc.length() > 100) {
                                    mDesc = mDesc.substring(0, 100) + "...";
                                }
                        %>
                        <tr>
                            <td><strong><%= m.getId() %></strong></td>
                            <td><strong><%= mTitle %></strong></td>
                            <td><%= Validation.escapeHtml(m.getGenre() != null ? m.getGenre() : "-") %></td>
                            <td><span style="color: #d39e00; font-weight: bold;">⭐ <%= m.getRating() != null ? m.getRating() : "N/A" %></span></td>
                            <td style="max-width: 250px; text-align: left;"><%= Validation.escapeHtml(mDesc != null ? mDesc : "No description") %></td>
                            <td>
                                <% if (m.getPosterUrl() != null && !m.getPosterUrl().trim().isEmpty()) { %>
                                    <img src="<%= Validation.escapeHtml(m.getPosterUrl()) %>" alt="<%= mTitle %>" width="60" height="90" style="object-fit: cover;">
                                <% } else { %>
                                    <div style="width: 60px; height: 90px; margin: 0 auto; background: #f0f0f0; display: flex; align-items: center; justify-content: center; color: #666; font-size: 11px;">No Image</div>
                                <% } %>
                            </td>
                            <td>
                                <div class="action-buttons">
                                    <a href="EditMovieServlet?id=<%= m.getId() %>" class="btn btn-edit">✏️ Edit</a>
                                    <form action="DeleteMovieServlet" method="post" onsubmit="return confirm('Delete this movie and all its showtimes?');">
                                        <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
                                        <input type="hidden" name="id" value="<%= m.getId() %>">
                                        <button type="submit" class="btn btn-delete">🗑️ Delete</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        <%  }
                           } else { %>
                        <tr>
                            <td colspan="7" style="padding: 30px; color: #666;">
                                <strong>No movies found</strong><br>
                                <small>Add your first movie using the "Add New Movie" button above</small>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Users Tab -->
    <div id="users" class="tab-content">
        <div class="section">
            <h2>👥 All Registered Users (<%= users.size() %>)</h2>
            <div class="table-responsive">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Full Name</th>
                            <th>Email</th>
                            <th>Phone</th>
                            <th>Role</th>
                            <th>Registration Date</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (!users.isEmpty()) {
                            java.text.SimpleDateFormat fmt = new java.text.SimpleDateFormat("MMM dd, yyyy HH:mm");
                            for (User user : users) {
                                String uName = user.getFullName() != null ? user.getFullName() : "N/A";
                        %>
                        <tr>
                            <td><strong><%= user.getId() %></strong></td>
                            <td><strong><%= Validation.escapeHtml(uName) %></strong></td>
                            <td><%= Validation.escapeHtml(user.getEmail() != null ? user.getEmail() : "N/A") %></td>
                            <td><%= Validation.escapeHtml(user.getPhone() != null && !user.getPhone().isEmpty() ? user.getPhone() : "-") %></td>
                            <td>
                                <span class="booking-status <%= "admin".equalsIgnoreCase(user.getRole()) ? "status-confirmed" : "status-pending" %>">
                                    <%= Validation.escapeHtml(user.getRole() != null ? user.getRole().toUpperCase() : "USER") %>
                                </span>
                            </td>
                            <td><%= user.getCreatedAt() != null ? fmt.format(user.getCreatedAt()) : "-" %></td>
                            <td>
                                <div class="action-buttons">
                                    <a href="UserDetailsServlet?id=<%= user.getId() %>" class="btn btn-view">👁️ View</a>
                                    <form action="DeleteUserServlet" method="post" onsubmit="return confirm('Delete this user and all their bookings? This cannot be undone.');">
                                        <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
                                        <input type="hidden" name="user_id" value="<%= user.getId() %>">
                                        <button type="submit" class="btn btn-delete">🗑️ Delete</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        <%  }
                           } else { %>
                        <tr>
                            <td colspan="7" style="padding: 30px; color: #666;">
                                <strong>No users found</strong>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Bookings Tab -->
    <div id="bookings" class="tab-content">
        <div class="section">
            <h2>🎫 All Movie Bookings (<%= bookings.size() %>)</h2>
            <div class="table-responsive">
                <table>
                    <thead>
                        <tr>
                            <th>Booking ID</th>
                            <th>User</th>
                            <th>Movie</th>
                            <th>Show Date</th>
                            <th>Show Time</th>
                            <th>Theater</th>
                            <th>Seats</th>
                            <th>Total Price</th>
                            <th>Status</th>
                            <th>Booking Date</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (!bookings.isEmpty()) {
                            java.text.SimpleDateFormat fmt = new java.text.SimpleDateFormat("MMM dd, yyyy HH:mm");
                            for (Booking booking : bookings) {
                                String status = booking.getStatus() != null ? booking.getStatus().toLowerCase() : "pending";
                                String statusClass = "cancelled".equals(status) ? "status-cancelled"
                                        : ("confirmed".equals(status) ? "status-confirmed" : "status-pending");
                        %>
                        <tr>
                            <td><strong>#<%= booking.getId() %></strong></td>
                            <td><%= Validation.escapeHtml(booking.getUserName() != null ? booking.getUserName() : "Unknown User") %></td>
                            <td><%= Validation.escapeHtml(booking.getMovieTitle() != null ? booking.getMovieTitle() : "Unknown Movie") %></td>
                            <td><%= Validation.escapeHtml(booking.getShowDate() != null ? booking.getShowDate() : "-") %></td>
                            <td><%= Validation.escapeHtml(booking.getShowTime() != null ? booking.getShowTime() : "-") %></td>
                            <td><%= Validation.escapeHtml(booking.getTheater() != null ? booking.getTheater() : "-") %></td>
                            <td><%= Validation.escapeHtml(booking.getSeats() != null ? booking.getSeats() : "-") %></td>
                            <td style="color: #28a745; font-weight: bold;"><%= String.format("%,.0f", booking.getTotalPrice()) %> MMK</td>
                            <td><span class="booking-status <%= statusClass %>"><%= Validation.escapeHtml(status.toUpperCase()) %></span></td>
                            <td><%= booking.getBookingDate() != null ? fmt.format(booking.getBookingDate()) : "-" %></td>
                        </tr>
                        <%  }
                           } else { %>
                        <tr>
                            <td colspan="10" style="padding: 30px; color: #666;">
                                <strong>No bookings found</strong><br>
                                <small>Bookings will appear here when users make reservations</small>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</main>

<script>
    function showTab(tabName, button) {
        var contents = document.getElementsByClassName("tab-content");
        for (var i = 0; i < contents.length; i++) {
            contents[i].classList.remove("active");
        }
        var tabs = document.getElementsByClassName("tab");
        for (var j = 0; j < tabs.length; j++) {
            tabs[j].classList.remove("active");
        }
        document.getElementById(tabName).classList.add("active");
        button.classList.add("active");
    }
</script>
</body>
</html>
