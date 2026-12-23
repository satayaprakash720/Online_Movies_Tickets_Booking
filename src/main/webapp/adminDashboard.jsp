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
    String ctx = request.getContextPath();
    request.setAttribute("activeNav", "");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Admin dashboard — Cinema</title>
    <%@ include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<%@ include file="/WEB-INF/jspf/site-header.jspf" %>

<main id="main" class="container page-pad">
    <div class="page-hero-row">
        <div>
            <span class="eyebrow">Admin panel</span>
            <h1 style="font-size:clamp(2rem,4.2vw,2.8rem);margin-bottom:8px;">Cinema <span class="gradient-text">dashboard</span></h1>
            <p class="muted" style="margin:0;">Welcome back, <%= Validation.escapeHtml(adminName != null ? adminName : "Administrator") %>. Manage movies, users and bookings from one place.</p>
        </div>
        <div style="display:flex;gap:10px;flex-wrap:wrap;">
            <a href="<%= ctx %>/Movies.jsp" class="btn btn-secondary">← View site</a>
            <a href="<%= ctx %>/addMovie.jsp" class="btn btn-primary">+ Add new movie</a>
        </div>
    </div>

    <% if (successMessage != null && !successMessage.isEmpty()) { %>
        <div class="alert alert-success" role="status" style="margin-top:20px;"><%= Validation.escapeHtml(successMessage) %></div>
    <% } %>
    <% if (errorMessage != null && !errorMessage.isEmpty()) { %>
        <div class="alert alert-error" role="alert" style="margin-top:20px;"><%= Validation.escapeHtml(errorMessage) %></div>
    <% } %>

    <section class="admin-stats" aria-label="Statistics">
        <div class="stat-card accent">
            <div class="stat-label">Total movies</div>
            <div class="stat-number"><%= movies.size() %></div>
        </div>
        <div class="stat-card mint">
            <div class="stat-label">Total users</div>
            <div class="stat-number"><%= totalUsers %></div>
        </div>
        <div class="stat-card violet">
            <div class="stat-label">Confirmed bookings</div>
            <div class="stat-number"><%= totalBookings %></div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Total revenue</div>
            <div class="stat-number"><%= String.format("%,.0f", totalRevenue) %> <span style="font-size:0.55em;font-weight:700;color:var(--muted);">MMK</span></div>
        </div>
    </section>

    <div class="admin-tabs" role="tablist" aria-label="Dashboard sections">
        <button type="button" class="admin-tab tab active" data-tab-target="movies" role="tab" aria-selected="true">Movies</button>
        <button type="button" class="admin-tab tab" data-tab-target="users" role="tab" aria-selected="false">Users</button>
        <button type="button" class="admin-tab tab" data-tab-target="bookings" role="tab" aria-selected="false">Bookings</button>
    </div>

    <!-- Movies Tab -->
    <div id="movies" class="tab-content active">
        <div class="table-card">
            <div class="table-wrap">
                <table class="data-table">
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
                            <td><strong>#<%= m.getId() %></strong></td>
                            <td><div class="cell-title"><span><%= mTitle %></span></div></td>
                            <td><span class="badge badge-muted"><%= Validation.escapeHtml(m.getGenre() != null ? m.getGenre() : "-") %></span></td>
                            <td><span class="badge badge-amber">★ <%= m.getRating() != null ? m.getRating() : "N/A" %></span></td>
                            <td><div class="cell-desc"><%= Validation.escapeHtml(mDesc != null ? mDesc : "No description") %></div></td>
                            <td>
                                <% if (m.getPosterUrl() != null && !m.getPosterUrl().trim().isEmpty()) { %>
                                    <img src="<%= Validation.escapeHtml(m.getPosterUrl()) %>" alt="<%= mTitle %>" width="42" height="60" style="object-fit:cover;border-radius:8px;border:1px solid var(--border);" loading="lazy">
                                <% } else { %>
                                    <span class="badge badge-muted">No image</span>
                                <% } %>
                            </td>
                            <td>
                                <div class="table-actions">
                                    <a href="<%= ctx %>/EditMovieServlet?id=<%= m.getId() %>" class="btn btn-secondary btn-sm">Edit</a>
                                    <form action="<%= ctx %>/DeleteMovieServlet" method="post" onsubmit="return confirm('Delete this movie and all its showtimes?');">
                                        <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
                                        <input type="hidden" name="id" value="<%= m.getId() %>">
                                        <button type="submit" class="btn btn-danger-soft btn-sm">Delete</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        <%  }
                           } else { %>
                        <tr class="empty-row">
                            <td colspan="7"><strong>No movies found</strong>Add your first movie using the "Add new movie" button above.</td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Users Tab -->
    <div id="users" class="tab-content">
        <div class="table-card">
            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Full name</th>
                            <th>Email</th>
                            <th>Phone</th>
                            <th>Role</th>
                            <th>Registered</th>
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
                            <td><strong>#<%= user.getId() %></strong></td>
                            <td><strong><%= Validation.escapeHtml(uName) %></strong></td>
                            <td><%= Validation.escapeHtml(user.getEmail() != null ? user.getEmail() : "N/A") %></td>
                            <td><%= Validation.escapeHtml(user.getPhone() != null && !user.getPhone().isEmpty() ? user.getPhone() : "-") %></td>
                            <td>
                                <span class="badge <%= "admin".equalsIgnoreCase(user.getRole()) ? "badge-admin" : "badge-mint" %>">
                                    <%= Validation.escapeHtml(user.getRole() != null ? user.getRole().toUpperCase() : "USER") %>
                                </span>
                            </td>
                            <td class="cell-nowrap"><%= user.getCreatedAt() != null ? fmt.format(user.getCreatedAt()) : "-" %></td>
                            <td>
                                <div class="table-actions">
                                    <a href="<%= ctx %>/UserDetailsServlet?id=<%= user.getId() %>" class="btn btn-secondary btn-sm">View</a>
                                    <form action="<%= ctx %>/DeleteUserServlet" method="post" onsubmit="return confirm('Delete this user and all their bookings? This cannot be undone.');">
                                        <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
                                        <input type="hidden" name="user_id" value="<%= user.getId() %>">
                                        <button type="submit" class="btn btn-danger-soft btn-sm">Delete</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        <%  }
                           } else { %>
                        <tr class="empty-row">
                            <td colspan="7"><strong>No users found</strong>Registered users will appear here.</td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Bookings Tab -->
    <div id="bookings" class="tab-content">
        <div class="table-card">
            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Booking</th>
                            <th>User</th>
                            <th>Movie</th>
                            <th>Show date</th>
                            <th>Show time</th>
                            <th>Theater</th>
                            <th>Seats</th>
                            <th>Total</th>
                            <th>Status</th>
                            <th>Booked on</th>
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
                            <td><strong><%= Validation.escapeHtml(booking.getMovieTitle() != null ? booking.getMovieTitle() : "Unknown Movie") %></strong></td>
                            <td class="cell-nowrap"><%= Validation.escapeHtml(booking.getShowDate() != null ? booking.getShowDate() : "-") %></td>
                            <td class="cell-nowrap"><%= Validation.escapeHtml(booking.getShowTime() != null ? booking.getShowTime() : "-") %></td>
                            <td><%= Validation.escapeHtml(booking.getTheater() != null ? booking.getTheater() : "-") %></td>
                            <td><%= Validation.escapeHtml(booking.getSeats() != null ? booking.getSeats() : "-") %></td>
                            <td class="price-cell"><%= String.format("%,.0f", booking.getTotalPrice()) %> MMK</td>
                            <td><span class="status <%= statusClass %>"><%= Validation.escapeHtml(status.toUpperCase()) %></span></td>
                            <td class="cell-nowrap"><%= booking.getBookingDate() != null ? fmt.format(booking.getBookingDate()) : "-" %></td>
                        </tr>
                        <%  }
                           } else { %>
                        <tr class="empty-row">
                            <td colspan="10"><strong>No bookings found</strong>Bookings will appear here when users make reservations.</td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</main>

<%@ include file="/WEB-INF/jspf/site-footer.jspf" %>
</body>
</html>
