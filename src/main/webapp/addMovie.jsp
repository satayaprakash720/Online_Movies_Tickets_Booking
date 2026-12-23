<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="util.Csrf, util.Validation" %>
<%
    String errorMessage = (String) request.getAttribute("errorMessage");
    String csrfToken = Csrf.token(request.getSession());
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add Movie</title>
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
        .add-container {
            width: 600px;
            max-width: 94%;
            margin: 40px auto;
            background: rgba(255, 255, 255, 0.9);
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 0 10px rgba(0,0,0,0.3);
        }
        h2 { text-align: center; margin-bottom: 25px; color: #333; }
        .error { background: #f8d7da; color: #721c24; padding: 10px; border-radius: 6px; margin-bottom: 15px; text-align: center; }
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
            transition: 0.3s ease;
        }
        input[type="submit"]:hover { background: #5a67d8; }
        .back-link { display: block; margin-top: 15px; text-align: center; text-decoration: none; color: #764ba2; font-weight: 600; }
        .back-link:hover { text-decoration: underline; }
        .add-showtime { margin-bottom: 15px; display: inline-block; cursor: pointer; color: #b38f00; font-weight: 600; }
        .showtime-group { margin-bottom: 10px; border: 1px solid #ccc; padding: 12px 8px 2px; border-radius: 6px; position: relative; }
        .remove-showtime { position: absolute; top: 5px; right: 5px; background-color: #dc3545; color: white; border: none; border-radius: 4px; padding: 2px 6px; cursor: pointer; font-size: 12px; }
        .grid-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 0 15px; }
    </style>
</head>
<body>
<div class="add-container">
    <h2>Add New Movie</h2>

    <% if (errorMessage != null && !errorMessage.trim().isEmpty()) { %>
        <div class="error"><%= Validation.escapeHtml(errorMessage) %></div>
    <% } %>

    <form action="AddMovieServlet" method="post">
        <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">

        <label for="title">Title *</label>
        <input type="text" id="title" name="title" maxlength="200" required>

        <div class="grid-2">
            <div>
                <label for="genre">Genre</label>
                <input type="text" id="genre" name="genre" maxlength="80">
            </div>
            <div>
                <label for="rating">Rating (0-10)</label>
                <input type="number" id="rating" name="rating" step="0.1" min="0" max="10">
            </div>
        </div>

        <label for="description">Description</label>
        <textarea id="description" name="description"></textarea>

        <label for="posterUrl">Poster URL / Path</label>
        <input type="text" id="posterUrl" name="posterUrl" maxlength="500" placeholder="poster/p7.jpg">

        <div class="grid-2">
            <div>
                <label for="duration">Duration</label>
                <input type="text" id="duration" name="duration" maxlength="40" placeholder="2h 10m">
            </div>
            <div>
                <label for="releaseDate">Release Date</label>
                <input type="text" id="releaseDate" name="releaseDate" maxlength="40" placeholder="2025-12-01">
            </div>
            <div>
                <label for="language">Language</label>
                <input type="text" id="language" name="language" maxlength="60">
            </div>
            <div>
                <label for="ageRating">Age Rating</label>
                <input type="text" id="ageRating" name="ageRating" maxlength="20" placeholder="PG-13">
            </div>
            <div>
                <label for="director">Director</label>
                <input type="text" id="director" name="director" maxlength="120">
            </div>
            <div>
                <label for="cast">Cast</label>
                <input type="text" id="cast" name="cast" maxlength="500">
            </div>
        </div>

        <h3>Showtimes</h3>
        <div id="showtimes-container">
            <div class="showtime-group">
                <label>Show Date:</label>
                <input type="date" name="show_date[]">
                <label>Show Time:</label>
                <input type="time" name="show_time[]">
            </div>
        </div>

        <span class="add-showtime" onclick="addShowtime()">+ Add another showtime</span>

        <input type="submit" value="Add Movie">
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
            '<button type="button" class="remove-showtime" onclick="this.parentElement.remove()">x</button>';
        container.appendChild(div);
    }
</script>
</body>
</html>
