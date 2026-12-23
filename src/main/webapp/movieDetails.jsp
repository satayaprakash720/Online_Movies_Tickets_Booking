<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="dao.cinemaDAO, model.Movie, model.UserRating, java.util.List, java.util.Collections, util.Csrf, util.Validation" %>

<%
    Integer userId = (Integer) session.getAttribute("userId");
    int id = Validation.parseInt(request.getParameter("id"), -1);
    cinemaDAO dao = new cinemaDAO();
    Movie movie = id > 0 ? dao.getMovieById(id) : null;

    List<UserRating> ratings = movie != null ? dao.getMovieRatings(movie.getId()) : Collections.emptyList();
    if (ratings == null) {
        ratings = Collections.emptyList();
    }
    UserRating myRating = (userId != null && movie != null)
            ? dao.getUserRatingForMovie(userId, movie.getId()) : null;
    String csrfToken = Csrf.token(request.getSession());
    String ratingMessage = Validation.trim(request.getParameter("ratingMessage"));

    String ctx = request.getContextPath();
    String fallbackPoster = "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='300' height='450'%3E%3Crect width='300' height='450' fill='%230d1120'/%3E%3Ctext x='150' y='220' fill='%23909bb4' font-family='Arial' font-size='20' text-anchor='middle'%3ENo poster%3C/text%3E%3C/svg%3E";
    request.setAttribute("activeNav", "movies");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <title><%= movie != null ? Validation.escapeHtml(movie.getTitle()) : "Movie details" %> — Cinema</title>
    <%@ include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<%@ include file="/WEB-INF/jspf/site-header.jspf" %>

