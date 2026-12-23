<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="java.util.List, java.util.ArrayList, dao.cinemaDAO, model.Movie, util.Validation" %>

<%
    // Movies shown on the home page must have a rating above 5/10.
    cinemaDAO dao = new cinemaDAO();
    List<Movie> allMovies = dao.getAllMovies();
    if (allMovies == null) {
        allMovies = new ArrayList<>();
    }

    List<Movie> highRatedMovies = new ArrayList<>();
    for (Movie movie : allMovies) {
        if (movie.getRating() != null && movie.getRating() > 5) {
            highRatedMovies.add(movie);
        }
    }

    // Customer session attributes (userId is stored as Integer by LoginServlet).
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    boolean adminSession = session.getAttribute("adminId") != null;
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Cinema Everywhere - Experience the Magic of Movies</title>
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

        /* Hero Slider Section */
        .hero {
            position: relative;
            background-color: #0f1624;
            width: 100%;
            aspect-ratio: 16 / 7;
            overflow: hidden;
        }

        .hero-slider {
            position: relative;
            height: 100%;
        }

        .slide {
            position: absolute;
            width: 100%;
            height: 100%;
            top: 0;
            left: 0;
            background-position: center center;
            background-size: cover;
            background-repeat: no-repeat;
            filter: brightness(0.7) saturate(1.2);
            opacity: 0;
            transition: opacity 1s ease-in-out;
            display: flex;
            justify-content: center;
            align-items: center;
        }

        .slide.active {
            opacity: 1;
            position: relative;
            z-index: 2;
        }

        .slide::before {
            content: "";
            position: absolute;
            inset: 2;
            background: radial-gradient(ellipse at center, rgba(0, 0, 0, 0.3) 0%, #0f1624 80%);
            z-index: 1;
        }

        .hero-content {
            position: relative;
            z-index: 3;
            text-align: center;
            max-width: 850px;
            padding: 0 1rem;
        }

        .hero-title {
            font-family: "Arial Black", Arial, sans-serif;
            font-weight: 900;
            font-size: 5rem;
            line-height: 1.1;
            color: #ffda00;
            text-shadow: 4px 4px 0 #b28500, 8px 8px 12px rgba(0, 0, 0, 0.9);
            margin: 0 0 0.4rem;
            letter-spacing: 0.02em;
        }

        .hero-subtitle {
            font-weight: 600;
            font-size: 1.2rem;
            color: #dde4eecc;
            letter-spacing: 0.06em;
            text-transform: uppercase;
        }

        .slider-arrows {
            position: absolute;
            top: 50%;
            width: 100%;
            display: flex;
            justify-content: space-between;
            transform: translateY(-50%);
            z-index: 10;
            padding: 0 1rem;
        }

        .arrow-btn {
            background: rgba(0, 0, 0, 0.35);
            border: none;
            color: #ffda00;
            font-size: 1.8rem;
            border-radius: 50%;
            width: 38px;
            height: 38px;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: background-color 0.25s ease;
        }

        .arrow-btn:hover {
            background: rgba(255, 218, 0, 0.85);
            color: #0f1624;
            cursor: pointer;
        }

        /* Movies Section */
        main {
            max-width: 1080px;
            margin: 0 auto 3rem;
            padding: 0 1.4rem;
        }

        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            color: #16c79c;
            font-weight: 700;
            font-size: 1.1rem;
            border-left: 3.5px solid #16c79c;
            padding-left: 0.7rem;
            margin-bottom: 1rem;
        }

        .view-more {
            color: #16c79c;
            font-weight: 600;
            font-size: 0.88rem;
            letter-spacing: 0.04em;
            display: flex;
            align-items: center;
            gap: 0.12rem;
        }

        .view-more:hover {
            text-decoration: underline;
            cursor: pointer;
        }

        /* Movie Grid */
        .movie-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(230px, 1fr));
            gap: 1rem 1.3rem;
        }

        .movie-card {
            background-color: #101c2d;
            border-radius: 12px;
            padding: 0.8rem;
            display: flex;
            flex-direction: column;
            height: 100%;
            transition: box-shadow 0.3s;
            box-shadow: 0 0 5px #000000cc;
        }

        .movie-card:hover {
            box-shadow: 0 0 7px #16c79ccc;
            cursor: pointer;
        }

        .movie-poster {
            aspect-ratio: 2/3;
            border-radius: 9px;
            margin-bottom: 0.84rem;
            overflow: hidden;
            box-shadow: 0 0 10px rgba(22, 199, 156, 0.15);
            background-color: #000812;
            display: flex;
            justify-content: center;
            align-items: center;
        }

        .movie-poster img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            pointer-events: none;
        }

        .movie-title {
            font-size: 0.88rem;
            font-weight: 700;
            margin-bottom: 0.5rem;
            line-height: 1.2em;
            color: #dde4eecc;
            min-height: 2.6em;
        }

        .movie-meta {
            font-size: 0.8rem;
            color: #8494b4;
            margin-bottom: 0.5rem;
        }

        .movie-actions {
            margin-top: auto;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .btn-book {
            background-color: #ffda00;
            color: #0f1624;
            border: none;
            border-radius: 6px;
            padding: 6px 12px;
            font-weight: 700;
            font-size: 0.9rem;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            box-shadow: 3px 3px 8px #b28b00cc;
            transition: filter 0.25s ease;
        }

        .btn-book:hover {
            filter: brightness(1.15);
            cursor: pointer;
        }

        /* Single Star Rating System */
        .rating-container {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 0.5rem;
        }

        .single-star {
            font-size: 24px;
            color: #ffda00;
            margin-right: 5px;
        }

        .rating-value {
            font-size: 0.9rem;
            font-weight: 600;
            color: #ffda00;
        }

        .rating-text {
            font-size: 0.8rem;
            color: #8494b4;
        }

        /* No Movies Message */
        .no-movies {
            text-align: center;
            padding: 3rem;
            color: #8494b4;
            font-size: 1.1rem;
            grid-column: 1 / -1;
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
        }
    </style>
</head>
<body>
    <header>
        <div class="logo">Cinema</div>
        <nav>
            <ul id="nav-list">
                <li><a href="index.jsp" class="active">Home</a></li>
                <li><a href="Movies.jsp">Movies</a></li>
                <li><a href="About.jsp">About Us</a></li>
                <li><a href="Contact.jsp">Contact</a></li>
                <% if (userId != null) { %>
                    <li><a href="BookingController?action=viewBookings">My Bookings</a></li>
                    <li><form action="logout" method="post" style="display:inline;margin:0;"><input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(util.Csrf.token(session)) %>"><button type="submit" style="background:none;border:none;color:#dde4ee;font:inherit;font-weight:600;cursor:pointer;padding:0;">Logout (<%= Validation.escapeHtml(userName != null ? userName : "User") %>)</button></form></li>
                <% } else if (adminSession) { %>
                    <li><a href="AdminDashboardServlet">Admin Dashboard</a></li>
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

    <section class="hero">
        <div class="hero-slider" id="hero-slider">
           <%--
            class="hero-slider" id="hero-slider">
            <div class="slide active" style="background-image: url('https://images.unsplash.com/photo-1595769816263-9b910be24d5f?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1779&q=80')"></div>
            <div class="slide" style="background-image: url('https://images.unsplash.com/photo-1489599809519-e0c7d9c93c2f?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1770&q=80')"></div>
            <div class="slide" style="background-image: url('https://images.unsplash.com/photo-1536440136628-849c177e76a1?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1750&q=80')"></div>
            --%>
            <div class="slide active" style="background-image: url('poster/main1.jpeg')"></div>
            <div class="slide" style="background-image: url('poster/main.jpg')"></div>
            <div class="slide" style="background-image: url('poster/main2.jpeg')"></div>
        </div>
        <div class="hero-content">
            <h1 class="hero-title">Cinema</h1>
            <p class="hero-subtitle">Experience the magic of movies</p>
        </div>
        <div class="slider-arrows">
            <button class="arrow-btn" id="prev-slide">❮</button>
            <button class="arrow-btn" id="next-slide">❯</button>
        </div>
    </section>

    <main>
        <div class="section-header">
            <h3></h3>
            <a href="Movies.jsp" class="view-more">View All Movies →</a>
        </div>

        <div class="movie-grid">
            <%
                if(highRatedMovies.isEmpty()) {
            %>
                <div class="no-movies">
                    <p>No highly rated movies found at the moment. Please check back later!</p>
                </div>
            <%
                } else {
                    int count = 0;
                    for(Movie movie : highRatedMovies) {
                        if(count < 12) { // Limit to 12 movies for better layout
                            count++;
                            // Convert 10-point rating to 5-point for display
                            double displayRating = movie.getRating() / 2;
            %>
                <div class="movie-card" onclick="location.href='movieDetails.jsp?id=<%= movie.getId() %>'">
                    <div class="movie-poster">
                        <img src="<%= Validation.escapeHtml(movie.getPosterUrl() != null && !movie.getPosterUrl().trim().isEmpty()
                                ? movie.getPosterUrl()
                                : "https://via.placeholder.com/300x450/1a273d/ffffff?text=No+Image") %>" 
                             alt="<%= Validation.escapeHtml(movie.getTitle()) %>" 
                             onerror="this.onerror=null;this.src='https://via.placeholder.com/300x450/1a273d/ffffff?text=No+Image';" />
                    </div>
                    
                    <div class="movie-title"><%= Validation.escapeHtml(movie.getTitle()) %></div>
                    
                    <div class="movie-meta">
                        <%= Validation.escapeHtml(movie.getGenre() != null ? movie.getGenre() : "Movie") %>
                    </div>
                    
                    <!-- Single Star Rating Display -->
                    <div class="rating-container">
                        <span class="single-star">★</span>
                     
                        <span class="rating-text"><%= String.format("%.1f", movie.getRating()) %>/10</span>
                    </div>
                    
                    <div class="movie-actions">
                        <a href="BookTicketServlet?movieId=<%= movie.getId() %>" class="btn-book" onclick="event.stopPropagation();">
                            Book Ticket
                        </a>
                        <a href="movieDetails.jsp?id=<%= movie.getId() %>" class="rating-text" style="background-color: yellow;padding: 4px 8px;
    border-radius: 4px;
    text-decoration: none;
    font-weight: bold; color:black" onclick="event.stopPropagation();">Details</a>
                    </div>
                </div>
            <%
                        }
                    }
                }
            %>
        </div>
    </main>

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

        // Hero slider
        const slides = document.querySelectorAll(".slide");
        let currentSlide = 0;
        const totalSlides = slides.length;

        const prevBtn = document.getElementById("prev-slide");
        const nextBtn = document.getElementById("next-slide");

        function updateSlides(newIndex) {
            slides.forEach((slide, i) => {
                slide.classList.toggle("active", i === newIndex);
            });
            currentSlide = newIndex;
        }

        prevBtn.addEventListener("click", () => updateSlides((currentSlide - 1 + totalSlides) % totalSlides));
        nextBtn.addEventListener("click", () => updateSlides((currentSlide + 1) % totalSlides));
        
        // Auto slide every 4 seconds
        setInterval(() => updateSlides((currentSlide + 1) % totalSlides), 4000);
    </script>
</body>
</html>