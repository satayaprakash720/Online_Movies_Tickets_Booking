<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="java.util.List, java.util.Collections, model.Movie, util.Csrf, util.Validation" %>
<%
    // Served by BookTicketServlet (AuthFilter also protects this JSP).
    Movie movie = (Movie) request.getAttribute("movie");
    if (movie == null) {
        response.sendRedirect("Movies.jsp?error=Please+select+a+movie");
        return;
    }
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect("login.jsp?redirect=BookTicketServlet%3FmovieId%3D" + movie.getId());
        return;
    }

    @SuppressWarnings("unchecked")
    List<String> showDates = (List<String>) request.getAttribute("showDates");
    if (showDates == null) {
        showDates = Collections.emptyList();
    }

    String userName = (String) session.getAttribute("userName");
    String userAvatar = "";
    if (userName != null && !userName.trim().isEmpty()) {
        String[] nameParts = userName.trim().split("\\s+");
        if (nameParts.length >= 2) {
            userAvatar = nameParts[0].substring(0, 1) + nameParts[nameParts.length - 1].substring(0, 1);
        } else {
            userAvatar = userName.substring(0, Math.min(2, userName.length()));
        }
        userAvatar = userAvatar.toUpperCase();
    }

    String errorMessage = Validation.trim((String) request.getAttribute("errorMessage"));
    String csrfToken = Csrf.token(request.getSession());
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Book Ticket - <%= Validation.escapeHtml(movie.getTitle()) %></title>
    <style>
        * { box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            margin: 0;
            background: linear-gradient(135deg, #0f1624 0%, #1a273d 100%);
            color: #e8edf5;
            min-height: 100vh;
        }
        header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 1rem;
            flex-wrap: wrap;
            padding: 0.9rem 1.6rem;
            background: #0b111c;
            border-bottom: 2px solid #ffda00;
        }
        .logo { font-size: 1.5rem; font-weight: 800; color: #ffda00; letter-spacing: 1px; }
        nav ul { display: flex; gap: 1rem; align-items: center; list-style: none; margin: 0; padding: 0; flex-wrap: wrap; }
        nav a { color: #dde4ee; text-decoration: none; font-weight: 600; font-size: 0.92rem; }
        nav a:hover { color: #ffda00; }
        .user-avatar {
            display: inline-flex; align-items: center; justify-content: center;
            width: 38px; height: 38px; border-radius: 50%;
            background: #ffda00; color: #0f1624; font-weight: 800;
        }
        .container { max-width: 1080px; margin: 2rem auto; padding: 0 1rem 3rem; }
        .movie-banner {
            display: flex; gap: 1.25rem; align-items: center; flex-wrap: wrap;
            background: rgba(255, 255, 255, 0.06); border: 1px solid #2a3a4d;
            border-radius: 12px; padding: 1.25rem; margin-bottom: 1.5rem;
        }
        .movie-banner img {
            width: 110px; height: 160px; object-fit: cover; border-radius: 8px;
            border: 2px solid #2a3a4d; background: #1a273d;
        }
        .movie-banner h1 { margin: 0 0 0.4rem; color: #ffda00; font-size: 1.65rem; }
        .movie-banner p { margin: 0.2rem 0; color: #b9c4d4; }
        .step {
            background: rgba(255, 255, 255, 0.05); border: 1px solid #2a3a4d;
            border-radius: 12px; padding: 1.3rem; margin-bottom: 1.25rem;
        }
        .step h2 { margin: 0 0 1rem; font-size: 1.15rem; color: #ffda00; }
        .alert-error {
            background: rgba(220, 53, 69, 0.18); border: 1px solid #dc3545; color: #ff9ba5;
            border-radius: 8px; padding: 0.85rem 1rem; margin-bottom: 1rem; font-weight: 600;
        }
        .controls { display: flex; gap: 1.25rem; flex-wrap: wrap; }
        .control { flex: 1 1 240px; }
        .control label { display: block; margin-bottom: 0.4rem; font-weight: 600; color: #b9c4d4; font-size: 0.9rem; }
        select {
            width: 100%; padding: 0.7rem 0.8rem; border-radius: 8px;
            border: 1px solid #3a4a5f; background: #0f1624; color: #e8edf5; font-size: 0.98rem;
        }
        select:disabled { opacity: 0.55; }
        .hint { margin: 0.75rem 0 0; color: #8fa0b5; font-size: 0.88rem; }
        .screen {
            margin: 0 auto 1.4rem; max-width: 560px; text-align: center;
            padding: 0.5rem; border-radius: 50% 50% 4px 4px / 100% 100% 4px 4px;
            background: linear-gradient(180deg, rgba(255, 218, 0, 0.35), rgba(255, 218, 0, 0.05));
            color: #ffda00; font-weight: 700; letter-spacing: 3px; font-size: 0.85rem;
        }
        .seat-area { overflow-x: auto; padding-bottom: 0.5rem; }
        .seat-rows { display: flex; flex-direction: column; gap: 0.55rem; min-width: 560px; }
        .seat-row { display: flex; align-items: center; justify-content: center; gap: 0.45rem; }
        .row-label { width: 26px; color: #8fa0b5; font-weight: 700; text-align: center; font-size: 0.85rem; }
        .seat {
            width: 38px; height: 34px; border-radius: 7px 7px 3px 3px;
            border: 1px solid #3a4a5f; background: #223247; color: #d8e2ef;
            font-size: 0.74rem; font-weight: 600; cursor: pointer; transition: 0.15s;
        }
        .seat:hover:not(:disabled) { background: #2f4663; transform: translateY(-2px); }
        .seat.selected { background: #16c79c; border-color: #16c79c; color: #06231b; }
        .seat.occupied { background: #4a1f26; border-color: #6b2a34; color: #8c6a70; cursor: not-allowed; text-decoration: line-through; }
        .seat:disabled { cursor: not-allowed; opacity: 0.7; }
        .seat.couple { width: 72px; background: #3a2a44; border-color: #5a3f6b; }
        .seat.couple.selected { background: #b06ef0; border-color: #b06ef0; color: #1d0c2e; }
        .seat.couple.occupied { background: #4a1f26; border-color: #6b2a34; }
        .legend { display: flex; justify-content: center; gap: 1.2rem; flex-wrap: wrap; margin-top: 1.1rem; font-size: 0.82rem; color: #b9c4d4; }
        .legend span { display: inline-flex; align-items: center; gap: 0.4rem; }
        .swatch { width: 18px; height: 14px; border-radius: 3px; display: inline-block; border: 1px solid #3a4a5f; }
        .swatch.free { background: #223247; }
        .swatch.sel { background: #16c79c; }
        .swatch.occ { background: #4a1f26; }
        .swatch.couple { background: #3a2a44; border-color: #5a3f6b; }
        .prices { display: flex; gap: 0.6rem; flex-wrap: wrap; margin-top: 1rem; justify-content: center; }
        .price-chip { background: #18263a; border: 1px solid #2a3a4d; border-radius: 999px; padding: 0.3rem 0.75rem; font-size: 0.8rem; color: #b9c4d4; }
        .summary-bar {
            display: flex; justify-content: space-between; align-items: center; gap: 1rem;
            flex-wrap: wrap; background: #0b111c; border: 1px solid #2a3a4d;
            border-radius: 12px; padding: 1.1rem 1.3rem;
        }
        .summary-bar .picked { font-size: 0.95rem; color: #b9c4d4; }
        .summary-bar .picked strong { color: #ffda00; }
        .summary-bar .total { font-size: 1.25rem; font-weight: 800; color: #16c79c; }
        .submit-btn {
            padding: 0.85rem 1.6rem; background: #ffda00; color: #0f1624;
            border: none; border-radius: 8px; font-size: 1rem; font-weight: 800; cursor: pointer;
            transition: 0.2s;
        }
        .submit-btn:hover:not(:disabled) { background: #ffe44d; transform: translateY(-2px); }
        .submit-btn:disabled { opacity: 0.45; cursor: not-allowed; }
        .empty { text-align: center; color: #ff9ba5; padding: 0.6rem 0; }
    </style>
</head>
<body>
<header>
    <div class="logo">Cinema</div>
    <nav>
        <ul>
            <li><a href="<%= ctx %>/index.jsp">Home</a></li>
            <li><a href="<%= ctx %>/Movies.jsp">Movies</a></li>
            <li><a href="<%= ctx %>/BookingController?action=viewBookings">My Bookings</a></li>
            <li><span class="user-avatar" title="<%= Validation.escapeHtml(userName != null ? userName : "User") %>"><%= Validation.escapeHtml(userAvatar) %></span></li>
            <li><form action="<%= ctx %>/logout" method="post" style="margin:0;"><input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>"><button type="submit" style="background:none;border:none;color:#dde4ee;font:inherit;font-weight:600;font-size:0.92rem;cursor:pointer;padding:0;">Logout</button></form></li>
        </ul>
    </nav>
</header>

<div class="container">
    <% if (errorMessage != null && !errorMessage.isEmpty()) { %>
        <div class="alert-error"><%= Validation.escapeHtml(errorMessage) %></div>
    <% } %>

    <div class="movie-banner">
        <img src="<%= Validation.escapeHtml(movie.getPosterUrl() != null && !movie.getPosterUrl().trim().isEmpty()
                ? movie.getPosterUrl()
                : "https://via.placeholder.com/220x320/1a273d/ffffff?text=No+Image") %>"
             alt="<%= Validation.escapeHtml(movie.getTitle()) %>"
             onerror="this.onerror=null;this.src='https://via.placeholder.com/220x320/1a273d/ffffff?text=No+Image';">
        <div>
            <h1><%= Validation.escapeHtml(movie.getTitle()) %></h1>
            <p><%= Validation.escapeHtml(movie.getGenre() != null ? movie.getGenre() : "Movie") %>
                <% if (movie.getDuration() != null && !movie.getDuration().trim().isEmpty()) { %>
                    &middot; <%= Validation.escapeHtml(movie.getDuration()) %>
                <% } %>
            </p>
            <p>Choose a show date &amp; time, then pick your seats. Seat prices are calculated on the server at payment.</p>
        </div>
    </div>

    <form id="bookingForm" action="<%= ctx %>/BookingController" method="post">
        <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
        <input type="hidden" name="action" value="preparePayment">
        <input type="hidden" name="movieId" value="<%= movie.getId() %>">
        <input type="hidden" name="theater" id="theaterInput" value="Main Hall">
        <input type="hidden" name="seats" id="selectedSeats" value="">

        <div class="step">
            <h2>1. Select Show Date &amp; Time</h2>
            <% if (showDates.isEmpty()) { %>
                <div class="empty">No showtimes are available for this movie right now. Please check back later.</div>
            <% } else { %>
                <div class="controls">
                    <div class="control">
                        <label for="showDate">Show Date</label>
                        <select id="showDate" name="showDate" required>
                            <% for (String date : showDates) { %>
                                <option value="<%= Validation.escapeHtml(date) %>"><%= Validation.escapeHtml(date) %></option>
                            <% } %>
                        </select>
                    </div>
                    <div class="control">
                        <label for="showTime">Show Time</label>
                        <select id="showTime" name="showTime" required disabled>
                            <option value="">Loading show times...</option>
                        </select>
                    </div>
                </div>
                <p class="hint">Show times and occupied seats are loaded live from the database.</p>
            <% } %>
        </div>

        <div class="step">
            <h2>2. Choose Your Seats</h2>
            <div class="screen">SCREEN</div>
            <div class="seat-area">
                <div class="seat-rows" id="seatRows"></div>
            </div>
            <div class="legend">
                <span><i class="swatch free"></i> Available</span>
                <span><i class="swatch sel"></i> Selected</span>
                <span><i class="swatch occ"></i> Occupied</span>
                <span><i class="swatch couple"></i> Couple Seat (pair)</span>
            </div>
            <div class="prices">
                <span class="price-chip">Rows A&ndash;C: 3,000 MMK</span>
                <span class="price-chip">Rows D&ndash;F: 4,000 MMK</span>
                <span class="price-chip">Rows G&ndash;I: 5,000 MMK</span>
                <span class="price-chip">Rows J&ndash;K (couple pair): 15,000 MMK</span>
            </div>
            <p class="hint">You can select up to 20 seats per booking. Couple seats are booked as a pair.</p>
        </div>

        <div class="summary-bar">
            <div class="picked">
                Selected seats: <strong id="selectedSeatsDisplay">None</strong>
                (<span id="selectedSeatsCount">0</span>)
                &nbsp;|&nbsp; Estimated total: <span id="totalPrice">0</span> MMK
            </div>
            <button type="submit" class="submit-btn" id="submitBtn" disabled>Continue to Payment</button>
        </div>
    </form>
</div>

<script>
(function () {
    var ctx = '<%= ctx %>';
    var movieId = <%= movie.getId() %>;
    var theater = 'Main Hall';
    var maxSeats = 20;
    var selectedSeats = [];      // ordered list of seat labels
    var occupiedSeats = [];      // labels occupied for the selected show
    var showTimesLoaded = false;

    var dateSelect = document.getElementById('showDate');
    var timeSelect = document.getElementById('showTime');
    var seatRows = document.getElementById('seatRows');
    var seatsInput = document.getElementById('selectedSeats');
    var seatsDisplay = document.getElementById('selectedSeatsDisplay');
    var seatsCount = document.getElementById('selectedSeatsCount');
    var totalDisplay = document.getElementById('totalPrice');
    var submitBtn = document.getElementById('submitBtn');
    var form = document.getElementById('bookingForm');

    var ROWS_REGULAR = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I'];
    var ROWS_COUPLE = ['J', 'K'];

    function priceFor(label) {
        var row = label.charAt(0);
        if (row >= 'A' && row <= 'C') return 3000;
        if (row >= 'D' && row <= 'F') return 4000;
        if (row >= 'G' && row <= 'I') return 5000;
        return 15000;
    }

    function totalPrice() {
        return selectedSeats.reduce(function (sum, seat) { return sum + priceFor(seat); }, 0);
    }

    function isOccupied(label) {
        return occupiedSeats.indexOf(label) !== -1;
    }

    function buildSeatMap() {
        seatRows.innerHTML = '';

        function addRow(label, seats) {
            var row = document.createElement('div');
            row.className = 'seat-row';
            var rowLabel = document.createElement('span');
            rowLabel.className = 'row-label';
            rowLabel.textContent = label;
            row.appendChild(rowLabel);
            seats.forEach(function (seat) {
                var btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'seat' + (seat.couple ? ' couple' : '');
                btn.textContent = seat.label;
                btn.dataset.seat = seat.label;
                btn.title = seat.label + ' - ' + priceFor(seat.label).toLocaleString() + ' MMK';
                if (isOccupied(seat.label)) {
                    btn.classList.add('occupied');
                    btn.disabled = true;
                }
                if (selectedSeats.indexOf(seat.label) !== -1) {
                    btn.classList.add('selected');
                }
                btn.addEventListener('click', function () { toggleSeat(seat.label); });
                row.appendChild(btn);
            });
            seatRows.appendChild(row);
        }

        ROWS_REGULAR.forEach(function (row) {
            var seats = [];
            for (var n = 1; n <= 10; n++) {
                seats.push({ label: row + n, couple: false });
            }
            addRow(row, seats);
        });

        ROWS_COUPLE.forEach(function (row) {
            var seats = [];
            for (var n = 1; n <= 9; n += 2) {
                seats.push({ label: row + n + '-' + (n + 1), couple: true });
            }
            addRow(row, seats);
        });
    }

    function toggleSeat(label) {
        if (isOccupied(label)) return;
        var idx = selectedSeats.indexOf(label);
        if (idx !== -1) {
            selectedSeats.splice(idx, 1);
        } else {
            if (selectedSeats.length >= maxSeats) {
                alert('You can select at most ' + maxSeats + ' seats per booking.');
                return;
            }
            selectedSeats.push(label);
        }
        updateSelectionUI();
    }

    function updateSelectionUI() {
        var buttons = seatRows.querySelectorAll('.seat');
        for (var i = 0; i < buttons.length; i++) {
            var b = buttons[i];
            if (b.dataset.seat && selectedSeats.indexOf(b.dataset.seat) !== -1) {
                b.classList.add('selected');
            } else {
                b.classList.remove('selected');
            }
        }
        seatsInput.value = selectedSeats.join(', ');
        seatsDisplay.textContent = selectedSeats.length ? selectedSeats.join(', ') : 'None';
        seatsCount.textContent = String(selectedSeats.length);
        totalDisplay.textContent = totalPrice().toLocaleString();
        submitBtn.disabled = !(selectedSeats.length > 0 && showTimesLoaded
            && timeSelect && timeSelect.value && dateSelect && dateSelect.value);
    }

    function loadShowTimes() {
        if (!dateSelect) return;
        var date = dateSelect.value;
        occupiedSeats = [];
        selectedSeats = [];
        showTimesLoaded = false;
        buildSeatMap();
        updateSelectionUI();

        if (!date) return;
        timeSelect.disabled = true;
        timeSelect.innerHTML = '<option value="">Loading show times...</option>';

        fetch(ctx + '/BookingController?action=getShowTimes&movieId=' + encodeURIComponent(movieId)
                + '&showDate=' + encodeURIComponent(date), { credentials: 'same-origin' })
            .then(function (res) { return res.json(); })
            .then(function (data) {
                if (!data || !data.success) {
                    throw new Error((data && data.message) || 'Unable to load show times.');
                }
                var times = data.showTimes || [];
                timeSelect.innerHTML = '';
                if (times.length === 0) {
                    timeSelect.innerHTML = '<option value="">No show times available</option>';
                    timeSelect.disabled = true;
                    return;
                }
                times.forEach(function (t) {
                    var opt = document.createElement('option');
                    opt.value = t;
                    opt.textContent = t;
                    timeSelect.appendChild(opt);
                });
                timeSelect.disabled = false;
                loadOccupiedSeats();
            })
            .catch(function (err) {
                timeSelect.innerHTML = '<option value="">Failed to load show times</option>';
                timeSelect.disabled = true;
                alert(err.message || 'Unable to load show times.');
            });
    }

    function loadOccupiedSeats() {
        var date = dateSelect ? dateSelect.value : '';
        var time = timeSelect ? timeSelect.value : '';
        if (!date || !time) return;

        occupiedSeats = [];
        selectedSeats = [];
        showTimesLoaded = false;
        buildSeatMap();
        updateSelectionUI();
        seatRows.style.opacity = '0.5';

        fetch(ctx + '/BookingController?action=getOccupiedSeats&movieId=' + encodeURIComponent(movieId)
                + '&showDate=' + encodeURIComponent(date)
                + '&showTime=' + encodeURIComponent(time)
                + '&theater=' + encodeURIComponent(theater), { credentials: 'same-origin' })
            .then(function (res) { return res.json(); })
            .then(function (data) {
                if (!data || !data.success) {
                    throw new Error((data && data.message) || 'Unable to load seats.');
                }
                occupiedSeats = (data.occupiedSeats || []).map(function (s) {
                    return String(s).toUpperCase();
                });
                showTimesLoaded = true;
                buildSeatMap();
                updateSelectionUI();
            })
            .catch(function (err) {
                showTimesLoaded = false;
                alert(err.message || 'Unable to load occupied seats. Please try again.');
                updateSelectionUI();
            })
            .finally(function () {
                seatRows.style.opacity = '1';
            });
    }

    if (dateSelect) {
        dateSelect.addEventListener('change', loadShowTimes);
    }
    if (timeSelect) {
        timeSelect.addEventListener('change', loadOccupiedSeats);
    }

    form.addEventListener('submit', function (e) {
        if (!dateSelect || !dateSelect.value) {
            e.preventDefault();
            alert('Please select a show date.');
            return;
        }
        if (!timeSelect || !timeSelect.value) {
            e.preventDefault();
            alert('Please select a show time.');
            return;
        }
        if (!showTimesLoaded) {
            e.preventDefault();
            alert('Please wait while seats are loading.');
            return;
        }
        if (selectedSeats.length === 0) {
            e.preventDefault();
            alert('Please select at least one seat.');
            return;
        }
        if (selectedSeats.length > maxSeats) {
            e.preventDefault();
            alert('You can select at most ' + maxSeats + ' seats per booking.');
            return;
        }
        // Keep the server-facing value free of extra spaces: "A1,D2,J3-4"
        seatsInput.value = selectedSeats.join(',');
    });

    buildSeatMap();
    updateSelectionUI();
    if (dateSelect) {
        loadShowTimes();
    }
})();
</script>
</body>
</html>
