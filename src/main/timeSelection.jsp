<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String movieId = request.getParameter("movieId");
    String movieTitle = request.getParameter("movieTitle");
    
    // Sample data - in real app, fetch from database
    String[] availableDates = {"2024-03-15", "2024-03-16", "2024-03-17", "2024-03-18"};
    String[] availableTimes = {"10:00 AM", "1:30 PM", "4:00 PM", "7:00 PM", "9:30 PM"};
    String[] theaters = {"Junction Square", "Myanmar Plaza", "City Mall", "Star City"};
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Select Time - Cinema Myanmar</title>
    <style>
        @import url("https://fonts.googleapis.com/css2?family=Montserrat:wght@400;700&display=swap");
        
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }
        
        body {
            font-family: "Montserrat", sans-serif;
            background: linear-gradient(135deg, #0a1f2f, #00111f);
            color: #e0e6f0;
            min-height: 100vh;
            padding: 80px 20px 20px;
        }
        
        .container {
            max-width: 800px;
            margin: 0 auto;
            background: #112233;
            border-radius: 16px;
            padding: 2rem;
            box-shadow: 0 0 30px #02e296aa;
        }
        
        h1 {
            color: #02e296;
            text-align: center;
            margin-bottom: 2rem;
            text-shadow: 0 0 8px #02e296aa;
        }
        
        .movie-info {
            background: #0d1a2a;
            padding: 1.5rem;
            border-radius: 12px;
            margin-bottom: 2rem;
            text-align: center;
        }
        
        .selection-section {
            margin-bottom: 2rem;
        }
        
        .section-title {
            color: #ffda00;
            margin-bottom: 1rem;
            font-size: 1.2rem;
        }
        
        .date-grid, .time-grid, .theater-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
            gap: 1rem;
            margin-bottom: 1rem;
        }
        
        .date-btn, .time-btn, .theater-btn {
            background: #0d1a2a;
            border: 2px solid #02e296;
            color: #e0e6f0;
            padding: 1rem;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s ease;
            text-align: center;
        }
        
        .date-btn:hover, .time-btn:hover, .theater-btn:hover {
            background: #02e296;
            color: #0d1a2a;
            transform: scale(1.05);
        }
        
        .date-btn.selected, .time-btn.selected, .theater-btn.selected {
            background: #02e296;
            color: #0d1a2a;
            font-weight: bold;
        }
        
        .next-btn {
            background: linear-gradient(90deg, #02e296, #00f0c0);
            color: #0d111e;
            border: none;
            padding: 1rem 2rem;
            border-radius: 12px;
            font-size: 1.2rem;
            font-weight: bold;
            cursor: pointer;
            width: 100%;
            margin-top: 2rem;
            transition: all 0.3s ease;
        }
        
        .next-btn:hover {
            background: linear-gradient(90deg, #00f0c0, #02e296);
            transform: scale(1.02);
        }
        
        .next-btn:disabled {
            background: #555;
            cursor: not-allowed;
            transform: none;
        }
        
        .error {
            color: #ff4c4c;
            text-align: center;
            margin-top: 1rem;
            font-weight: bold;
        }
        
        .selection-summary {
            background: #0d1a2a;
            padding: 1rem;
            border-radius: 8px;
            margin-top: 1rem;
            border-left: 4px solid #02e296;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>Select Show Time</h1>
        
        <div class="movie-info">
            <h2>Movie: <%= movieTitle != null ? movieTitle : "Movie " + movieId %></h2>
            <p>Please select date, time and theater</p>
        </div>
        
        <form id="timeForm" action="seatSelection.jsp" method="get">
            <input type="hidden" name="movieId" value="<%= movieId %>">
            <input type="hidden" name="movieTitle" value="<%= movieTitle != null ? movieTitle : "" %>">
            <input type="hidden" name="selectedDate" id="selectedDate">
            <input type="hidden" name="selectedTime" id="selectedTime">
            <input type="hidden" name="selectedTheater" id="selectedTheater">
            
            <!-- Date Selection -->
            <div class="selection-section">
                <h3 class="section-title">Select Date</h3>
                <div class="date-grid">
                    <% for(String date : availableDates) { %>
                        <div class="date-btn" data-date="<%= date %>">
                            <%= new java.text.SimpleDateFormat("EEE, MMM d").format(
                                new java.text.SimpleDateFormat("yyyy-MM-dd").parse(date)) %>
                        </div>
                    <% } %>
                </div>
            </div>
            
            <!-- Time Selection -->
            <div class="selection-section">
                <h3 class="section-title">Select Time</h3>
                <div class="time-grid">
                    <% for(String time : availableTimes) { %>
                        <div class="time-btn" data-time="<%= time %>"><%= time %></div>
                    <% } %>
                </div>
            </div>
            
            <!-- Theater Selection -->
            <div class="selection-section">
                <h3 class="section-title">Select Theater</h3>
                <div class="theater-grid">
                    <% for(String theater : theaters) { %>
                        <div class="theater-btn" data-theater="<%= theater %>"><%= theater %></div>
                    <% } %>
                </div>
            </div>
            
            <!-- Selection Summary -->
            <div id="selectionSummary" class="selection-summary" style="display: none;">
                <h4>Your Selection:</h4>
                <p id="summaryText"></p>
            </div>
            
            <div class="error" id="errorMessage"></div>
            
            <button type="submit" class="next-btn" id="nextBtn" disabled>Select Seats</button>
        </form>
    </div>

    <script>
        // Selection variables
        let selectedDate = null;
        let selectedTime = null;
        let selectedTheater = null;
        
        // DOM elements
        const dateBtns = document.querySelectorAll('.date-btn');
        const timeBtns = document.querySelectorAll('.time-btn');
        const theaterBtns = document.querySelectorAll('.theater-btn');
        const nextBtn = document.getElementById('nextBtn');
        const errorMessage = document.getElementById('errorMessage');
        const selectionSummary = document.getElementById('selectionSummary');
        const summaryText = document.getElementById('summaryText');
        
        // Date selection
        dateBtns.forEach(btn => {
            btn.addEventListener('click', function() {
                dateBtns.forEach(b => b.classList.remove('selected'));
                this.classList.add('selected');
                selectedDate = this.getAttribute('data-date');
                document.getElementById('selectedDate').value = selectedDate;
                checkSelections();
            });
        });
        
        // Time selection
        timeBtns.forEach(btn => {
            btn.addEventListener('click', function() {
                timeBtns.forEach(b => b.classList.remove('selected'));
                this.classList.add('selected');
                selectedTime = this.getAttribute('data-time');
                document.getElementById('selectedTime').value = selectedTime;
                checkSelections();
            });
        });
        
        // Theater selection
        theaterBtns.forEach(btn => {
            btn.addEventListener('click', function() {
                theaterBtns.forEach(b => b.classList.remove('selected'));
                this.classList.add('selected');
                selectedTheater = this.getAttribute('data-theater');
                document.getElementById('selectedTheater').value = selectedTheater;
                checkSelections();
            });
        });
        
        // Check if all selections are made
        function checkSelections() {
            if (selectedDate && selectedTime && selectedTheater) {
                nextBtn.disabled = false;
                errorMessage.textContent = '';
                
                // Update selection summary
                summaryText.textContent = `${selectedDate} at ${selectedTime} - ${selectedTheater}`;
                selectionSummary.style.display = 'block';
            } else {
                nextBtn.disabled = true;
                selectionSummary.style.display = 'none';
            }
        }
        
        // Form submission validation
        document.getElementById('timeForm').addEventListener('submit', function(e) {
            if (!selectedDate || !selectedTime || !selectedTheater) {
                e.preventDefault();
                errorMessage.textContent = 'Please select date, time and theater before proceeding.';
            }
        });
    </script>
</body>
</html>