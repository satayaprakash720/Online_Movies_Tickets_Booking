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

    String errorMessage = Validation.trim((String) request.getAttribute("errorMessage"));
    String csrfToken = Csrf.token(request.getSession());
    String ctx = request.getContextPath();
    String fallbackPoster = "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='300' height='450'%3E%3Crect width='300' height='450' fill='%230d1120'/%3E%3Ctext x='150' y='232' fill='%23909bb4' font-family='Arial' font-size='20' text-anchor='middle'%3ENo poster%3C/text%3E%3C/svg%3E";
    String posterUrl = Validation.escapeHtml(movie.getPosterUrl() != null && !movie.getPosterUrl().trim().isEmpty()
            ? movie.getPosterUrl() : fallbackPoster);
    request.setAttribute("activeNav", "movies");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Book tickets — <%= Validation.escapeHtml(movie.getTitle()) %> — Cinema</title>
    <%@ include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<%@ include file="/WEB-INF/jspf/site-header.jspf" %>

<main id="main" class="container page-pad">
    <a href="<%= ctx %>/movieDetails.jsp?id=<%= movie.getId() %>" class="back-link">← Back to movie details</a>

    <% if (errorMessage != null && !errorMessage.isEmpty()) { %>
        <div class="alert alert-error" role="alert"><%= Validation.escapeHtml(errorMessage) %></div>
    <% } %>

    <section class="card booking-banner">
        <img src="<%= posterUrl %>" alt="<%= Validation.escapeHtml(movie.getTitle()) %> poster"
             data-fallback="<%= fallbackPoster %>" onerror="this.onerror=null;this.src=this.getAttribute('data-fallback');">
        <div>
            <span class="eyebrow">Book tickets</span>
            <h1><%= Validation.escapeHtml(movie.getTitle()) %></h1>
            <div class="meta-chips">
                <span class="chip"><%= Validation.escapeHtml(movie.getGenre() != null && !movie.getGenre().trim().isEmpty() ? movie.getGenre() : "Movie") %></span>
                <% if (movie.getDuration() != null && !movie.getDuration().trim().isEmpty()) { %>
                    <span class="chip"><%= Validation.escapeHtml(movie.getDuration()) %></span>
                <% } %>
            </div>
            <p class="muted" style="margin-top:10px;">Choose a show date &amp; time, then pick your seats. Seat prices are calculated on the server at payment.</p>
        </div>
    </section>

    <form id="bookingForm" action="<%= ctx %>/BookingController" method="post">
        <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
        <input type="hidden" name="action" value="preparePayment">
        <input type="hidden" name="movieId" value="<%= movie.getId() %>">
        <input type="hidden" name="theater" id="theaterInput" value="Main Hall">
        <input type="hidden" name="seats" id="selectedSeats" value="">

        <section class="card step-card">
            <div class="step-head">
                <span class="step-num" aria-hidden="true">1</span>
                <h2>Select show date &amp; time</h2>
            </div>
            <% if (showDates.isEmpty()) { %>
                <div class="alert alert-info" style="margin-bottom:0;">No showtimes are available for this movie right now. Please check back later.</div>
            <% } else { %>
                <div class="controls">
                    <div class="control">
                        <label for="showDate">Show date</label>
                        <select id="showDate" name="showDate" required>
                            <% for (String date : showDates) { %>
                                <option value="<%= Validation.escapeHtml(date) %>"><%= Validation.escapeHtml(date) %></option>
                            <% } %>
                        </select>
                    </div>
                    <div class="control">
                        <label for="showTime">Show time</label>
                        <select id="showTime" name="showTime" required disabled>
                            <option value="">Loading show times...</option>
                        </select>
                    </div>
                </div>
                <p class="hint">Show times and occupied seats are loaded live from the database.</p>
            <% } %>
        </section>

        <section class="card step-card">
            <div class="step-head">
                <span class="step-num" aria-hidden="true">2</span>
                <h2>Choose your seats</h2>
            </div>
            <div class="screen">SCREEN</div>
            <div class="seat-area">
                <div class="seat-rows" id="seatRows"></div>
            </div>
            <div class="legend">
                <span><i class="swatch free"></i> Available</span>
                <span><i class="swatch sel"></i> Selected</span>
                <span><i class="swatch occ"></i> Occupied</span>
                <span><i class="swatch couple"></i> Couple seat (pair)</span>
            </div>
            <div class="prices">
                <span class="price-chip">Rows A–C: 3,000 MMK</span>
                <span class="price-chip">Rows D–F: 4,000 MMK</span>
                <span class="price-chip">Rows G–I: 5,000 MMK</span>
                <span class="price-chip">Rows J–K (couple pair): 15,000 MMK</span>
            </div>
            <p class="hint">You can select up to 20 seats per booking. Couple seats are booked as a pair.</p>
        </section>

        <div class="summary-bar">
            <div class="picked">
                Selected seats: <strong id="selectedSeatsDisplay">None</strong>
                (<span id="selectedSeatsCount">0</span>)
                &nbsp;·&nbsp; Estimated total: <span class="total"><span id="totalPrice">0</span> MMK</span>
            </div>
            <button type="submit" class="submit-btn" id="submitBtn" disabled>Continue to payment</button>
        </div>
    </form>
</main>

<%@ include file="/WEB-INF/jspf/site-footer.jspf" %>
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
