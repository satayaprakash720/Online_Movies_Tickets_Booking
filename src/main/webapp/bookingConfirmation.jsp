<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="model.Booking, model.Movie, util.Validation" %>
<%
    Booking booking = (Booking) request.getAttribute("booking");
    Movie movie = (Movie) request.getAttribute("movie");

    if (booking == null || movie == null) {
        response.sendRedirect("Movies.jsp");
        return;
    }

    String ctx = request.getContextPath();
    request.setAttribute("activeNav", "bookings");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Booking confirmed — Cinema</title>
    <%@ include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<%@ include file="/WEB-INF/jspf/site-header.jspf" %>

<main id="main" class="container page-pad">
    <div class="confirm-wrap">
        <section class="card ticket-card">
            <div class="ticket-top">
                <div class="ticket-check" aria-hidden="true">✓</div>
                <span class="eyebrow" style="margin-bottom:8px;">Payment successful</span>
                <h1>Booking confirmed!</h1>
                <p>Thank you for your booking. Your tickets have been reserved successfully — enjoy the show.</p>
            </div>

            <div class="ticket-divider" aria-hidden="true"></div>

            <div class="ticket-details">
                <div class="detail-row">
                    <span class="detail-label">Booking ID</span>
                    <span class="detail-value">#<%= booking.getId() %></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Movie</span>
                    <span class="detail-value"><%= Validation.escapeHtml(movie.getTitle()) %></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Show date &amp; time</span>
                    <span class="detail-value"><%= Validation.escapeHtml(booking.getShowDate()) %> at <%= Validation.escapeHtml(Validation.toDisplayTime(booking.getShowTime())) %></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Theater</span>
                    <span class="detail-value"><%= Validation.escapeHtml(booking.getTheater()) %></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Seats</span>
                    <span class="detail-value"><%= Validation.escapeHtml(booking.getSeats()) %></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Payment method</span>
                    <span class="detail-value"><%= Validation.escapeHtml(booking.getPaymentMethod()) %></span>
                </div>
                <div class="detail-row">
                    <span class="detail-label">Transaction ID</span>
                    <span class="detail-value"><%= Validation.escapeHtml(booking.getTransactionId()) %></span>
                </div>
                <div class="detail-row highlight">
                    <span class="detail-label">Total paid</span>
                    <span class="detail-value"><%= String.format("%,.0f", booking.getTotalPrice()) %> MMK</span>
                </div>
            </div>

            <div class="ticket-note">
                <div>
                    <strong>Important information</strong>
                    <p>Please arrive at least 30 minutes before the showtime. Bring this confirmation and your ID.</p>
                </div>
            </div>

            <div class="action-buttons">
                <a href="<%= ctx %>/Movies.jsp" class="btn btn-primary">Book another movie</a>
                <a href="<%= ctx %>/BookingController?action=viewBookings" class="btn btn-secondary">View my bookings</a>
            </div>
        </section>
    </div>
</main>

<%@ include file="/WEB-INF/jspf/site-footer.jspf" %>
</body>
</html>
