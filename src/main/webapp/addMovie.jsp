<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="util.Csrf, util.Validation" %>
<%
    String errorMessage = (String) request.getAttribute("errorMessage");
    String csrfToken = Csrf.token(request.getSession());
    String ctx = request.getContextPath();
    request.setAttribute("activeNav", "");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Add movie — Cinema admin</title>
    <%@ include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<%@ include file="/WEB-INF/jspf/site-header.jspf" %>

<main id="main" class="container page-pad">
    <div class="form-page">
        <a href="<%= ctx %>/AdminDashboardServlet" class="back-link">← Back to dashboard</a>

        <section class="card form-card">
            <div class="form-card-head">
                <span class="eyebrow">Admin · Movies</span>
                <h1>Add a new movie</h1>
                <p>Fill in the details below. Movies rated above 5/10 appear on the home page.</p>
            </div>

            <% if (errorMessage != null && !errorMessage.trim().isEmpty()) { %>
                <div class="alert alert-error" role="alert"><%= Validation.escapeHtml(errorMessage) %></div>
            <% } %>

            <form action="<%= ctx %>/AddMovieServlet" method="post">
                <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">

                <div class="form-group">
                    <label for="title">Title *</label>
                    <input type="text" id="title" name="title" maxlength="200" placeholder="e.g. The Last Horizon" required>
                </div>

                <div class="form-grid-2">
                    <div class="form-group">
                        <label for="genre">Genre</label>
                        <input type="text" id="genre" name="genre" maxlength="80" placeholder="Action, Drama…">
                    </div>
                    <div class="form-group">
                        <label for="rating">Rating (0–10)</label>
                        <input type="number" id="rating" name="rating" step="0.1" min="0" max="10" placeholder="8.5">
                    </div>
                </div>

                <div class="form-group">
                    <label for="description">Description</label>
                    <textarea id="description" name="description" placeholder="Short synopsis shown on the movie details page."></textarea>
                </div>

                <div class="form-group">
                    <label for="posterUrl">Poster URL / Path</label>
                    <input type="text" id="posterUrl" name="posterUrl" maxlength="500" placeholder="poster/p7.jpg">
                    <span class="form-hint">Use a file from the <code>poster/</code> folder or a full image URL.</span>
                </div>

                <div class="form-section-title">Movie details</div>
                <div class="form-grid-2">
                    <div class="form-group">
                        <label for="duration">Duration</label>
                        <input type="text" id="duration" name="duration" maxlength="40" placeholder="2h 10m">
                    </div>
                    <div class="form-group">
                        <label for="releaseDate">Release date</label>
                        <input type="text" id="releaseDate" name="releaseDate" maxlength="40" placeholder="2025-12-01">
                    </div>
                    <div class="form-group">
                        <label for="language">Language</label>
                        <input type="text" id="language" name="language" maxlength="60" placeholder="English">
                    </div>
                    <div class="form-group">
                        <label for="ageRating">Age rating</label>
                        <input type="text" id="ageRating" name="ageRating" maxlength="20" placeholder="PG-13">
                    </div>
                    <div class="form-group">
                        <label for="director">Director</label>
                        <input type="text" id="director" name="director" maxlength="120">
                    </div>
                    <div class="form-group">
                        <label for="cast">Cast</label>
                        <input type="text" id="cast" name="cast" maxlength="500">
                    </div>
                </div>

                <div class="form-section-title">Showtimes</div>
                <div id="showtimes-container" class="showtime-rows">
                    <div class="showtime-row">
                        <div class="form-group">
                            <label>Show date</label>
                            <input type="date" name="show_date[]">
                        </div>
                        <div class="form-group">
                            <label>Show time</label>
                            <input type="time" name="show_time[]">
                        </div>
                        <span></span>
                    </div>
                </div>

                <button type="button" class="add-showtime-btn" onclick="addShowtime()">+ Add another showtime</button>

                <div class="form-actions">
                    <button type="submit" class="btn btn-primary btn-lg">Add movie</button>
                    <a href="<%= ctx %>/AdminDashboardServlet" class="btn btn-ghost">Cancel</a>
                </div>
            </form>
        </section>
    </div>
</main>

<%@ include file="/WEB-INF/jspf/site-footer.jspf" %>
<script>
    function addShowtime() {
        const container = document.getElementById("showtimes-container");
        const div = document.createElement("div");
        div.classList.add("showtime-row");
        div.innerHTML =
            '<div class="form-group"><label>Show date</label>' +
            '<input type="date" name="show_date[]"></div>' +
            '<div class="form-group"><label>Show time</label>' +
            '<input type="time" name="show_time[]"></div>' +
            '<button type="button" class="btn btn-danger-soft btn-sm" onclick="this.closest(\'.showtime-row\').remove()">Remove</button>';
        container.appendChild(div);
    }
</script>
</body>
</html>
