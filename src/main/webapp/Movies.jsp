<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="java.util.List, java.util.ArrayList, java.util.Set, java.util.LinkedHashSet, dao.cinemaDAO, model.Movie, util.Validation" %>
<%
    List<Movie> allMovies = new cinemaDAO().getAllMovies();
    if (allMovies == null) {
        allMovies = new ArrayList<>();
    }

    Set<String> genres = new LinkedHashSet<>();
    for (Movie movie : allMovies) {
        if (movie.getGenre() != null && !movie.getGenre().trim().isEmpty()) {
            genres.add(movie.getGenre().trim());
        }
    }

    String ctx = request.getContextPath();
    String fallbackPoster = "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='300' height='450'%3E%3Crect width='300' height='450' fill='%230d1120'/%3E%3Ctext x='150' y='232' fill='%23909bb4' font-family='Arial' font-size='20' text-anchor='middle'%3ENo poster%3C/text%3E%3C/svg%3E";
    request.setAttribute("activeNav", "movies");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>All Movies — Cinema</title>
    <%@ include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<%@ include file="/WEB-INF/jspf/site-header.jspf" %>

<main id="main">
    <section class="page-hero">
        <div class="container">
            <span class="eyebrow">Now showing</span>
            <h1>Find your next <span class="gradient-text">favourite film</span></h1>
            <p>Search the full collection, filter by genre or rating, and book your seats in seconds.</p>
        </div>
    </section>

    <section class="container" style="padding-bottom: 72px;">
        <div class="toolbar" role="search">
            <div class="search-box">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="m20 20-3.2-3.2"/></svg>
                <input type="search" id="search-input" placeholder="Search movies by title…" aria-label="Search movies by title">
            </div>
            <div class="filter-options">
                <select id="genre-filter" class="filter-select" aria-label="Filter by genre">
                    <option value="">All genres</option>
                    <% for (String genre : genres) { %>
                        <option value="<%= Validation.escapeHtml(genre) %>"><%= Validation.escapeHtml(genre) %></option>
                    <% } %>
                </select>
                <select id="rating-filter" class="filter-select" aria-label="Filter by rating">
                    <option value="">All ratings</option>
                    <option value="9">9+ / 10</option>
                    <option value="8">8+ / 10</option>
                    <option value="7">7+ / 10</option>
                    <option value="6">6+ / 10</option>
                </select>
            </div>
            <span class="filter-count" id="filterCount"><%= allMovies.size() %> movies</span>
        </div>

        <div class="movie-grid" id="movie-grid">
            <%
                if (allMovies.isEmpty()) {
            %>
                <div class="no-movies">
                    <p>No movies are showing right now. Please check back later!</p>
                </div>
            <%
                } else {
                    for (Movie movie : allMovies) {
                        String titleEsc = Validation.escapeHtml(movie.getTitle());
                        String genreRaw = movie.getGenre() != null && !movie.getGenre().trim().isEmpty() ? movie.getGenre().trim() : "Movie";
                        String genreEsc = Validation.escapeHtml(genreRaw);
                        String titleLower = Validation.escapeHtml(movie.getTitle() == null ? "" : movie.getTitle().toLowerCase());
                        String ratingText = movie.getRating() != null
                                ? String.format(java.util.Locale.US, "%.1f", movie.getRating()) : "N/A";
                        String ratingValue = movie.getRating() != null
                                ? String.format(java.util.Locale.US, "%.1f", movie.getRating()) : "0";
                        String poster = Validation.escapeHtml(movie.getPosterUrl() != null && !movie.getPosterUrl().trim().isEmpty()
                                ? movie.getPosterUrl() : fallbackPoster);
                        String detailUrl = "movieDetails.jsp?id=" + movie.getId();
            %>
            <article class="movie-card reveal" onclick="location.href='<%= detailUrl %>'"
                     data-title="<%= titleLower %>"
                     data-genre="<%= genreEsc %>"
                     data-rating="<%= ratingValue %>">
                <a class="movie-poster" href="<%= detailUrl %>" tabindex="-1" aria-hidden="true">
                    <img src="<%= poster %>" alt="<%= titleEsc %>" loading="lazy">
                    <span class="movie-rating-badge">★ <%= ratingText %></span>
                </a>
                <div class="movie-card-body">
                    <h3 class="movie-title"><%= titleEsc %></h3>
                    <p class="movie-meta"><%= genreEsc %> · <%= ratingText %>/10</p>
                    <div class="movie-actions">
                        <a href="BookTicketServlet?movieId=<%= movie.getId() %>" class="btn btn-primary btn-sm btn-book" onclick="event.stopPropagation();">Book ticket</a>
                        <a href="<%= detailUrl %>" class="link-details" onclick="event.stopPropagation();">Details</a>
                    </div>
                </div>
            </article>
            <%
                    }
                }
            %>
            <div class="no-movies" id="noResults" hidden>
                <p>No movies match your search. Try a different title, genre or rating.</p>
            </div>
        </div>
    </section>
</main>

<%@ include file="/WEB-INF/jspf/site-footer.jspf" %>
<script>
    (function () {
        var searchInput = document.getElementById("search-input");
        var genreFilter = document.getElementById("genre-filter");
        var ratingFilter = document.getElementById("rating-filter");
        var cards = document.querySelectorAll("#movie-grid .movie-card");
        var countEl = document.getElementById("filterCount");
        var noResults = document.getElementById("noResults");

        function applyFilters() {
            var term = searchInput.value.trim().toLowerCase();
            var genre = genreFilter.value.trim().toLowerCase();
            var minRating = parseFloat(ratingFilter.value) || 0;
            var visible = 0;

            cards.forEach(function (card) {
                var title = (card.getAttribute("data-title") || "").toLowerCase();
                var cardGenre = (card.getAttribute("data-genre") || "").toLowerCase();
                var rating = parseFloat(card.getAttribute("data-rating")) || 0;
                var matches = title.indexOf(term) !== -1
                    && (!genre || cardGenre.indexOf(genre) !== -1)
                    && rating >= minRating;

                card.hidden = !matches;
                card.style.display = matches ? "flex" : "none";
                if (matches) {
                    visible++;
                    card.classList.add("in");
                }
            });

            if (countEl) {
                countEl.textContent = visible + (visible === 1 ? " movie" : " movies");
            }
            if (noResults) {
                noResults.hidden = visible !== 0 || cards.length === 0;
            }
        }

        searchInput.addEventListener("input", applyFilters);
        genreFilter.addEventListener("change", applyFilters);
        ratingFilter.addEventListener("change", applyFilters);
        applyFilters();
    })();
</script>
</body>
</html>
