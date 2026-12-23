<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="java.util.List, java.util.Collections, java.text.SimpleDateFormat, model.Booking, util.Csrf, util.Validation" %>
<%
    // Loaded and forwarded by BookingController?action=viewBookings (AuthFilter protects this JSP too).
    if (request.getAttribute("bookings") == null) {
        response.sendRedirect("BookingController?action=viewBookings");
        return;
    }
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Booking> bookings = (List<Booking>) request.getAttribute("bookings");
    if (bookings == null) bookings = Collections.emptyList();

    String userName = (String) session.getAttribute("userName");
    String userAvatar = "";
    if (userName != null && !userName.trim().isEmpty()) {
        String[] nameParts = userName.trim().split("\\s+");
        if (nameParts.length >= 2) {
            userAvatar = nameParts[0].substring(0, 1) + nameParts[nameParts.length - 1].substring(0, 1);
        } else {
            userAvatar = userName.substring(0, Math.min(2, userName.length()));
        }
        userAvatar = userAvatar.toUpperCase();
    }

    String successMessage = Validation.trim((String) request.getAttribute("successMessage"));
    String errorMessage = Validation.trim((String) request.getAttribute("errorMessage"));
    String csrfToken = Csrf.token(request.getSession());
    String ctx = request.getContextPath();
    SimpleDateFormat fmt = new SimpleDateFormat("MMM dd, yyyy HH:mm");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Bookings - Cinema</title>
    <style>
        * { box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            margin: 0; min-height: 100vh;
            background: linear-gradient(135deg, #0f1624 0%, #1a273d 100%);
            color: #e8edf5;
        }
        header {
            display: flex; justify-content: space-between; align-items: center; gap: 1rem;
            flex-wrap: wrap; padding: 0.9rem 1.6rem; background: #0b111c;
            border-bottom: 2px solid #ffda00;
        }
        .logo { font-size: 1.5rem; font-weight: 800; color: #ffda00; letter-spacing: 1px; }
        nav ul { display: flex; gap: 1rem; align-items: center; list-style: none; margin: 0; padding: 0; flex-wrap: wrap; }
        nav a { color: #dde4ee; text-decoration: none; font-weight: 600; font-size: 0.92rem; }
        nav a:hover { color: #ffda00; }
        .user-avatar {
            display: inline-flex; align-items: center; justify-content: center;
            width: 38px; height: 38px; border-radius: 50%;
            background: #ffda00; color: #0f1624; font-weight: 800;
        }
        .container { max-width: 1100px; margin: 2rem auto; padding: 0 1rem 3rem; }
        h1 { color: #ffda00; margin: 0 0 1.25rem; font-size: 1.7rem; }
        .alert { border-radius: 8px; padding: 0.85rem 1rem; margin-bottom: 1rem; font-weight: 600; }
        .alert-success { background: rgba(22, 199, 156, 0.15); border: 1px solid #16c79c; color: #7bf0d3; }
        .alert-error { background: rgba(220, 53, 69, 0.18); border: 1px solid #dc3545; color: #ff9ba5; }
        .booking-card {
            background: rgba(255, 255, 255, 0.05); border: 1px solid #2a3a4d;
            border-radius: 12px; padding: 1.2rem 1.35rem; margin-bottom: 1rem;
        }
        .booking-top { display: flex; justify-content: space-between; align-items: center; gap: 1rem; flex-wrap: wrap; margin-bottom: 0.85rem; }
        .booking-title { font-size: 1.15rem; font-weight: 800; color: #ffda00; }
        .booking-id { color: #8fa0b5; font-size: 0.85rem; margin-left: 0.4rem; }
        .status { padding: 0.3rem 0.75rem; border-radius: 999px; font-size: 0.75rem; font-weight: 800; letter-spacing: 0.5px; }
        .status-confirmed { background: rgba(22, 199, 156, 0.2); color: #7bf0d3; border: 1px solid #16c79c; }
        .status-pending { background: rgba(255, 218, 0, 0.15); color: #ffda00; border: 1px solid #ffda00; }
        .status-cancelled { background: rgba(220, 53, 69, 0.2); color: #ff9ba5; border: 1px solid #dc3545; }
        .booking-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 0.75rem 1.25rem; }
        .field small { display: block; color: #8fa0b5; font-size: 0.78rem; text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 0.2rem; }
        .field span { color: #e8edf5; font-size: 0.95rem; word-break: break-word; }
        .price { color: #16c79c !important; font-weight: 800; }
        .booking-actions { display: flex; justify-content: flex-end; gap: 0.75rem; margin-top: 1rem; flex-wrap: wrap; }
        .btn { display: inline-block; padding: 0.6rem 1.1rem; border-radius: 8px; text-decoration: none; font-weight: 700; font-size: 0.9rem; border: none; cursor: pointer; }
        .btn-primary { background: #ffda00; color: #0f1624; }
        .btn-primary:hover { background: #ffe44d; }
        .btn-cancel { background: #dc3545; color: #fff; }
        .btn-cancel:hover { background: #e35b68; }
        .empty { text-align: center; padding: 3rem 1rem; background: rgba(255, 255, 255, 0.05); border: 1px solid #2a3a4d; border-radius: 12px; }
        .empty h2 { margin: 0 0 0.5rem; color: #ffda00; }
        .empty p { color: #b9c4d4; margin: 0 0 1.25rem; }
    </style>
</head>
<body>
<header>
    <div class="logo">Cinema</div>
    <nav>
        <ul>
            <li><a href="<%= ctx %>/index.jsp">Home</a></li>
            <li><a href="<%= ctx %>/Movies.jsp">Movies</a></li>
            <li><a href="<%= ctx %>/BookingController?action=viewBookings">My Bookings</a></li>
            <li><span class="user-avatar" title="<%= Validation.escapeHtml(userName != null ? userName : "User") %>"><%= Validation.escapeHtml(userAvatar) %></span></li>
            <li><form action="<%= ctx %>/logout" method="post" style="margin:0;"><input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>"><button type="submit" style="background:none;border:none;color:#dde4ee;font:inherit;font-weight:600;font-size:0.92rem;cursor:pointer;padding:0;">Logout</button></form></li>
        </ul>
    </nav>
</header>

<div class="container">
    <h1>🎫 My Bookings</h1>

    <% if (successMessage != null && !successMessage.isEmpty()) { %>
        <div class="alert alert-success"><%= Validation.escapeHtml(successMessage) %></div>
    <% } %>
    <% if (errorMessage != null && !errorMessage.isEmpty()) { %>
        <div class="alert alert-error"><%= Validation.escapeHtml(errorMessage) %></div>
    <% } %>

    <% if (bookings.isEmpty()) { %>
        <div class="empty">
            <h2>No bookings yet</h2>
            <p>You haven't booked any movie tickets. Browse the latest movies and reserve your seats!</p>
            <a class="btn btn-primary" href="<%= ctx %>/Movies.jsp">Browse Movies</a>
        </div>
    <% } else {
        for (Booking booking : bookings) {
            String status = booking.getStatus() != null ? booking.getStatus().toLowerCase() : "pending";
            String statusClass = "cancelled".equals(status) ? "status-cancelled"
                    : ("confirmed".equals(status) ? "status-confirmed" : "status-pending");
            boolean canCancel = !"cancelled".equals(status);
    %>
        <div class="booking-card">
            <div class="booking-top">
                <div>
                    <span class="booking-title"><%= Validation.escapeHtml(booking.getMovieTitle() != null ? booking.getMovieTitle() : "Movie") %></span>
                    <span class="booking-id">Booking #<%= booking.getId() %></span>
                </div>
                <span class="status <%= statusClass %>"><%= Validation.escapeHtml(status.toUpperCase()) %></span>
            </div>

            <div class="booking-grid">
                <div class="field">
                    <small>Show Date</small>
                    <span><%= Validation.escapeHtml(booking.getShowDate() != null ? booking.getShowDate() : "-") %></span>
                </div>
                <div class="field">
                    <small>Show Time</small>
                    <span><%= Validation.escapeHtml(validationTime(booking.getShowTime())) %></span>
                </div>
                <div class="field">
                    <small>Theater</small>
                    <span><%= Validation.escapeHtml(booking.getTheater() != null ? booking.getTheater() : "Main Hall") %></span>
                </div>
                <div class="field">
                    <small>Seats</small>
                    <span><%= Validation.escapeHtml(booking.getSeats() != null ? booking.getSeats() : "-") %></span>
                </div>
                <div class="field">
                    <small>Payment</small>
                    <span><%= Validation.escapeHtml(booking.getPaymentMethod() != null ? booking.getPaymentMethod() : "-") %></span>
                </div>
                <div class="field">
                    <small>Transaction ID</small>
                    <span><%= Validation.escapeHtml(booking.getTransactionId() != null ? booking.getTransactionId() : "-") %></span>
                </div>
                <div class="field">
                    <small>Booked On</small>
                    <span><%= booking.getBookingDate() != null ? fmt.format(booking.getBookingDate()) : "-" %></span>
                </div>
                <div class="field">
                    <small>Total Amount</small>
                    <span class="price"><%= String.format("%,.0f", booking.getTotalPrice()) %> MMK</span>
                </div>
            </div>

            <% if (canCancel) { %>
            <div class="booking-actions">
                <form action="<%= ctx %>/BookingController" method="post" onsubmit="return confirm('Cancel this booking? Your seats will be released.');">
                    <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
                    <input type="hidden" name="action" value="cancelBooking">
                    <input type="hidden" name="bookingId" value="<%= booking.getId() %>">
                    <button type="submit" class="btn btn-cancel">Cancel Booking</button>
                </form>
            </div>
            <% } %>
        </div>
    <%  }
       } %>
</div>
</body>
</html>
<%!
    private static String validationTime(String value) {
        return util.Validation.toDisplayTime(value);
    }
%>
