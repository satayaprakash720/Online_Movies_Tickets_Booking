<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="model.Booking, model.Movie, java.util.List, java.util.ArrayList, util.Csrf, util.Validation" %>
<%
    // Only the server-side "pendingBooking" (created by BookingController after
    // validating the showtime and seats) is used. Client-supplied price/userId
    // values are never trusted.
    Booking pending = (Booking) request.getAttribute("pendingBooking");
    Movie movie = (Movie) request.getAttribute("movie");
    if (pending == null || movie == null) {
        response.sendRedirect("Movies.jsp?error=Please+select+a+movie+and+seats+first");
        return;
    }

    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Generate user avatar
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

    String errorMessage = (String) request.getAttribute("errorMessage");
    String csrfToken = Csrf.token(request.getSession());
    String ctx = request.getContextPath();
    request.setAttribute("activeNav", "movies");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Payment — Cinema</title>
    <%@ include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<%@ include file="/WEB-INF/jspf/site-header.jspf" %>

<main id="main" class="container page-pad">
    <div class="pay-wrap">
        <div class="pay-head">
            <span class="eyebrow">Secure checkout</span>
            <h1>Complete your <span class="gradient-text">payment</span></h1>
            <p class="muted">Scan the QR code with your preferred wallet, then enter the transaction ID to confirm your seats.</p>
        </div>

        <% if (errorMessage != null && !errorMessage.trim().isEmpty()) { %>
            <div class="alert alert-error" role="alert"><%= Validation.escapeHtml(errorMessage) %></div>
        <% } %>

        <div class="pay-grid">
            <section class="card pay-summary" aria-label="Booking summary">
                <div class="profile-pill">
                    <span class="avatar" aria-hidden="true"><%= util.Validation.escapeHtml(userAvatar) %></span>
                    <div>
                        <strong><%= Validation.escapeHtml(userName != null ? userName : "User") %></strong>
                        <span class="muted">Booking for <%= Validation.escapeHtml(movie.getTitle()) %></span>
                    </div>
                </div>

                <div class="summary-list">
                    <div class="summary-row">
                        <span class="label">Movie</span>
                        <span class="value"><%= Validation.escapeHtml(movie.getTitle()) %></span>
                    </div>
                    <div class="summary-row">
                        <span class="label">Show date</span>
                        <span class="value"><%= Validation.escapeHtml(pending.getShowDate()) %></span>
                    </div>
                    <div class="summary-row">
                        <span class="label">Show time</span>
                        <span class="value"><%= Validation.escapeHtml(Validation.toDisplayTime(pending.getShowTime())) %></span>
                    </div>
                    <div class="summary-row">
                        <span class="label">Theater</span>
                        <span class="value"><%= Validation.escapeHtml(pending.getTheater()) %></span>
                    </div>
                    <div class="summary-row">
                        <span class="label">Selected seats</span>
                        <span class="value"><%= Validation.escapeHtml(pending.getSeats()) %></span>
                    </div>
                    <div class="summary-row total-row">
                        <span class="label">Total amount</span>
                        <span class="value"><%= String.format("%,.0f", pending.getTotalPrice()) %> MMK</span>
                    </div>
                </div>
                <p class="hint">Seat prices are verified on the server. Your seats are reserved only after payment is confirmed.</p>
            </section>

            <section class="card pay-card" aria-label="Payment method">
                <div class="pay-tabs" role="tablist" aria-label="Payment methods">
                    <button type="button" class="pay-tab active" data-method="kpay" role="tab" aria-selected="true">KPay</button>
                    <button type="button" class="pay-tab" data-method="wave" role="tab" aria-selected="false">Wave Pay</button>
                    <button type="button" class="pay-tab" data-method="cb" role="tab" aria-selected="false">CB Pay</button>
                </div>

                <form id="paymentForm" action="<%= ctx %>/BookingController" method="post">
                    <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
                    <input type="hidden" name="action" value="processPayment">
                    <input type="hidden" name="paymentMethod" id="paymentMethod" value="kpay">
                    <input type="hidden" name="transactionId" id="transactionIdInput">

                    <!-- KPay Method -->
                    <div class="payment-method active" id="kpay-method" role="tabpanel">
                        <div class="qr-box">
                            <img src="<%= ctx %>/poster/kpay.png" alt="KPay QR code">
                        </div>
                        <div class="form-group">
                            <label for="kpay-transaction">KPay transaction ID <span aria-hidden="true">*</span></label>
                            <input type="text" id="kpay-transaction" placeholder="Enter KPay transaction ID" maxlength="40" autocomplete="off">
                            <span class="form-hint">Enter your KPay transaction ID (6–40 characters).</span>
                        </div>
                        <div class="error" id="kpay-error" role="alert"></div>
                    </div>

                    <!-- Wave Pay Method -->
                    <div class="payment-method" id="wave-method" role="tabpanel">
                        <div class="qr-box">
                            <img src="<%= ctx %>/poster/wave.png" alt="Wave Pay QR code">
                        </div>
                        <div class="form-group">
                            <label for="wave-transaction">Wave Pay transaction ID <span aria-hidden="true">*</span></label>
                            <input type="text" id="wave-transaction" placeholder="Enter Wave Pay transaction ID" maxlength="40" autocomplete="off">
                            <span class="form-hint">Enter your Wave Pay transaction ID (6–40 characters).</span>
                        </div>
                        <div class="error" id="wave-error" role="alert"></div>
                    </div>

                    <!-- CB Pay Method -->
                    <div class="payment-method" id="cb-method" role="tabpanel">
                        <div class="qr-box">
                            <img src="<%= ctx %>/poster/cb.png" alt="CB Pay QR code">
                        </div>
                        <div class="form-group">
                            <label for="cb-transaction">CB Pay transaction ID <span aria-hidden="true">*</span></label>
                            <input type="text" id="cb-transaction" placeholder="Enter CB Pay transaction ID" maxlength="40" autocomplete="off">
                            <span class="form-hint">Enter your CB Pay transaction ID (6–40 characters).</span>
                        </div>
                        <div class="error" id="cb-error" role="alert"></div>
                    </div>

                    <div class="pay-actions">
                        <button type="submit" class="pay-btn" id="submitBtn">Confirm payment</button>
                        <button type="button" class="cancel-btn" id="cancelBtn">Cancel booking</button>
                    </div>
                </form>
            </section>
        </div>
    </div>
