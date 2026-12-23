<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="java.util.List, java.util.ArrayList, dao.cinemaDAO, model.Movie, util.Validation" %>
<%
    // Logged-in customer info (LoginServlet stores userId as Integer).
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    String userRole = (String) session.getAttribute("userRole");
    boolean isAdmin = "admin".equalsIgnoreCase(userRole)
            || session.getAttribute("adminId") != null;

    // Generate user avatar from name
    String userAvatar = "";
    if (userName != null && !userName.trim().isEmpty()) {
        String[] nameParts = userName.trim().split("\\s+");
        if (nameParts.length >= 2) {
            userAvatar = nameParts[0].substring(0, 1) + nameParts[nameParts.length - 1].substring(0, 1);
        } else {
            userAvatar = userName.length() >= 2 ? userName.substring(0, 2) : userName + "U";
        }
        userAvatar = userAvatar.toUpperCase();
    }

    List<Movie> allMovies = new cinemaDAO().getAllMovies();
    if (allMovies == null) {
        allMovies = new ArrayList<>();
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>All Movies - Cinema Everywhere</title>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;700&display=swap" rel="stylesheet" />
    <style>
        /* Reset & base */
        *, *::before, *::after {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: "Arial Black", Arial, sans-serif;
            background-color: rgb(104, 119, 97);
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
            font-size: 1.4rem;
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

        /* Admin Badge */
        .admin-badge {
            background-color: #16c79c;
            color: #0f1624;
            padding: 2px 8px;
            border-radius: 12px;
            font-size: 0.7rem;
            font-weight: bold;
            margin-left: 8px;
        }

        /* User Avatar */
        .user-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: linear-gradient(135deg, #ffda00, #16c79c);
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 700;
            font-size: 1rem;
            color: #0f1624;
            cursor: pointer;
            transition: transform 0.3s ease;
        }

        .user-avatar:hover {
            transform: scale(1.1);
        }

        .user-menu {
            position: relative;
        }

        .user-dropdown {
            position: absolute;
            top: 100%;
            right: 0;
            background-color: #1a2739;
            border: 1px solid #2a3a4d;
            border-radius: 8px;
            padding: 0.5rem 0;
            min-width: 180px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.5);
            display: none;
            z-index: 1000;
        }

        .user-dropdown.show {
            display: block;
        }

        .user-dropdown-item {
            padding: 0.75rem 1rem;
            color: #dde4ee;
            transition: background-color 0.3s ease;
            display: block;
        }

        .user-dropdown-item:hover {
            background-color: #2a3a4d;
            color: #ffda00;
        }

        .user-info {
            padding: 0.75rem 1rem;
            border-bottom: 1px solid #2a3a4d;
            color: #ffda00;
            font-weight: 600;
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

        /* Page Header */
        .page-header {
            background: linear-gradient(135deg, #1a2739 0%, #0f1624 100%);
            padding: 1rem 0rem;
            text-align: center;
            border-bottom: 1px solid #1e2739;
        }

        .page-title {
            font-size: 3rem;
            color: #ffda00;
            margin-bottom: 1rem;
            text-shadow: 2px 2px 0 #b28500;
        }

        .page-subtitle {
            font-size: 1.2rem;
            color: #dde4eecc;
            max-width: 600px;
            margin: 0 auto;
        }

        /* Filter Section */
        .filter-section {
            max-width: 1200px;
            margin: 2rem auto;
            padding: 0 1.4rem;
        }

        .filter-container {
            display: flex;
            gap: 1rem;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            background-color: #1a2739;
            padding: 1rem;
            border-radius: 8px;
        }

        .search-box {
            flex: 1;
            min-width: 250px;
        }

        .search-box input {
            width: 100%;
            padding: 0.75rem;
            border: 1px solid #2a3a4d;
            border-radius: 6px;
            background-color: #0f1624;
            color: #dde4ee;
            font-size: 1rem;
        }

        .filter-options {
            display: flex;
            gap: 1rem;
            flex-wrap: wrap;
        }

        .filter-select {
            padding: 0.75rem;
            border: 1px solid #2a3a4d;
            border-radius: 6px;
            background-color: #0f1624;
            color: #dde4ee;
            font-size: 0.9rem;
            min-width: 150px;
        }

        /* Movies Section */
        main {
            max-width: 1200px;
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

        .movies-count {
            color: #8494b4;
            font-size: 0.9rem;
            font-weight: normal;
        }

        /* Movie Grid */
        .movie-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(230px, 1fr));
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
            transform: translateY(-5px);
            transition: transform 0.3s ease;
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

        /* Login Modal */
        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0, 0, 0, 0.8);
            z-index: 2000;
            justify-content: center;
            align-items: center;
        }

        .modal.show {
            display: flex;
        }

        .modal-content {
            background-color: #1a2739;
            border-radius: 12px;
            padding: 2rem;
            max-width: 450px;
            width: 90%;
            text-align: center;
            box-shadow: 0 0 20px rgba(0, 0, 0, 0.5);
            border: 1px solid #2a3a4d;
        }

        .modal h2 {
            color: #ffda00;
            margin-bottom: 1rem;
            font-size: 1.8rem;
        }

        .modal p {
            color: #dde4ee;
            margin-bottom: 1.5rem;
            line-height: 1.5;
        }

        .modal-buttons {
            display: flex;
            gap: 1rem;
            justify-content: center;
            flex-wrap: wrap;
        }

        .modal-btn {
            padding: 0.75rem 1.5rem;
            border: none;
            border-radius: 6px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            min-width: 120px;
        }

        .modal-btn.user-login {
            background-color: #ffda00;
            color: #0f1624;
        }

        .modal-btn.admin-login {
            background-color: #ff6b6b;
            color: #0f1624;
        }

        .modal-btn.register {
            background-color: #16c79c;
            color: #0f1624;
        }

        .modal-btn.cancel {
            background-color: #8494b4;
            color: #0f1624;
        }

        .modal-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.3);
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

        /* Responsive */
        @media (max-width: 768px) {
            .page-title {
                font-size: 2rem;
            }
            
            .filter-container {
                flex-direction: column;
                align-items: stretch;
            }
            
            .search-box {
                min-width: 100%;
            }
            
            .filter-options {
                width: 100%;
                justify-content: space-between;
            }
            
            .filter-select {
                min-width: calc(50% - 0.5rem);
            }

            .modal-buttons {
                flex-direction: column;
            }

            .modal-btn {
                min-width: 100%;
            }
        }
    </style>
