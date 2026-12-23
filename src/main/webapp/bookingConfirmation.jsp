<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.Booking, model.Movie, util.Validation" %>
<%
    Booking booking = (Booking) request.getAttribute("booking");
    Movie movie = (Movie) request.getAttribute("movie");

    if (booking == null || movie == null) {
        response.sendRedirect("Movies.jsp");
        return;
    }

    // Generate user avatar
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
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Booking Confirmed - Cinema Myanmar</title>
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
        
        .confirmation-container {
            max-width: 800px;
            margin: 2rem auto;
            padding: 0 1rem;
        }
        
        .success-card {
            background: #112233;
            border-radius: 16px;
            padding: 2rem;
            box-shadow: 0 0 30px #02e296aa;
            border: 2px solid #02e296;
            text-align: center;
        }
        
        .success-icon {
            font-size: 4rem;
            color: #02e296;
            margin-bottom: 1rem;
        }
        
        h1 {
            color: #02e296;
            margin-bottom: 1.5rem;
            font-size: 2.5rem;
        }
        
        .confirmation-details {
            background: #0d1a2a;
            border-radius: 12px;
            padding: 2rem;
            margin: 2rem 0;
            text-align: left;
        }
        
        .detail-item {
            display: flex;
            justify-content: space-between;
            margin: 1rem 0;
            padding: 0.75rem 0;
            border-bottom: 1px solid #1e2739;
        }
        
        .detail-item:last-child {
            border-bottom: none;
            font-weight: bold;
            font-size: 1.2rem;
            color: #ffda00;
        }
        
        .detail-label {
            color: #02e296;
            font-weight: 600;
        }
        
        .detail-value {
            font-weight: 700;
            color: #ffda00;
        }
        
        .action-buttons {
            display: flex;
            gap: 1rem;
            justify-content: center;
            margin-top: 2rem;
        }
        
        .btn {
            padding: 1rem 2rem;
            border: none;
            border-radius: 8px;
            font-weight: bold;
            cursor: pointer;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.3s ease;
            font-family: inherit;
            font-size: 1rem;
        }
        
        .btn-primary {
            background: linear-gradient(90deg, #02e296, #00f0c0);
            color: #0d111e;
        }
        
        .btn-secondary {
            background: #ffda00;
            color: #0d111e;
        }
        
        .btn:hover {
            transform: scale(1.05);
        }
        
        .ticket-note {
            background: #0d1a2a;
            padding: 1rem;
            border-radius: 8px;
            margin-top: 1rem;
            border-left: 4px solid #ffda00;
        }
        
        .ticket-note h3 {
            color: #ffda00;
            margin-bottom: 0.5rem;
        }
        
        @media (max-width: 768px) {
            .confirmation-container {
                margin: 1rem auto;
            }
            
            .success-card {
                padding: 1.5rem;
            }
            
            h1 {
                font-size: 2rem;
            }
            
            .action-buttons {
                flex-direction: column;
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
                <% if (session.getAttribute("userId") != null) { %>
                    <li>
                        <div class="user-avatar"><%= Validation.escapeHtml(userAvatar) %></div>
                    </li>
                <% } else { %>
                    <li><a href="login.jsp">Login</a></li>
                <% } %>
            </ul>
        </nav>
    </header>

    <div class="confirmation-container">
        <div class="success-card">
            
            <h1>Booking Confirmed!</h1>
            <p style="color: #dde4ee; font-size: 1.2rem; margin-bottom: 2rem;">
                Thank you for your booking. Your tickets have been reserved successfully.
            </p>
            
            <div class="confirmation-details">
                <div class="detail-item">
                    <span class="detail-label">Booking ID:</span>
                    <span class="detail-value">#<%= booking.getId() %></span>
                </div>
                <div class="detail-item">
                    <span class="detail-label">Movie:</span>
                    <span class="detail-value"><%= Validation.escapeHtml(movie.getTitle()) %></span>
                </div>
                <div class="detail-item">
                    <span class="detail-label">Show Date &amp; Time:</span>
                    <span class="detail-value"><%= Validation.escapeHtml(booking.getShowDate()) %> at <%= Validation.escapeHtml(booking.getShowTime()) %></span>
                </div>
                <div class="detail-item">
                    <span class="detail-label">Theater:</span>
                    <span class="detail-value"><%= Validation.escapeHtml(booking.getTheater()) %></span>
                </div>
                <div class="detail-item">
                    <span class="detail-label">Seats:</span>
                    <span class="detail-value"><%= Validation.escapeHtml(booking.getSeats()) %></span>
                </div>
                <div class="detail-item">
                    <span class="detail-label">Payment Method:</span>
                    <span class="detail-value"><%= Validation.escapeHtml(booking.getPaymentMethod()) %></span>
                </div>
                <div class="detail-item">
                    <span class="detail-label">Transaction ID:</span>
                    <span class="detail-value"><%= Validation.escapeHtml(booking.getTransactionId()) %></span>
                </div>
                <div class="detail-item">
                    <span class="detail-label">Total Amount:</span>
                    <span class="detail-value"><%= String.format("%,.0f", booking.getTotalPrice()) %> MMK</span>
                </div>
            </div>
            
            <div class="ticket-note">
                <h3>📝 Important Information</h3>
                <p>Please arrive at least 30 minutes before the showtime. Bring this confirmation and your ID.</p>
            </div>
            
            <div class="action-buttons">
                <a href="Movies.jsp" class="btn btn-primary">🎬 Book Another Movie</a>
                <a href="BookingController?action=viewBookings" class="btn btn-secondary">🎫 My Bookings</a>
            </div>
        </div>
    </div>
</body>
</html>