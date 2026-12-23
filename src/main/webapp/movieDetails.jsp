<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="dao.cinemaDAO, model.Movie, model.UserRating, java.util.List, java.util.Collections, util.Csrf, util.Validation" %>

<%
    Integer userId = (Integer) session.getAttribute("userId");
    int id = Validation.parseInt(request.getParameter("id"), -1);
    cinemaDAO dao = new cinemaDAO();
    Movie movie = id > 0 ? dao.getMovieById(id) : null;

    List<UserRating> ratings = movie != null ? dao.getMovieRatings(movie.getId()) : Collections.emptyList();
    UserRating myRating = (userId != null && movie != null)
            ? dao.getUserRatingForMovie(userId, movie.getId()) : null;
    String csrfToken = Csrf.token(request.getSession());
    String ratingMessage = Validation.trim(request.getParameter("ratingMessage"));
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><%= movie != null ? Validation.escapeHtml(movie.getTitle()) : "Movie Details" %> - Cinema</title>
    <style>
        /* Reset & base */
        *, *::before, *::after {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: "Arial Black", Arial, sans-serif;
            background-color:rgb(104, 119, 97);
            color: #dde4ee;
            line-height: 1.4;
            -webkit-font-smoothing: antialiased;
            -moz-osx-font-smoothing: grayscale;
            min-height: 100vh;
            overflow-x: hidden;
        }

        a {
            text-decoration: none;
            color: inherit;
        }

        a:hover, button:hover {
            cursor: pointer;
        }

        /* Top Navigation Bar */
        header {
            background-color: #0f1624;
            border-bottom: 1px solid #1e2739;
            position: sticky;
            top: 0;
            z-index: 999;
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 0 2rem;
            height: 60px;
        }

        .logo {
            display: flex;
            align-items: center;
            font-weight: 700;
            font-size: 1.5rem;
            letter-spacing: 1.1px;
            color: #ffda00;
            font-family: "Arial Black", Arial, sans-serif;
        }

        nav ul {
            list-style: none;
            display: flex;
            gap: 2rem;
            align-items: center;
            margin: 0;
            padding: 0;
        }

        nav ul li {
            font-weight: 600;
            font-size: 1rem;
            color: #dde4ee;
            transition: color 0.25s ease;
        }

        nav ul li a {
            color: inherit;
            display: inline-block;
            padding: 0.3rem 0.1rem;
        }

        nav ul li a.active, nav ul li a:hover {
            color: #ffda00;
        }

        /* Hamburger menu */
        .hamburger {
            display: none;
            flex-direction: column;
            gap: 4px;
            cursor: pointer;
        }

        .hamburger div {
            width: 22px;
            height: 3px;
            background-color: #dde4ee;
            border-radius: 2px;
            transition: all 0.3s ease;
        }

        .hamburger.active div:nth-child(1) {
            transform: translateY(6px) rotate(45deg);
        }

        .hamburger.active div:nth-child(2) {
            opacity: 0;
        }

        .hamburger.active div:nth-child(3) {
            transform: translateY(-6px) rotate(-45deg);
        }

        @media (max-width: 768px) {
            nav ul {
                display: none;
                position: fixed;
                background-color: #0f1624;
                top: 60px;
                right: 0;
                width: 200px;
                height: calc(100vh - 60px);
                flex-direction: column;
                padding-top: 1rem;
                box-shadow: -4px 0 10px rgb(0 0 0 / 0.8);
                border-left: 1px solid #1e2739;
                z-index: 998;
            }

            nav ul.show {
                display: flex;
            }

            nav ul li {
                padding: 0.75rem 1.5rem;
            }

            .hamburger {
                display: flex;
            }
        }

        /* Movie Details Container */
        .movie-details-container {
            max-width: 1200px;
            margin: 2rem auto;
            padding: 0 1.4rem;
        }

        /* Back Button */
        .back-button {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            color: #ffda00;
            font-weight: 600;
            margin-bottom: 2rem;
            padding: 8px 16px;
            border: 1px solid #2a3a4d;
            border-radius: 6px;
            background-color: #1a2739;
            transition: all 0.3s ease;
        }

        .back-button:hover {
            background-color: #2a3a4d;
            transform: translateX(-5px);
        }

        /* Movie Details Layout */
        .movie-details {
            display: grid;
            grid-template-columns: 300px 1fr;
            gap: 2rem;
            background-color: #1a2739;
            border-radius: 12px;
            padding: 2rem;
            box-shadow: 0 0 20px rgba(0, 0, 0, 0.5);
        }

        @media (max-width: 768px) {
            .movie-details {
                grid-template-columns: 1fr;
                text-align: center;
            }
        }

        /* Poster Section */
        .poster-section {
            display: flex;
            flex-direction: column;
            gap: 1rem;
        }

        .movie-poster {
            width: 100%;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 0 20px rgba(22, 199, 156, 0.2);
        }

        .movie-poster img {
            width: 100%;
            height: auto;
            display: block;
        }

        .action-buttons {
            display: flex;
            flex-direction: column;
            gap: 1rem;
        }

        .btn-book {
            background-color: #ffda00;
            color: #0f1624;
            border: none;
            border-radius: 8px;
            padding: 12px 24px;
            font-weight: 700;
            font-size: 1rem;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 12px rgba(255, 218, 0, 0.3);
        }

        .btn-book:hover {
            background-color: #e6c200;
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(255, 218, 0, 0.4);
        }

        .btn-trailer {
            background-color: #16c79c;
            color: #0f1624;
            border: none;
            border-radius: 8px;
            padding: 12px 24px;
            font-weight: 700;
            font-size: 1rem;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 12px rgba(22, 199, 156, 0.3);
        }

        .btn-trailer:hover {
            background-color: #14b38a;
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(22, 199, 156, 0.4);
        }

        /* Info Section */
        .info-section {
            display: flex;
            flex-direction: column;
            gap: 1.5rem;
        }

        .movie-header {
            border-bottom: 2px solid #16c79c;
            padding-bottom: 1rem;
        }

        .movie-title {
            font-size: 2.5rem;
            color: #ffda00;
            margin: 0 0 0.5rem 0;
            text-shadow: 2px 2px 0 #b28500;
        }

        .movie-meta {
            display: flex;
            gap: 2rem;
            flex-wrap: wrap;
            color: #8494b4;
            font-size: 1rem;
        }

        .meta-item {
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .meta-item i {
            color: #16c79c;
        }

        /* Rating */
        .rating-container {
            display: flex;
            align-items: center;
            gap: 1rem;
            background-color: #0f1624;
            padding: 1rem;
            border-radius: 8px;
            border: 1px solid #2a3a4d;
        }

        .single-star {
            font-size: 2rem;
            color: #ffda00;
        }

        .rating-value {
            font-size: 1.5rem;
            font-weight: 700;
            color: #ffda00;
        }

        .rating-text {
            color: #8494b4;
            font-size: 1rem;
        }

        /* Synopsis */
        .synopsis {
            background-color: #0f1624;
            padding: 1.5rem;
            border-radius: 8px;
            border: 1px solid #2a3a4d;
        }

        .synopsis h3 {
            color: #16c79c;
            margin: 0 0 1rem 0;
            font-size: 1.2rem;
        }

        .synopsis p {
            color: #dde4ee;
            line-height: 1.6;
            margin: 0;
        }

        /* Footer */
        footer {
            background-color: #0f1624;
            border-top: 1px solid #1e2739;
            padding: 1rem 2rem;
            color: #8494b4cc;
            font-size: 0.8rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 0.5rem;
            margin-top: 3rem;
        }

        /* No Movie Message */
        .no-movie {
            text-align: center;
            padding: 4rem 2rem;
            color: #8494b4;
            font-size: 1.2rem;
        }

        .no-movie .btn-back {
            background-color: #ffda00;
            color: #0f1624;
            border: none;
            border-radius: 6px;
            padding: 10px 20px;
            font-weight: 700;
            margin-top: 1rem;
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
        }
    </style>
</head>
<body>
    <header>
        <div class="logo">Cinema</div>
        <nav>
            <ul id="nav-list">
                <li><a href="index.jsp">Home</a></li>
                <li><a href="Movies.jsp">Movies</a></li>
                <li><a href="About.jsp">About Us</a></li>
                <li><a href="Contact.jsp">Contact</a></li>
                <% if (userId != null) { %>
                    <li><a href="BookingController?action=viewBookings">My Bookings</a></li>
                    <li><form action="logout" method="post" style="display:inline;margin:0;"><input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(util.Csrf.token(session)) %>"><button type="submit" style="background:none;border:none;color:#dde4ee;font:inherit;font-weight:600;cursor:pointer;padding:0;">Logout</button></form></li>
                <% } else { %>
                    <li><a href="login.jsp">Login</a></li>
                    <li><a href="register.jsp">Sign up</a></li>
                <% } %>
            </ul>
        </nav>
        <div class="hamburger" id="hamburger">
            <div></div>
            <div></div>
            <div></div>
        </div>
    </header>

    <div class="movie-details-container">
        <a href="Movies.jsp" class="back-button">
            ← Back to Movies
        </a>

        <% if(movie == null) { %>
            <div class="no-movie">
                <h2>Movie Not Found</h2>
                <p>The movie you're looking for doesn't exist or has been removed.</p>
                <a href="Movies.jsp" class="btn-back">Browse All Movies</a>
            </div>
        <% } else { %>
            <div class="movie-details">
                <!-- Poster Section -->
                <div class="poster-section">
                    <div class="movie-poster">
                        <img src="<%= Validation.escapeHtml(movie.getPosterUrl() != null && !movie.getPosterUrl().trim().isEmpty()
                                ? movie.getPosterUrl()
                                : "https://via.placeholder.com/300x450/1a273d/ffffff?text=No+Image") %>" 
                             alt="<%= Validation.escapeHtml(movie.getTitle()) %>"
                             onerror="this.onerror=null;this.src='https://via.placeholder.com/300x450/1a273d/ffffff?text=No+Image';" />
                    </div>
                    <div class="action-buttons">
                        <button class="btn-book" onclick="location.href='BookTicketServlet?movieId=<%= movie.getId() %>'">
                            🎟️ Book Ticket Now
                        </button>
                    </div>
                </div>

                <!-- Info Section -->
                <div class="info-section">
                    <div class="movie-header">
                        <h1 class="movie-title"><%= Validation.escapeHtml(movie.getTitle()) %></h1>
                        <div class="movie-meta">
                            <div class="meta-item">
                                <i>🎭</i>
                                <span><%= Validation.escapeHtml(movie.getGenre() != null ? movie.getGenre() : "Not specified") %></span>
                            </div>
                            <% if (movie.getDuration() != null && !movie.getDuration().trim().isEmpty()) { %>
                            <div class="meta-item">
                                <i>⏱️</i>
                                <span><%= Validation.escapeHtml(movie.getDuration()) %></span>
                            </div>
                            <% } %>
                            <% if (movie.getLanguage() != null && !movie.getLanguage().trim().isEmpty()) { %>
                            <div class="meta-item">
                                <i>🌐</i>
                                <span><%= Validation.escapeHtml(movie.getLanguage()) %></span>
                            </div>
                            <% } %>
                        </div>
                    </div>

                    <!-- Rating -->
                    <div class="rating-container">
                        <span class="single-star">★</span>
                        <span class="rating-value"><%= movie.getRating() != null ? String.format(java.util.Locale.US, "%.1f", movie.getRating()) : "N/A" %></span>
                        <span class="rating-text">/10 Rating</span>
                    </div>

                    <!-- Synopsis -->
                    <div class="synopsis">
                        <h3>Synopsis</h3>
                        <p><%= Validation.escapeHtml(movie.getDescription() != null ? movie.getDescription() : "No description available for this movie.") %></p>
                        <% if (movie.getDirector() != null && !movie.getDirector().trim().isEmpty()) { %>
                            <p><strong>Director:</strong> <%= Validation.escapeHtml(movie.getDirector()) %></p>
                        <% } %>
                        <% if (movie.getCast() != null && !movie.getCast().trim().isEmpty()) { %>
                            <p><strong>Cast:</strong> <%= Validation.escapeHtml(movie.getCast()) %></p>
                        <% } %>
                        <% if (movie.getAgeRating() != null && !movie.getAgeRating().trim().isEmpty()) { %>
                            <p><strong>Age Rating:</strong> <%= Validation.escapeHtml(movie.getAgeRating()) %></p>
                        <% } %>
                    </div>
                </div>
            </div>

            <!-- User Ratings & Reviews -->
            <div class="ratings-section" style="margin-top: 2rem; background: rgba(15, 22, 36, 0.85); padding: 1.5rem; border-radius: 10px; color: #dde4ee;">
                <h3 style="color: #ffda00; margin-top: 0;">User Ratings &amp; Reviews</h3>

                <% if (ratingMessage != null && !ratingMessage.isEmpty()) { %>
                    <p style="color: #02e296; font-weight: bold;"><%= Validation.escapeHtml(ratingMessage) %></p>
                <% } %>

                <% if (userId == null) { %>
                    <p><a href="login.jsp?redirect=movieDetails.jsp%3Fid%3D<%= movie.getId() %>" style="color: #02e296;">Sign in</a> to rate this movie.</p>
                <% } else if (myRating != null) { %>
                    <p>You rated this movie <strong><%= myRating.getRating() %>/10</strong>.</p>
                <% } else { %>
                    <form action="SubmitRatingServlet" method="post" style="display: flex; flex-wrap: wrap; gap: 0.75rem; align-items: flex-end; margin-bottom: 1.5rem;">
                        <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
                        <input type="hidden" name="movieId" value="<%= movie.getId() %>">
                        <div>
                            <label for="rating" style="display:block; font-weight:bold; margin-bottom:4px;">Your Rating (1-10)</label>
                            <select id="rating" name="rating" required style="padding: 8px; border-radius: 6px; min-width: 90px;">
                                <option value="">--</option>
                                <% for (int r = 1; r <= 10; r++) { %>
                                    <option value="<%= r %>"><%= r %></option>
                                <% } %>
                            </select>
                        </div>
                        <div style="flex: 1 1 260px;">
                            <label for="comment" style="display:block; font-weight:bold; margin-bottom:4px;">Comment (optional)</label>
                            <input type="text" id="comment" name="comment" maxlength="1000" placeholder="Share your thoughts..." style="width:100%; padding: 8px; border-radius: 6px;">
                        </div>
                        <button type="submit" style="padding: 9px 18px; background: #ffda00; color: #0f1624; border: none; border-radius: 6px; font-weight: bold; cursor: pointer;">Submit Rating</button>
                    </form>
                <% } %>

                <% if (ratings.isEmpty()) { %>
                    <p>No ratings yet. Be the first to rate this movie!</p>
                <% } else { %>
                    <ul style="list-style: none; padding: 0; margin: 0;">
                        <% for (UserRating r : ratings) { %>
                            <li style="border-top: 1px solid #2a3a4d; padding: 0.75rem 0;">
                                <strong style="color: #ffda00;"><%= r.getRating() %>/10</strong>
                                &mdash; <%= Validation.escapeHtml(r.getUserName() != null ? r.getUserName() : "User") %>
                                <% if (r.getComment() != null && !r.getComment().trim().isEmpty()) { %>
                                    <div style="margin-top: 0.25rem;"><%= Validation.escapeHtml(r.getComment()) %></div>
                                <% } %>
                            </li>
                        <% } %>
                    </ul>
                <% } %>
            </div>
        <% } %>
    </div>

    <footer>
        <div>© 2025 Cinema . All rights reserved.</div>
        <div>Developed By: Satya Cinema Team</div>
    </footer>

    <script>
        // Responsive nav toggle
        const hamburger = document.getElementById("hamburger");
        const navList = document.getElementById("nav-list");
        hamburger.addEventListener("click", () => {
            hamburger.classList.toggle("active");
            navList.classList.toggle("show");
        });
    </script>
</body>
</html>