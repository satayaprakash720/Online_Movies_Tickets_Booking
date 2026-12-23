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

    String ctx = request.getContextPath();
    String fallbackPoster = "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='300' height='450'%3E%3Crect width='300' height='450' fill='%230d1120'/%3E%3Ctext x='150' y='232' fill='%23909bb4' font-family='Arial' font-size='20' text-anchor='middle'%3ENo poster%3C/text%3E%3C/svg%3E";
    request.setAttribute("activeNav", "home");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Cinema — Experience the Magic of Movies</title>
    <%@ include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<%@ include file="/WEB-INF/jspf/site-header.jspf" %>

<main id="main">
    <section class="hero" data-hero aria-label="Featured">
        <div class="hero-slider" aria-hidden="true">
            <div class="hero-slide active" style="background-image:url('<%= ctx %>/poster/main1.jpeg')"></div>
            <div class="hero-slide" style="background-image:url('<%= ctx %>/poster/main.jpg')"></div>
            <div class="hero-slide" style="background-image:url('<%= ctx %>/poster/main2.jpeg')"></div>
        </div>
        <div class="hero-overlay" aria-hidden="true"></div>

        <div class="hero-inner">
            <span class="hero-badge"><span class="pulse-dot"></span> Now showing in cinemas</span>
            <h1 class="hero-title">Big screen.<br><span class="gradient-text">Bigger moments.</span></h1>
            <p class="hero-sub">Discover the latest blockbusters, pick your perfect seat and book your tickets in seconds — all in one place.</p>
            <div class="hero-actions">
                <a href="<%= ctx %>/Movies.jsp" class="btn btn-primary btn-lg">Browse movies <span aria-hidden="true">→</span></a>
                <a href="#now-showing" class="btn btn-secondary btn-lg">See what's on</a>
            </div>
            <div class="hero-meta">
                <div><strong><%= allMovies.size() %></strong><span>Movies playing</span></div>
                <div><strong>3</strong><span>Cinema halls</span></div>
                <div><strong>24/7</strong><span>Online booking</span></div>
            </div>
        </div>

        <div class="slider-arrows">
            <button type="button" class="arrow-btn" data-hero-prev aria-label="Previous slide">‹</button>
            <button type="button" class="arrow-btn" data-hero-next aria-label="Next slide">›</button>
        </div>
        <div class="hero-dots" data-hero-dots></div>
    </section>

    <section class="section" id="now-showing">
        <div class="container">
            <div class="section-head">
                <div>
                    <span class="eyebrow">Featured</span>
                    <h2 class="section-title">Top rated right now</h2>
                    <p class="section-sub">Hand-picked films our audience loves — rated above 5/10 by moviegoers.</p>
                </div>
                <a href="<%= ctx %>/Movies.jsp" class="link-more">View all movies →</a>
            </div>

            <div class="movie-grid">
                <%
                    if (highRatedMovies.isEmpty()) {
                %>
                    <div class="no-movies">
                        <p>No highly rated movies found at the moment. Please check back later!</p>
                    </div>
                <%
                    } else {
                        int count = 0;
                        for (Movie movie : highRatedMovies) {
                            if (count < 12) {
                                count++;
                                String detailUrl = "movieDetails.jsp?id=" + movie.getId();
                                String poster = Validation.escapeHtml(
                                        movie.getPosterUrl() != null && !movie.getPosterUrl().trim().isEmpty()
                                                ? movie.getPosterUrl() : fallbackPoster);
                %>
                <article class="movie-card" onclick="location.href='<%= detailUrl %>'">
                    <a class="movie-poster" href="<%= detailUrl %>" tabindex="-1" aria-hidden="true">
                        <img src="<%= poster %>" alt="<%= Validation.escapeHtml(movie.getTitle()) %>" loading="lazy">
                        <span class="movie-rating-badge">★ <%= String.format(java.util.Locale.US, "%.1f", movie.getRating()) %></span>
                    </a>
                    <div class="movie-card-body">
                        <h3 class="movie-title"><%= Validation.escapeHtml(movie.getTitle()) %></h3>
                        <p class="movie-meta"><%= Validation.escapeHtml(movie.getGenre() != null ? movie.getGenre() : "Movie") %> · <%= String.format(java.util.Locale.US, "%.1f", movie.getRating()) %>/10</p>
                        <div class="movie-actions">
                            <a href="BookTicketServlet?movieId=<%= movie.getId() %>" class="btn btn-primary btn-sm btn-book" onclick="event.stopPropagation();">Book ticket</a>
                            <a href="<%= detailUrl %>" class="link-details" onclick="event.stopPropagation();">Details</a>
                        </div>
                    </div>
                </article>
                <%
                            }
                        }
                    }
                %>
            </div>
        </div>
    </section>

    <section class="section perks-section">
        <div class="container">
            <div class="section-head">
                <div>
                    <span class="eyebrow">Why Cinema</span>
                    <h2 class="section-title">A better way to watch</h2>
                </div>
            </div>
            <div class="perks">
                <div class="perk reveal">
                    <div class="perk-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="2" y="4" width="20" height="14" rx="3"/><path d="M8 21h8M12 18v3"/><path d="m10 8 4 2.5L10 13z"/></svg>
                    </div>
                    <h3>Live seat selection</h3>
                    <p>See exactly which seats are free in real time and pick the perfect view before you pay.</p>
                </div>
                <div class="perk reveal">
                    <div class="perk-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M13 2 4 14h7l-1 8 9-12h-7z"/></svg>
                    </div>
                    <h3>Instant confirmation</h3>
                    <p>Pay with KPay, Wave Pay or CB Pay and get your booking confirmed on the spot.</p>
                </div>
                <div class="perk reveal">
                    <div class="perk-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/><path d="m9 12 2 2 4-4"/></svg>
                    </div>
                    <h3>Safe &amp; simple</h3>
                    <p>Safe, simple checkout with instant confirmation — your tickets are always in your account.</p>
                </div>
            </div>
        </div>
    </section>

    <section class="section" style="padding-top: 0;">
        <div class="container">
            <div class="cta-band reveal">
                <div>
                    <h2>Ready for your next movie night?</h2>
                    <p>Browse what's showing and reserve your seats in under a minute.</p>
                </div>
                <a href="<%= ctx %>/Movies.jsp" class="btn btn-primary btn-lg">Find your movie <span aria-hidden="true">→</span></a>
            </div>
        </div>
    </section>
</main>

<%@ include file="/WEB-INF/jspf/site-footer.jspf" %>
</body>
</html>
