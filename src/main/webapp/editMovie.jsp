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
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Movie</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-image: url('poster/main1.jpeg');
            background-size: cover;
            background-position: center;
            background-repeat: no-repeat;
            margin: 0;
            padding: 0;
        }
        .edit-container {
            width: 650px;
            max-width: 94%;
            margin: 40px auto;
            background: rgba(255, 255, 255, 0.92);
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 0 10px rgba(0,0,0,0.2);
        }
        h2 { text-align: center; margin-bottom: 25px; color: #333; }
        form label { display: block; margin-bottom: 6px; font-weight: 600; color: #555; }
        form input[type="text"], form input[type="number"], form textarea,
        form input[type="date"], form input[type="time"] {
            width: 100%;
            box-sizing: border-box;
            padding: 10px 12px;
            margin-bottom: 15px;
            border-radius: 6px;
            border: 1px solid #ccc;
            font-size: 14px;
        }
        form textarea { resize: vertical; min-height: 80px; }
        input[type="submit"] {
            width: 100%;
            background: #667eea;
            color: #fff;
            padding: 12px;
            border: none;
            border-radius: 8px;
            font-size: 16px;
            cursor: pointer;
        }
        input[type="submit"]:hover { background: #5a67d8; }
        .back-link { display: block; margin-top: 15px; text-align: center; text-decoration: none; color: #764ba2; font-weight: 600; }
        .back-link:hover { text-decoration: underline; }
        .showtime-list { margin-bottom: 15px; }
        .showtime-item { padding: 8px 10px; background: #eee; border-radius: 6px; margin-bottom: 6px; display: flex; justify-content: space-between; align-items: center; gap: 10px; }
        .showtime-item form { display: inline; margin: 0; }
        .delete-btn { background-color: #dc3545; color: white; border: none; border-radius: 4px; padding: 4px 8px; cursor: pointer; font-size: 12px; }
        .add-showtime { margin-bottom: 15px; display: inline-block; cursor: pointer; color: #b38f00; font-weight: 600; }
        .grid-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 0 15px; }
    </style>
</head>
<body>
    <div class="edit-container">
        <h2>Edit Movie</h2>

        <form action="EditMovieServlet" method="post">
            <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
            <input type="hidden" name="id" value="<%= m.getId() %>">

            <label for="title">Title *</label>
            <input type="text" id="title" name="title" maxlength="200" value="<%= Validation.escapeHtml(m.getTitle()) %>" required>

            <div class="grid-2">
                <div>
                    <label for="genre">Genre</label>
                    <input type="text" id="genre" name="genre" maxlength="80" value="<%= Validation.escapeHtml(m.getGenre()) %>">
                </div>
                <div>
                    <label for="rating">Rating (0-10)</label>
                    <input type="number" id="rating" name="rating" step="0.1" min="0" max="10" value="<%= m.getRating() != null ? m.getRating() : "" %>">
                </div>
            </div>

            <label for="description">Description</label>
            <textarea id="description" name="description"><%= Validation.escapeHtml(m.getDescription()) %></textarea>

            <label for="posterUrl">Poster URL / Path</label>
            <input type="text" id="posterUrl" name="posterUrl" maxlength="500" value="<%= Validation.escapeHtml(m.getPosterUrl()) %>">

            <div class="grid-2">
                <div>
                    <label for="duration">Duration</label>
                    <input type="text" id="duration" name="duration" maxlength="40" value="<%= Validation.escapeHtml(m.getDuration()) %>">
                </div>
                <div>
                    <label for="releaseDate">Release Date</label>
                    <input type="text" id="releaseDate" name="releaseDate" maxlength="40" value="<%= Validation.escapeHtml(m.getReleaseDate()) %>">
                </div>
                <div>
                    <label for="language">Language</label>
                    <input type="text" id="language" name="language" maxlength="60" value="<%= Validation.escapeHtml(m.getLanguage()) %>">
                </div>
                <div>
                    <label for="ageRating">Age Rating</label>
                    <input type="text" id="ageRating" name="ageRating" maxlength="20" value="<%= Validation.escapeHtml(m.getAgeRating()) %>">
                </div>
                <div>
                    <label for="director">Director</label>
                    <input type="text" id="director" name="director" maxlength="120" value="<%= Validation.escapeHtml(m.getDirector()) %>">
                </div>
                <div>
                    <label for="cast">Cast</label>
                    <input type="text" id="cast" name="cast" maxlength="500" value="<%= Validation.escapeHtml(m.getCast()) %>">
                </div>
            </div>

            <h3>Existing Showtimes</h3>
            <div class="showtime-list">
                <% if (!showtimes.isEmpty()) {
                    for (Showtime st : showtimes) { %>
                        <div class="showtime-item">
                            <span>
                                <%= st.getShowDate() %> at <%= Validation.toDisplayTime(String.valueOf(st.getShowTime())) %>
                                &mdash; <%= Validation.escapeHtml(st.getTheater() != null ? st.getTheater() : "Main Hall") %>
                            </span>
                            <form action="DeleteShowtimeServlet" method="post" onsubmit="return confirm('Delete this showtime?');">
                                <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
                                <input type="hidden" name="id" value="<%= st.getId() %>">
                                <input type="hidden" name="movieId" value="<%= m.getId() %>">
                                <button type="submit" class="delete-btn">❌ Delete</button>
                            </form>
                        </div>
                <%  }
                   } else { %>
                    <p>No showtimes yet.</p>
                <% } %>
            </div>

            <h3>Add New Showtimes</h3>
            <div id="showtimes-container">
                <div class="showtime-group">
                    <label>Show Date:</label>
                    <input type="date" name="show_date[]">
                    <label>Show Time:</label>
                    <input type="time" name="show_time[]">
                </div>
            </div>
            <span class="add-showtime" onclick="addShowtime()">+ Add another showtime</span>

            <input type="submit" value="Update Movie">
        </form>

        <a class="back-link" href="AdminDashboardServlet">← Back to Dashboard</a>
    </div>

    <script>
        function addShowtime() {
            const container = document.getElementById("showtimes-container");
            const div = document.createElement("div");
            div.classList.add("showtime-group");
            div.innerHTML =
                '<label>Show Date:</label>' +
                '<input type="date" name="show_date[]">' +
                '<label>Show Time:</label>' +
                '<input type="time" name="show_time[]">' +
                '<button type="button" onclick="this.parentElement.remove()" style="float:right;background:red;color:white;border:none;border-radius:4px;padding:2px 6px;cursor:pointer;">x</button>';
            container.appendChild(div);
        }
    </script>
</body>
</html>
