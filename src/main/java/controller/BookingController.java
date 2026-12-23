package controller;

import com.google.gson.Gson;
import dao.BookingDAO;
import dao.BookingException;
import dao.ShowtimeDAO;
import dao.UserDAO;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Booking;
import model.Movie;
import model.User;
import util.Validation;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/BookingController")
public class BookingController extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final long PENDING_TTL_MS = 15 * 60 * 1000L;

    private final BookingDAO bookingDAO = new BookingDAO();
    private final ShowtimeDAO showtimeDAO = new ShowtimeDAO();
    private final Gson gson = new Gson();

    // ==================== GET ====================

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        String action = Validation.trim(request.getParameter("action"));

        if (user == null) {
            if (action != null && action.startsWith("get")) {
                writeJson(response, Map.of("success", false, "message", "Please sign in again."));
            } else {
                response.sendRedirect("login.jsp");
            }
            return;
        }

        try {
            if ("getShowTimes".equals(action)) {
                getShowTimes(request, response);
            } else if ("getOccupiedSeats".equals(action)) {
                getOccupiedSeats(request, response);
            } else if ("viewBookings".equals(action) || action == null || action.isEmpty()) {
                viewBookings(request, response, user);
            } else {
                response.sendRedirect("Movies.jsp");
            }
        } catch (Exception e) {
            e.printStackTrace();
            if (action != null && action.startsWith("get")) {
                writeJson(response, Map.of("success", false, "message", "Server error."));
            } else {
                response.sendRedirect("Movies.jsp?error=Something+went+wrong");
            }
        }
    }

    private void getShowTimes(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int movieId = Validation.parseInt(request.getParameter("movieId"), -1);
        String showDate = Validation.trim(request.getParameter("showDate"));
        if (movieId <= 0 || Validation.parseDate(showDate) == null) {
            writeJson(response, Map.of("success", false, "message", "Invalid movie or date."));
            return;
        }
        List<String> times = showtimeDAO.getShowTimesByMovieAndDate(movieId, showDate);
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("success", true);
        body.put("showTimes", times);
        writeJson(response, body);
    }

    private void getOccupiedSeats(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int movieId = Validation.parseInt(request.getParameter("movieId"), -1);
        String showDate = Validation.trim(request.getParameter("showDate"));
        String showTime = Validation.trim(request.getParameter("showTime"));
        String theater = Validation.trim(request.getParameter("theater"));
        if (movieId <= 0 || Validation.parseDate(showDate) == null
                || Validation.normalizeTime(showTime) == null) {
            writeJson(response, Map.of("success", false, "message", "Missing show details."));
            return;
        }
        List<String> seats = bookingDAO.getOccupiedSeats(movieId, showDate, showTime,
                Validation.isBlank(theater) ? "Main Hall" : theater);
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("success", true);
        body.put("occupiedSeats", seats);
        writeJson(response, body);
    }

    private void viewBookings(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        request.setAttribute("bookings", bookingDAO.getBookingsByUser(user.getId()));
        request.setAttribute("successMessage", Validation.trim(request.getParameter("success")));
        request.setAttribute("errorMessage", Validation.trim(request.getParameter("error")));
        request.getRequestDispatcher("myBookings.jsp").forward(request, response);
    }

    // ==================== POST ====================

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = currentUser(request);
        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = Validation.trim(request.getParameter("action"));
        if ("preparePayment".equals(action) || "bookTicket".equals(action)) {
            preparePayment(request, response, user);
        } else if ("processPayment".equals(action) || "confirmPayment".equals(action)) {
            processPayment(request, response, user);
        } else if ("cancelBooking".equals(action)) {
            cancelBooking(request, response, user);
        } else {
            response.sendRedirect("Movies.jsp");
        }
    }

    private void preparePayment(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        HttpSession session = request.getSession();

        int movieId = Validation.parseInt(request.getParameter("movieId"), -1);
        String showDate = Validation.trim(request.getParameter("showDate"));
        String showTime = Validation.trim(request.getParameter("showTime"));
        String theater = Validation.trim(request.getParameter("theater"));
        String seatText = Validation.trim(request.getParameter("seats"));

        String error = null;
        List<String> seats = null;
        Movie movie = movieId > 0 ? bookingDAO.getMovieById(movieId) : null;

        if (movie == null) {
            error = "Please select a valid movie.";
        } else if (Validation.parseDate(showDate) == null) {
            error = "Please select a show date.";
        } else if (Validation.normalizeTime(showTime) == null) {
            error = "Please select a show time.";
        } else {
            try {
                seats = Validation.parseSeats(seatText);
            } catch (IllegalArgumentException e) {
                error = e.getMessage();
            }
        }

        if (Validation.isBlank(theater)) {
            theater = "Main Hall";
        }

        if (error == null) {
            int showtimeId = showtimeDAO.getShowtimeId(movieId, showDate, showTime, theater);
            if (showtimeId < 0) {
                error = "That show is no longer available. Please pick another date or time.";
            } else {
                List<String> occupied = showtimeDAO.getOccupiedSeats(showtimeId);
                for (String seat : seats) {
                    if (occupied.contains(seat)) {
                        error = "Seat " + seat + " was just booked. Please choose another seat.";
                        break;
                    }
                }
            }
        }

        if (error != null) {
            request.setAttribute("errorMessage", error);
            request.setAttribute("movie", movie);
            request.setAttribute("showDates", movie == null ? List.of()
                    : showtimeDAO.getShowDatesByMovie(movie.getId()));
            request.getRequestDispatcher("bookTicket.jsp").forward(request, response);
            return;
        }

        Booking pending = new Booking();
        pending.setUserId(user.getId());
        pending.setMovieId(movieId);
        pending.setShowDate(showDate);
        pending.setShowTime(Validation.normalizeTime(showTime));
        pending.setTheater(theater);
        pending.setSeats(Validation.join(seats, ", "));
        pending.setTotalPrice(Validation.calculateSeatPrice(seats));
        pending.setStatus("pending");

        session.setAttribute("pendingBooking", pending);
        session.setAttribute("bookingMovie", movie);
        session.setAttribute("pendingBookingAt", System.currentTimeMillis());

        request.setAttribute("pendingBooking", pending);
        request.setAttribute("movie", movie);
        request.getRequestDispatcher("payment.jsp").forward(request, response);
    }

    private void processPayment(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        Booking pending = (Booking) session.getAttribute("pendingBooking");
        Movie movie = (Movie) session.getAttribute("bookingMovie");
        Object pendingAt = session.getAttribute("pendingBookingAt");

        if (pending == null || movie == null) {
            response.sendRedirect("Movies.jsp?error=Your+booking+session+expired");
            return;
        }
        if (pendingAt instanceof Long && System.currentTimeMillis() - (Long) pendingAt > PENDING_TTL_MS) {
            session.removeAttribute("pendingBooking");
            session.removeAttribute("bookingMovie");
            session.removeAttribute("pendingBookingAt");
            response.sendRedirect("Movies.jsp?error=Your+booking+session+expired");
            return;
        }
        if (pending.getUserId() != user.getId()) {
            response.sendRedirect("Movies.jsp?error=Invalid+booking+session");
            return;
        }

        String paymentMethod = Validation.trim(request.getParameter("paymentMethod"));
        String transactionId = Validation.trim(request.getParameter("transactionId"));
        if (Validation.isBlank(paymentMethod) || !Validation.isValidTransactionId(transactionId)) {
            request.setAttribute("errorMessage",
                    "Choose a payment method and enter a valid transaction ID (6-40 characters).");
            request.setAttribute("pendingBooking", pending);
            request.setAttribute("movie", movie);
            request.getRequestDispatcher("payment.jsp").forward(request, response);
            return;
        }

        pending.setPaymentMethod(paymentMethod);
        pending.setTransactionId(transactionId);

        try {
            bookingDAO.createBooking(pending);
            session.removeAttribute("pendingBooking");
            session.removeAttribute("bookingMovie");
            session.removeAttribute("pendingBookingAt");

            request.setAttribute("booking", pending);
            request.setAttribute("movie", movie);
            request.setAttribute("successMessage", "Payment confirmed. Enjoy your movie!");
            RequestDispatcher dispatcher = request.getRequestDispatcher("bookingConfirmation.jsp");
            dispatcher.forward(request, response);

        } catch (BookingException e) {
            request.setAttribute("errorMessage", e.getMessage());
            request.setAttribute("pendingBooking", pending);
            request.setAttribute("movie", movie);
            if (e.isSeatConflict()) {
                session.removeAttribute("pendingBooking");
                session.removeAttribute("bookingMovie");
                session.removeAttribute("pendingBookingAt");
                request.setAttribute("showDates", showtimeDAO.getShowDatesByMovie(movie.getId()));
                request.getRequestDispatcher("bookTicket.jsp").forward(request, response);
            } else {
                request.getRequestDispatcher("payment.jsp").forward(request, response);
            }
        }
    }

    private void cancelBooking(HttpServletRequest request, HttpServletResponse response, User user)
            throws IOException {
        int bookingId = Validation.parseInt(request.getParameter("bookingId"), -1);
        try {
            bookingDAO.cancelBooking(bookingId, user.getId());
            response.sendRedirect("BookingController?action=viewBookings&success=Booking+cancelled");
        } catch (BookingException e) {
            String message = e.getMessage() == null ? "Could not cancel the booking." : e.getMessage();
            response.sendRedirect("BookingController?action=viewBookings&error="
                    + java.net.URLEncoder.encode(message, java.nio.charset.StandardCharsets.UTF_8));
        }
    }

    // ==================== HELPERS ====================

    private User currentUser(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            return null;
        }
        Object cached = session.getAttribute("user");
        if (cached instanceof User) {
            return (User) cached;
        }
        Object id = session.getAttribute("userId");
        int userId = id instanceof Integer ? (Integer) id : Validation.parseInt(String.valueOf(id), -1);
        User user = new UserDAO().getById(userId);
        if (user != null) {
            session.setAttribute("user", user);
        }
        return user;
    }

    private void writeJson(HttpServletResponse response, Object body) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        try (PrintWriter out = response.getWriter()) {
            out.print(gson.toJson(body));
        }
    }
}