</main>

<%@ include file="/WEB-INF/jspf/site-footer.jspf" %>
<script>
    // Tab functionality
    const tabs = document.querySelectorAll('.pay-tab');
    const methods = document.querySelectorAll('.payment-method');
    const paymentMethodInput = document.getElementById('paymentMethod');
    const transactionIdInput = document.getElementById('transactionIdInput');

    tabs.forEach(tab => {
        tab.addEventListener('click', function () {
            const method = this.getAttribute('data-method');

            // Update tabs
            tabs.forEach(t => {
                t.classList.remove('active');
                t.setAttribute('aria-selected', 'false');
            });
            this.classList.add('active');
            this.setAttribute('aria-selected', 'true');

            // Update payment methods
            methods.forEach(m => m.classList.remove('active'));
            document.getElementById(method + '-method').classList.add('active');

            // Update hidden input
            paymentMethodInput.value = method;

            // Clear errors
            document.querySelectorAll('.error').forEach(error => error.textContent = '');
        });
    });

    // Form validation and submission
    document.getElementById('paymentForm').addEventListener('submit', function (e) {
        e.preventDefault();

        const activeMethod = paymentMethodInput.value;
        const transactionInput = document.getElementById(activeMethod + '-transaction');
        const errorElement = document.getElementById(activeMethod + '-error');

        errorElement.textContent = '';

        // Validate transaction ID (same rule as the server: 6-40 chars)
        const value = transactionInput.value.trim();
        if (!value) {
            errorElement.textContent = 'Please enter transaction ID';
            transactionInput.focus();
            return;
        }
        if (!/^[A-Za-z0-9._-]{6,40}$/.test(value)) {
            errorElement.textContent = 'Transaction ID must be 6-40 letters, digits, dot, dash or underscore';
            transactionInput.focus();
            return;
        }

        transactionIdInput.value = value;

        if (confirm('Are you sure you want to confirm this payment?\n\nThis will reserve your seats.')) {
            this.submit();
        }
    });

    // Cancel button
    document.getElementById('cancelBtn').addEventListener('click', function () {
        if (confirm('Are you sure you want to cancel this booking?\n\nYour selected seats will be released.')) {
            window.location.href = '<%= ctx %>/Movies.jsp';
        }
    });
</script>
</body>
</html>