<main id="main" class="container page-pad">
    <a href="<%= ctx %>/Movies.jsp" class="back-link">← Back to movies</a>

    <% if (movie == null) { %>
        <section class="card empty-state">
            <div class="empty-icon" aria-hidden="true">🎬</div>
            <h2>Movie not found</h2>
            <p>The movie you're looking for doesn't exist or has been removed.</p>
            <a href="<%= ctx %>/Movies.jsp" class="btn btn-primary">Browse all movies</a>
        </section>
    <% } else {
        String detailTitle = Validation.escapeHtml(movie.getTitle());
        String poster = Validation.escapeHtml(movie.getPosterUrl() != null && !movie.getPosterUrl().trim().isEmpty()
                ? movie.getPosterUrl() : fallbackPoster);
        String ratingText = movie.getRating() != null
                ? String.format(java.util.Locale.US, "%.1f", movie.getRating()) : "N/A";
    %>
        <div class="details-grid">
            <aside class="details-poster">
                <div class="poster-frame">
                    <img src="<%= poster %>" alt="<%= detailTitle %> poster">
                </div>
                <a href="BookTicketServlet?movieId=<%= movie.getId() %>" class="btn btn-primary btn-lg">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 9a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v1a2 2 0 0 0 0 4v1a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-1a2 2 0 0 0 0-4z"/><path d="M13 7v10" stroke-dasharray="2 3"/></svg>
                    Book ticket now
                </a>
            </aside>

            <div class="details-info">
                <span class="eyebrow">Now showing</span>
                <h1 class="details-title"><%= detailTitle %></h1>

                <div class="meta-chips">
                    <span class="chip">🎭 <%= Validation.escapeHtml(movie.getGenre() != null && !movie.getGenre().trim().isEmpty() ? movie.getGenre() : "Movie") %></span>
                    <% if (movie.getDuration() != null && !movie.getDuration().trim().isEmpty()) { %>
                        <span class="chip">⏱ <%= Validation.escapeHtml(movie.getDuration()) %></span>
                    <% } %>
                    <% if (movie.getLanguage() != null && !movie.getLanguage().trim().isEmpty()) { %>
                        <span class="chip">🌐 <%= Validation.escapeHtml(movie.getLanguage()) %></span>
                    <% } %>
                    <% if (movie.getAgeRating() != null && !movie.getAgeRating().trim().isEmpty()) { %>
                        <span class="chip">🔞 <%= Validation.escapeHtml(movie.getAgeRating()) %></span>
                    <% } %>
                </div>

                <div class="rating-row">
                    <span class="rating-star" aria-hidden="true">★</span>
                    <span class="rating-big"><%= ratingText %></span>
                    <span class="rating-outof">/ 10</span>
                    <span class="rating-caption"><%= ratings.size() %> audience <%= ratings.size() == 1 ? "review" : "reviews" %></span>
                </div>

                <div class="info-card">
                    <h2>Storyline</h2>
                    <p class="synopsis-text"><%= Validation.escapeHtml(movie.getDescription() != null && !movie.getDescription().trim().isEmpty()
                            ? movie.getDescription() : "No description available for this movie.") %></p>
                    <div class="credit-grid">
                        <% if (movie.getDirector() != null && !movie.getDirector().trim().isEmpty()) { %>
                            <div><small>Director</small><span><%= Validation.escapeHtml(movie.getDirector()) %></span></div>
                        <% } %>
                        <% if (movie.getCast() != null && !movie.getCast().trim().isEmpty()) { %>
                            <div><small>Cast</small><span><%= Validation.escapeHtml(movie.getCast()) %></span></div>
                        <% } %>
                        <% if (movie.getReleaseDate() != null && !movie.getReleaseDate().trim().isEmpty()) { %>
                            <div><small>Release date</small><span><%= Validation.escapeHtml(movie.getReleaseDate()) %></span></div>
                        <% } %>
                        <div><small>Format</small><span>2D · Dolby Atmos</span></div>
                    </div>
                </div>

                <section class="card reviews-card" aria-labelledby="reviews-title">
                    <div class="reviews-head">
                        <h2 id="reviews-title">Ratings &amp; reviews</h2>
                        <span class="badge badge-amber">★ <%= ratingText %> average</span>
                    </div>

                    <% if (ratingMessage != null && !ratingMessage.isEmpty()) { %>
                        <div class="alert alert-success" role="status"><%= Validation.escapeHtml(ratingMessage) %></div>
                    <% } %>

                    <% if (userId == null) { %>
                        <div class="alert alert-info">
                            <span><a href="<%= ctx %>/login.jsp?redirect=movieDetails.jsp%3Fid%3D<%= movie.getId() %>" style="text-decoration:underline;font-weight:700;">Sign in</a> to rate and review this movie.</span>
                        </div>
                    <% } else if (myRating != null) { %>
                        <div class="alert alert-success">
                            <span>You rated this movie <strong><%= myRating.getRating() %>/10</strong>. Thanks for sharing your thoughts!</span>
                        </div>
                    <% } else { %>
                        <form action="<%= ctx %>/SubmitRatingServlet" method="post" class="review-form">
                            <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
                            <input type="hidden" name="movieId" value="<%= movie.getId() %>">
                            <div class="form-group rating-group">
                                <label for="rating">Your rating</label>
                                <select id="rating" name="rating" required>
                                    <option value="">—</option>
                                    <% for (int r = 1; r <= 10; r++) { %>
                                        <option value="<%= r %>"><%= r %> / 10</option>
                                    <% } %>
                                </select>
                            </div>
                            <div class="form-group comment-group">
                                <label for="comment">Comment <span class="muted">(optional)</span></label>
                                <input type="text" id="comment" name="comment" maxlength="1000" placeholder="Share your thoughts about the movie…">
                            </div>
                            <button type="submit" class="btn btn-primary">Submit rating</button>
                        </form>
                    <% } %>

                    <% if (ratings.isEmpty()) { %>
                        <p class="muted" style="margin:0;">No reviews yet. Be the first to rate this movie!</p>
                    <% } else { %>
                        <div class="review-list">
                            <% for (UserRating r : ratings) {
                                String reviewer = r.getUserName() != null && !r.getUserName().trim().isEmpty() ? r.getUserName().trim() : "User";
                                String initial = reviewer.substring(0, 1).toUpperCase();
                            %>
                            <div class="review-item">
                                <div class="review-avatar" aria-hidden="true"><%= Validation.escapeHtml(initial) %></div>
                                <div class="review-body">
                                    <div class="review-meta">
                                        <strong><%= Validation.escapeHtml(reviewer) %></strong>
                                        <span class="badge badge-amber">★ <%= r.getRating() %>/10</span>
                                    </div>
                                    <% if (r.getComment() != null && !r.getComment().trim().isEmpty()) { %>
                                        <p class="review-comment"><%= Validation.escapeHtml(r.getComment()) %></p>
                                    <% } %>
                                </div>
                            </div>
                            <% } %>
                        </div>
                    <% } %>
                </section>
            </div>
        </div>
    <% } %>
</main>

<%@ include file="/WEB-INF/jspf/site-footer.jspf" %>
</body>
</html>
