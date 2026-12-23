<%@ page contentType="text/html;charset=UTF-8" language="java" %>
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

    String errorMessage = (String) request.getAttribute("errorMessage");
    String csrfToken = Csrf.token(request.getSession());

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
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Payment - Cinema Myanmar</title>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;700&display=swap" rel="stylesheet" />
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { 
            font-family: Arial, sans-serif; 
            background-color: rgb(104, 119, 97);
            color: #dde4ee;
            font-family: "Arial Black", Arial, sans-serif;
            min-height: 100vh;
        }
        header {
            background-color: #0f1624;
            padding: 1rem 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            position: sticky;
            top: 0;
            z-index: 1000;
            border-bottom: 1px solid #1e2739;
        }
        
        .logo {
            color: #ffda00;
            font-size: 1.5rem;
            font-weight: bold;
            font-family: "Arial Black", Arial, sans-serif;
        }
        
        nav ul {
            list-style: none;
            display: flex;
            gap: 2rem;
            align-items: center;
        }
        
        nav a {
            color: #dde4ee;
            text-decoration: none;
            transition: color 0.3s ease;
        }
        
        nav a:hover {
            color: #ffda00;
        }
        
        .user-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: linear-gradient(135deg, #ffda00, #16c79c);
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            color: #0f1624;
            font-size: 14px;
        }
        
        .payment-container {
            max-width: 600px;
            margin: 2rem auto;
            padding: 0 1rem;
        }
        
        .payment-card {
            background: #112233;
            border-radius: 16px;
            padding: 2rem;
            box-shadow: 0 0 30px #02e296aa;
            border: 1px solid #1e2739;
        }
        
        h1 {
            color: #02e296;
            text-align: center;
            margin-bottom: 1.5rem;
            text-shadow: 0 0 8px #02e296aa;
            font-size: 2rem;
        }
        
        .user-profile {
            display: flex;
            align-items: center;
            gap: 1rem;
            background: #0d1a2a;
            padding: 1rem;
            border-radius: 10px;
            margin-bottom: 1.5rem;
            border-left: 4px solid #02e296;
        }
        
        .user-info h3 {
            color: #ffda00;
            margin-bottom: 0.25rem;
        }
        
        .user-info p {
            color: #dde4ee;
            font-size: 0.9rem;
        }
        
        .summary {
            background: #0d1a2a;
            border-radius: 12px;
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            box-shadow: inset 0 0 15px #02e296bb;
        }
        
        .summary-item {
            display: flex;
            justify-content: space-between;
            margin: 0.5rem 0;
            padding: 0.5rem 0;
            border-bottom: 1px solid #1e2739;
        }
        
        .summary-item:last-child {
            border-bottom: none;
            font-weight: bold;
            font-size: 1.1rem;
        }
        
        .summary-item .label {
            color: #02e296;
            font-weight: 600;
        }
        
        .summary-item .value {
            font-weight: 700;
            color: #ffda00;
        }
        
        .transaction-id {
            background: #0d1a2a;
            padding: 1rem;
            border-radius: 8px;
            text-align: center;
            margin: 1rem 0;
            border: 1px dashed #02e296;
        }
        
        .transaction-id span {
            color: #ffda00;
            font-weight: bold;
            font-size: 1.1rem;
        }
        
        .tabs {
            display: flex;
            margin-bottom: 1.5rem;
            border-radius: 8px;
            overflow: hidden;
            background: #06201a;
        }
        
        .tab {
            flex: 1;
            padding: 1rem;
            text-align: center;
            background: #06201a;
            color: #f8faf9;
            border: none;
            cursor: pointer;
            transition: all 0.3s ease;
            font-family: inherit;
            font-size: 1rem;
        }
        
        .tab.active {
            background: #02e296;
            color: #0d111e;
            font-weight: bold;
        }
        
        .payment-method {
            display: none;
        }
        
        .payment-method.active {
            display: block;
        }
        
        .qr-code {
            width: 200px;
            height: 200px;
            background: #fff;
            margin: 1rem auto;
            padding: 10px;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .qr-code img {
            max-width: 100%;
            max-height: 100%;
            object-fit: contain;
        }
        
        .form-group {
            margin-bottom: 1rem;
        }
        
        label {
            display: block;
            margin-bottom: 0.5rem;
            color: #02e296;
            font-weight: 600;
        }
        
        input[type="text"] {
            width: 100%;
            padding: 0.75rem;
            border: 2px solid #02e296;
            border-radius: 8px;
            background: #0d1a2a;
            color: #e0e6f0;
            font-size: 1rem;
            font-family: inherit;
        }
        
        input[type="text"]:focus {
            outline: none;
            border-color: #00f0c0;
            box-shadow: 0 0 10px #00f0c0;
        }
        
        .pay-btn {
            width: 100%;
            padding: 1rem;
            background: linear-gradient(90deg, #02e296, #00f0c0);
            border: none;
            border-radius: 8px;
            color: #0d111e;
            font-size: 1.2rem;
            font-weight: bold;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-top: 1rem;
            font-family: inherit;
        }
        
        .pay-btn:hover {
            background: linear-gradient(90deg, #00f0c0, #02e296);
            transform: scale(1.02);
        }
        
        .cancel-btn {
            width: 100%;
            padding: 1rem;
            background: #ff4c4c;
            border: none;
            border-radius: 8px;
            color: white;
            font-size: 1.2rem;
            font-weight: bold;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-top: 0.5rem;
            font-family: inherit;
        }
        
        .cancel-btn:hover {
            background: #ff3333;
            transform: scale(1.02);
        }
        
        .error {
            color: #ff4c4c;
            text-align: center;
            margin: 0.5rem 0;
            font-weight: bold;
        }
        
        small {
            color: #02e296;
            font-size: 0.9rem;
            display: block;
            margin-top: 0.25rem;
        }
        
        .success-message {
            background: #0d1a2a;
            padding: 1.5rem;
            border-radius: 10px;
            text-align: center;
            margin-top: 1rem;
            border: 2px solid #02e296;
            display: none;
        }
        
        .success-message h3 {
            color: #02e296;
            margin-bottom: 1rem;
        }
        
        @media (max-width: 768px) {
            .payment-container {
                margin: 1rem auto;
            }
            
            .payment-card {
                padding: 1.5rem;
            }
            
            h1 {
                font-size: 1.5rem;
            }
        }
    </style>
</head>
<body>
    <header>
        <div class="logo">Cinema Myanmar</div>
        <nav>
            <ul>
                <li><a href="index.jsp">Home</a></li>
                <li><a href="Movies.jsp">Movies</a></li>
                <li><a href="About.jsp">About Us</a></li>
                <li><a href="Contact.jsp">Contact</a></li>
                <% if(userId != null) { %>
                    <li>
                        <div class="user-avatar"><%= Validation.escapeHtml(userAvatar) %></div>
                    </li>
                <% } else { %>
                    <li><a href="login.jsp">Login</a></li>
                <% } %>
            </ul>
        </nav>
    </header>

    <div class="payment-container">
        <div class="payment-card">
            <h1>Complete Your Payment</h1>

            <% if (errorMessage != null && !errorMessage.trim().isEmpty()) { %>
                <div class="error" style="color: #ff6b6b; text-align: center; margin-bottom: 1rem; font-weight: bold;">
                    <%= Validation.escapeHtml(errorMessage) %>
                </div>
            <% } %>

            <!-- User Profile Section -->
            <div class="user-profile">
                <div class="user-avatar"><%= Validation.escapeHtml(userAvatar) %></div>
                <div class="user-info">
                    <h3><%= Validation.escapeHtml(userName != null ? userName : "User") %></h3>
                </div>
            </div>

            <!-- Booking Summary (all values come from the server-side pending booking) -->
            <div class="summary">
                <div class="summary-item">
                    <span class="label">Movie:</span>
                    <span class="value"><%= Validation.escapeHtml(movie.getTitle()) %></span>
                </div>
                <div class="summary-item">
                    <span class="label">Show Date:</span>
                    <span class="value"><%= Validation.escapeHtml(pending.getShowDate()) %></span>
                </div>
                <div class="summary-item">
                    <span class="label">Show Time:</span>
                    <span class="value"><%= Validation.escapeHtml(Validation.toDisplayTime(pending.getShowTime())) %></span>
                </div>
                <div class="summary-item">
                    <span class="label">Theater:</span>
                    <span class="value"><%= Validation.escapeHtml(pending.getTheater()) %></span>
                </div>
                <div class="summary-item">
                    <span class="label">Selected Seats:</span>
                    <span class="value"><%= Validation.escapeHtml(pending.getSeats()) %></span>
                </div>
                <div class="summary-item">
                    <span class="label">Total Amount:</span>
                    <span class="value"><%= String.format("%,.0f", pending.getTotalPrice()) %> MMK</span>
                </div>
            </div>

            <!-- Payment Methods -->
            <div class="tabs">
                <button type="button" class="tab active" data-method="kpay">KPay</button>
                <button type="button" class="tab" data-method="wave">Wave Pay</button>
                <button type="button" class="tab" data-method="cb">CB Pay</button>
            </div>

           <form id="paymentForm" action="BookingController" method="post">
                <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
                <input type="hidden" name="action" value="processPayment">
                <input type="hidden" name="paymentMethod" id="paymentMethod" value="kpay">
                <input type="hidden" name="transactionId" id="transactionIdInput">

                <!-- KPay Method -->
                <div class="payment-method active" id="kpay-method">
                    <div class="qr-code">
                        <img src="poster/kpay.png" alt="KPay QR Code">
                    </div>
                    <div class="form-group">
                        <label for="kpay-transaction">KPay Transaction ID *</label>
                        <input type="text" id="kpay-transaction" 
                               placeholder="Enter KPay transaction ID" maxlength="40" autocomplete="off">
                        <small>Enter your KPay transaction ID (6-40 characters)</small>
                    </div>
                    <div class="error" id="kpay-error"></div>
                </div>

                <!-- Wave Pay Method -->
                <div class="payment-method" id="wave-method">
                    <div class="qr-code">
                        <img src="poster/wave.png" alt="Wave Pay QR Code">
                    </div>
                    <div class="form-group">
                        <label for="wave-transaction">Wave Pay Transaction ID *</label>
                        <input type="text" id="wave-transaction" 
                               placeholder="Enter Wave Pay transaction ID" maxlength="40" autocomplete="off">
                        <small>Enter your Wave Pay transaction ID (6-40 characters)</small>
                    </div>
                    <div class="error" id="wave-error"></div>
                </div>

                <!-- CB Pay Method -->
                <div class="payment-method" id="cb-method">
                    <div class="qr-code">
                        <img src="poster/cb.png" alt="CB Pay QR Code">
                    </div>
                    <div class="form-group">
                        <label for="cb-transaction">CB Pay Transaction ID *</label>
                        <input type="text" id="cb-transaction" 
                               placeholder="Enter CB Pay transaction ID" maxlength="40" autocomplete="off">
                        <small>Enter your CB Pay transaction ID (6-40 characters)</small>
                    </div>
                    <div class="error" id="cb-error"></div>
                </div>

                <button type="submit" class="pay-btn" id="submitBtn">Confirm Payment</button>
                <button type="button" class="cancel-btn" id="cancelBtn">Cancel Booking</button>
            </form>
        </div>
    </div>

    <script>
        // Tab functionality
        const tabs = document.querySelectorAll('.tab');
        const methods = document.querySelectorAll('.payment-method');
        const paymentMethodInput = document.getElementById('paymentMethod');
        const transactionIdInput = document.getElementById('transactionIdInput');

        tabs.forEach(tab => {
            tab.addEventListener('click', function() {
                const method = this.getAttribute('data-method');
                
                // Update tabs
                tabs.forEach(t => t.classList.remove('active'));
                this.classList.add('active');
                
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
        document.getElementById('paymentForm').addEventListener('submit', function(e) {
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
        document.getElementById('cancelBtn').addEventListener('click', function() {
            if (confirm('Are you sure you want to cancel this booking?\n\nYour selected seats will be released.')) {
                window.location.href = 'Movies.jsp';
            }
        });
    </script>
</body>
</html>