</head>
<body>
    <!-- Header / Navbar -->
    <header>
        <div class="logo">Cinema</div>
        <nav>
            <ul id="nav-list">
                <li><a href="<%= request.getContextPath() %>/index.jsp">Home</a></li>
                <li><a href="<%= request.getContextPath() %>/Movies.jsp" class="active">Movies</a></li>
                <li><a href="<%= request.getContextPath() %>/About.jsp">About Us</a></li>
                <li><a href="<%= request.getContextPath() %>/Contact.jsp">Contact</a></li>
                <% if(userId != null) { %>
                    <li class="user-menu">
                        <div class="user-avatar" id="user-avatar">
                            <%= Validation.escapeHtml(userAvatar) %>
                            <% if(isAdmin) { %>
                                <span class="admin-badge">ADMIN</span>
                            <% } %>
                        </div>
                        <div class="user-dropdown" id="user-dropdown">
                            <div class="user-info">
                                <%= Validation.escapeHtml(userName != null ? userName : "User") %>
                                <% if(isAdmin) { %>
                                    <div style="font-size: 0.8rem; color: #16c79c; margin-top: 4px;">Administrator</div>
                                <% } %>
                            </div>
                            <% if(isAdmin) { %>
                                <a href="<%= request.getContextPath() %>/AdminDashboardServlet" class="user-dropdown-item">Admin Dashboard</a>
                            <% } %>
                            <a href="<%= request.getContextPath() %>/BookingController?action=viewBookings" class="user-dropdown-item">My Bookings</a>
                            <form action="<%= request.getContextPath() %>/logout" method="post" style="margin:0;"><input type="hidden" name="csrfToken" value="<%= util.Validation.escapeHtml(util.Csrf.token(session)) %>"><button type="submit" class="user-dropdown-item" 
                        </div>
                    </li>
                <% } else { %>
                    
                    <li><a href="<%= request.getContextPath() %>/login.jsp">Login</a></li>
                <% } %>
            </ul>
        </nav>
        <div class="hamburger" id="hamburger">
            <div></div>
            <div></div>
            <div></div>
        </div>
    </header>

    <!-- Login Required Modal -->
    <div class="modal" id="loginModal">
        <div class="modal-content">
            <h2>Login Required</h2>
            <p>You need to login or register to book tickets. Please choose your preferred login method:</p>
            <div class="modal-buttons">
                <button class="modal-btn user-login" onclick="redirectToUserLogin()">Login</button>
                
                <%--
                <button class="modal-btn admin-login" onclick="redirectToAdminLogin()">Admin Login</button>
                <button class="modal-btn register" onclick="redirectToRegister()">Register</button>
                 --%>
                
                <button class="modal-btn cancel" onclick="closeModal()">Cancel</button>
            </div>
        </div>
    </div>

    <!-- Page Header -->
    <div class="page-header">
        <h1 class="page-title">All Movies</h1>
        <p class="page-subtitle">Discover our complete collection of films. Find your next favorite movie!</p>
    </div>

    <!-- Filters Section -->
    <div class="filter-section">
        <div class="filter-container">
            <div class="search-box">
                <input type="text" id="search-input" placeholder="Search movies by title...">
            </div>
            <div class="filter-options">
                <select class="filter-select" id="genre-filter">
                    <option value="">All Genres</option>
                    <option value="Action">Action</option>
                    <option value="Drama">Drama</option>
                    <option value="Horror">Horror</option>
                    <option value="Comedy">Comedy</option>
                    <option value="Thriller">Thriller</option>
                    <option value="Sci-Fi">Sci-Fi</option>
                    <option value="Romance">Romance</option>
                </select>
                <select class="filter-select" id="rating-filter">
                    <option value="">All Ratings</option>
                    <option value="9">9+ Stars</option>
                    <option value="8">8+ Stars</option>
                    <option value="7">7+ Stars</option>
                    <option value="6">6+ Stars</option>
                </select>
            </div>
        </div>
    </div>

    <!-- Movies Grid -->
    <main>
        <div class="section-header">
            <h3>Movies Collection <span class="movies-count">(<%= allMovies.size() %> movies)</span></h3>
        </div>
        <div class="movie-grid" id="movie-grid">
            <%
                if(allMovies.isEmpty()) {
            %>
                <div class="no-movies">
                    <p>No movies found in the database. Please check back later!</p>
                </div>
            <%
                } else {
                    for(Movie movie : allMovies) {
                        String titleEsc = Validation.escapeHtml(movie.getTitle());
                        String genreEsc = Validation.escapeHtml(movie.getGenre() != null ? movie.getGenre() : "Movie");
                        String titleLower = Validation.escapeHtml(movie.getTitle() == null ? "" : movie.getTitle().toLowerCase());
                        String ratingText = movie.getRating() != null ? String.format("%.1f", movie.getRating()) : "N/A";
                        String ratingValue = movie.getRating() != null ? String.format(java.util.Locale.US, "%.1f", movie.getRating()) : "0";
                        String poster = Validation.escapeHtml(movie.getPosterUrl() != null && !movie.getPosterUrl().trim().isEmpty()
                                ? movie.getPosterUrl()
                                : "https://via.placeholder.com/300x450/1a273d/ffffff?text=No+Image");
            %>
                <div class="movie-card" onclick="location.href='movieDetails.jsp?id=<%= movie.getId() %>'"
                     data-title="<%= titleLower %>"
                     data-genre="<%= genreEsc %>"
                     data-rating="<%= ratingValue %>">
                    <div class="movie-poster">
                        <img src="<%= poster %>" 
                             alt="<%= titleEsc %>" 
                             onerror="this.onerror=null;this.src='https://via.placeholder.com/300x450/1a273d/ffffff?text=No+Image';" />
                    </div>
                    <div class="movie-title"><%= titleEsc %></div>
                    <div class="movie-meta"><%= genreEsc %></div>
                    <div class="rating-container">
                        <span class="single-star">★</span>
                        <span class="rating-value"><%= ratingText %></span>
                        <span class="rating-text">/10</span>
                    </div>
                    <div class="movie-actions">
                        <button class="btn-book" onclick="handleBookClick(event, <%= movie.getId() %>)">Book Ticket</button>
                        <a href="movieDetails.jsp?id=<%= movie.getId() %>" class="rating-text" onclick="event.stopPropagation();">Details</a>
                    </div>
                </div>
            <%
                    }
                }
            %>
        </div>
    </main>

    <!-- Footer -->
    <footer>
        <div>© 2025 Cinema. All rights reserved.</div>
        <div>Developed By: Satya Cinema Team</div>
    </footer>

    <script>
        // Hamburger menu
        const isLoggedIn = <%= userId != null %>;
        const hamburger = document.getElementById("hamburger");
        const navList = document.getElementById("nav-list");
        hamburger.addEventListener("click", () => { hamburger.classList.toggle("active"); navList.classList.toggle("show"); });

        // User dropdown
        const userAvatar = document.getElementById("user-avatar");
        const userDropdown = document.getElementById("user-dropdown");
        if (userAvatar && userDropdown) {
            userAvatar.addEventListener("click", (e) => { e.stopPropagation(); userDropdown.classList.toggle("show"); });
            document.addEventListener("click", () => { userDropdown.classList.remove("show"); });
        }

        // Search and filters
        const searchInput = document.getElementById("search-input");
        const genreFilter = document.getElementById("genre-filter");
        const ratingFilter = document.getElementById("rating-filter");
        const movieCards = document.querySelectorAll(".movie-card");

        function filterMovies() {
            const searchTerm = searchInput.value.toLowerCase();
            const selectedGenre = genreFilter.value;
            const selectedRating = ratingFilter.value;
            let visibleCount = 0;
            movieCards.forEach((card) => {
                const title = card.getAttribute("data-title") || "";
                const genre = card.getAttribute("data-genre") || "";
                const rating = parseFloat(card.getAttribute("data-rating")) || 0;
                const matchesSearch = title.includes(searchTerm);
                const matchesGenre = !selectedGenre || genre.includes(selectedGenre);
                const matchesRating = !selectedRating || rating >= parseFloat(selectedRating);
                if (matchesSearch && matchesGenre && matchesRating) {
                    card.style.display = "flex";
                    visibleCount++;
                } else {
                    card.style.display = "none";
                }
            });
            const countElement = document.querySelector(".movies-count");
            if (countElement) {
                countElement.textContent = "(" + visibleCount + " movies)";
            }
        }

        searchInput.addEventListener("input", filterMovies);
        genreFilter.addEventListener("change", filterMovies);
        ratingFilter.addEventListener("change", filterMovies);

        // Login modal shown to guests who click "Book Ticket"
        const loginModal = document.getElementById("loginModal");
        let currentMovieId = null;

        function showLoginModal(movieId) {
            currentMovieId = movieId;
            loginModal.classList.add("show");
        }

        function closeModal() {
            loginModal.classList.remove("show");
            currentMovieId = null;
        }

        function redirectToUserLogin() {
            const target = currentMovieId
                ? "BookTicketServlet?movieId=" + encodeURIComponent(currentMovieId)
                : "Movies.jsp";
            window.location.href = "login.jsp?redirect=" + encodeURIComponent(target);
        }

        function handleBookClick(event, movieId) {
            event.stopPropagation();
            if (isLoggedIn) {
                window.location.href = "BookTicketServlet?movieId=" + encodeURIComponent(movieId);
            } else {
                showLoginModal(movieId);
            }
        }

        loginModal.addEventListener("click", (e) => { if (e.target === loginModal) { closeModal(); } });
        document.addEventListener("keydown", (e) => { if (e.key === "Escape") { closeModal(); } });

        document.addEventListener("DOMContentLoaded", filterMovies);
    </script>
</body>
</html>
