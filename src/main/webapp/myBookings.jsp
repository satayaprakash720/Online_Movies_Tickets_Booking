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

    String successMessage = Validation.trim((String) request.getAttribute("successMessage"));
    String errorMessage = Validation.trim((String) request.getAttribute("errorMessage"));
    String csrfToken = Csrf.token(request.getSession());
    String ctx = request.getContextPath();
    SimpleDateFormat fmt = new SimpleDateFormat("MMM dd, yyyy HH:mm");
    request.setAttribute("activeNav", "bookings");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>My bookings — Cinema</title>
    <%@ include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<%@ include file="/WEB-INF/jspf/site-header.jspf" %>

<main id="main" class="container page-pad">
    <div class="page-hero-row" style="margin-bottom:24px;">
        <div>
            <span class="eyebrow">Your tickets</span>
            <h1 style="font-size:clamp(2rem,4.2vw,2.8rem);margin-bottom:8px;">My <span class="gradient-text">bookings</span></h1>
            <p class="muted" style="margin:0;">Manage upcoming movie nights and review your past reservations.</p>
        </div>
        <a href="<%= ctx %>/Movies.jsp" class="btn btn-primary">Book a movie</a>
    </div>

    <% if (successMessage != null && !successMessage.isEmpty()) { %>
        <div class="alert alert-success" role="status"><%= Validation.escapeHtml(successMessage) %></div>
    <% } %>
    <% if (errorMessage != null && !errorMessage.isEmpty()) { %>
        <div class="alert alert-error" role="alert"><%= Validation.escapeHtml(errorMessage) %></div>
    <% } %>

    <% if (bookings.isEmpty()) { %>
        <section class="card empty-state">
            <div class="empty-icon" aria-hidden="true">🎫</div>
            <h2>No bookings yet</h2>
            <p>You haven't booked any movie tickets. Browse the latest movies and reserve your seats!</p>
            <a class="btn btn-primary" href="<%= ctx %>/Movies.jsp">Browse movies</a>
        </section>
    <% } else { %>
        <div class="bookings-list">
        <%
            for (Booking booking : bookings) {
                String status = booking.getStatus() != null ? booking.getStatus().toLowerCase() : "pending";
                String statusClass = "cancelled".equals(status) ? "status-cancelled"
                        : ("confirmed".equals(status) ? "status-confirmed" : "status-pending");
                boolean canCancel = !"cancelled".equals(status);
        %>
            <article class="card booking-card">
                <div class="booking-top">
                    <div>
                        <span class="booking-title"><%= Validation.escapeHtml(booking.getMovieTitle() != null ? booking.getMovieTitle() : "Movie") %></span>
                        <span class="booking-id">Booking #<%= booking.getId() %></span>
                    </div>
                    <span class="status <%= statusClass %>"><%= Validation.escapeHtml(status.toUpperCase()) %></span>
                </div>

                <div class="booking-grid">
                    <div class="field">
                        <small>Show date</small>
                        <span><%= Validation.escapeHtml(booking.getShowDate() != null ? booking.getShowDate() : "-") %></span>
                    </div>
                    <div class="field">
                        <small>Show time</small>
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
                        <small>Booked on</small>
                        <span><%= booking.getBookingDate() != null ? fmt.format(booking.getBookingDate()) : "-" %></span>
                    </div>
                    <div class="field">
                        <small>Total amount</small>
                        <span class="price"><%= String.format("%,.0f", booking.getTotalPrice()) %> MMK</span>
                    </div>
                </div>

                <% if (canCancel) { %>
                <div class="booking-actions">
                    <form action="<%= ctx %>/BookingController" method="post" onsubmit="return confirm('Cancel this booking? Your seats will be released.');">
                        <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
                        <input type="hidden" name="action" value="cancelBooking">
                        <input type="hidden" name="bookingId" value="<%= booking.getId() %>">
                        <button type="submit" class="btn btn-danger-soft btn-sm">Cancel booking</button>
                    </form>
                </div>
                <% } %>
            </article>
        <%
            }
        %>
        </div>
    <% } %>
</main>

<%@ include file="/WEB-INF/jspf/site-footer.jspf" %>
</body>
</html>
<%!
    private static String validationTime(String value) {
        return util.Validation.toDisplayTime(value);
    }
%>
