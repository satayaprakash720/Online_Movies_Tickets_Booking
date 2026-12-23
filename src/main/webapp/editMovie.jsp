<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="model.Movie, model.Showtime, java.util.List, java.util.Collections, util.Csrf, util.Validation" %>
<%
    Movie m = (Movie) request.getAttribute("movie");
    if (m == null) {
        int id = Validation.parseInt(request.getParameter("id"), -1);
        response.sendRedirect(id > 0 ? "EditMovieServlet?id=" + id : "AdminDashboardServlet");
        return;
    }
    @SuppressWarnings("unchecked")
    List<Showtime> showtimes = (List<Showtime>) request.getAttribute("showtimes");
    if (showtimes == null) showtimes = Collections.emptyList();
    String csrfToken = Csrf.token(request.getSession());
    String ctx = request.getContextPath();
    request.setAttribute("activeNav", "");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Edit <%= Validation.escapeHtml(m.getTitle()) %> — Cinema admin</title>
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
                <h1>Edit movie</h1>
                <p>Update the details for <strong><%= Validation.escapeHtml(m.getTitle()) %></strong> or manage its showtimes.</p>
            </div>

            <form action="<%= ctx %>/EditMovieServlet" method="post">
                <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
                <input type="hidden" name="id" value="<%= m.getId() %>">

                <div class="form-group">
                    <label for="title">Title *</label>
                    <input type="text" id="title" name="title" maxlength="200" value="<%= Validation.escapeHtml(m.getTitle()) %>" required>
                </div>

                <div class="form-grid-2">
                    <div class="form-group">
                        <label for="genre">Genre</label>
                        <input type="text" id="genre" name="genre" maxlength="80" value="<%= Validation.escapeHtml(m.getGenre()) %>">
                    </div>
                    <div class="form-group">
                        <label for="rating">Rating (0–10)</label>
                        <input type="number" id="rating" name="rating" step="0.1" min="0" max="10" value="<%= m.getRating() != null ? m.getRating() : "" %>">
                    </div>
                </div>

                <div class="form-group">
                    <label for="description">Description</label>
                    <textarea id="description" name="description"><%= Validation.escapeHtml(m.getDescription()) %></textarea>
                </div>

                <div class="form-group">
                    <label for="posterUrl">Poster URL / Path</label>
                    <input type="text" id="posterUrl" name="posterUrl" maxlength="500" value="<%= Validation.escapeHtml(m.getPosterUrl()) %>">
                    <span class="form-hint">Use a file from the <code>poster/</code> folder or a full image URL.</span>
                </div>

                <div class="form-section-title">Movie details</div>
                <div class="form-grid-2">
                    <div class="form-group">
                        <label for="duration">Duration</label>
                        <input type="text" id="duration" name="duration" maxlength="40" value="<%= Validation.escapeHtml(m.getDuration()) %>">
                    </div>
                    <div class="form-group">
                        <label for="releaseDate">Release date</label>
                        <input type="text" id="releaseDate" name="releaseDate" maxlength="40" value="<%= Validation.escapeHtml(m.getReleaseDate()) %>">
                    </div>
                    <div class="form-group">
                        <label for="language">Language</label>
                        <input type="text" id="language" name="language" maxlength="60" value="<%= Validation.escapeHtml(m.getLanguage()) %>">
                    </div>
                    <div class="form-group">
                        <label for="ageRating">Age rating</label>
                        <input type="text" id="ageRating" name="ageRating" maxlength="20" value="<%= Validation.escapeHtml(m.getAgeRating()) %>">
                    </div>
                    <div class="form-group">
                        <label for="director">Director</label>
                        <input type="text" id="director" name="director" maxlength="120" value="<%= Validation.escapeHtml(m.getDirector()) %>">
                    </div>
                    <div class="form-group">
                        <label for="cast">Cast</label>
                        <input type="text" id="cast" name="cast" maxlength="500" value="<%= Validation.escapeHtml(m.getCast()) %>">
                    </div>
                </div>

                <div class="form-section-title">Existing showtimes</div>
                <% if (!showtimes.isEmpty()) {
                    for (Showtime st : showtimes) { %>
                        <div class="showtime-item">
                            <span>
                                <strong><%= Validation.escapeHtml(String.valueOf(st.getShowDate())) %></strong>
                                at <%= Validation.escapeHtml(Validation.toDisplayTime(String.valueOf(st.getShowTime()))) %>
                                <span class="muted">— <%= Validation.escapeHtml(st.getTheater() != null ? st.getTheater() : "Main Hall") %></span>
                            </span>
                            <form action="<%= ctx %>/DeleteShowtimeServlet" method="post" onsubmit="return confirm('Delete this showtime?');">
                                <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
                                <input type="hidden" name="id" value="<%= st.getId() %>">
                                <input type="hidden" name="movieId" value="<%= m.getId() %>">
                                <button type="submit" class="btn btn-danger-soft btn-sm">Delete</button>
                            </form>
                        </div>
                <%  }
                   } else { %>
                    <p class="muted" style="margin-top:0;">No showtimes yet. Add one below.</p>
                <% } %>

                <div class="form-section-title">Add new showtimes</div>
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
                    <button type="submit" class="btn btn-primary btn-lg">Update movie</button>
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
