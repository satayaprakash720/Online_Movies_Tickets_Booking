package util;

import java.sql.Time;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.regex.Pattern;

/** Input validation / normalisation helpers shared by servlets and DAOs. */
public final class Validation {

    private static final Pattern EMAIL =
            Pattern.compile("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");
    private static final Pattern PHONE =
            Pattern.compile("^[0-9+()\\-\\s]{6,30}$");
    private static final Pattern SEAT_SINGLE =
            Pattern.compile("^([A-I])(10|[1-9])$");
    private static final Pattern SEAT_COUPLE =
            Pattern.compile("^([JK])([1-9]|10)-([1-9]|10)$");
    private static final Pattern TRANSACTION =
            Pattern.compile("^[A-Za-z0-9._-]{6,40}$");
    private static final DateTimeFormatter DISPLAY_TIME =
            DateTimeFormatter.ofPattern("h:mm a", Locale.US);

    private Validation() {
    }

    public static String trim(String value) {
        return value == null ? null : value.trim();
    }

    public static boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }

    public static boolean isEmail(String value) {
        return value != null && EMAIL.matcher(value.trim()).matches();
    }

    public static boolean isPhone(String value) {
        return value == null || value.trim().isEmpty() || PHONE.matcher(value.trim()).matches();
    }

    public static int parseInt(String value, int fallback) {
        try {
            return Integer.parseInt(value.trim());
        } catch (Exception e) {
            return fallback;
        }
    }

    public static double parseDouble(String value, double fallback) {
        try {
            return Double.parseDouble(value.trim());
        } catch (Exception e) {
            return fallback;
        }
    }

    public static LocalDate parseDate(String value) {
        if (isBlank(value)) {
            return null;
        }
        try {
            return LocalDate.parse(value.trim());
        } catch (DateTimeParseException e) {
            return null;
        }
    }

    /** Accepts HH:mm, HH:mm:ss, h:mm AM/PM and returns HH:mm:ss (or null). */
    public static String normalizeTime(String value) {
        if (isBlank(value)) {
            return null;
        }
        String text = value.trim().toUpperCase(Locale.US);
        try {
            if (text.endsWith("AM") || text.endsWith("PM")) {
                LocalTime time = LocalTime.parse(text.replace(" ", ""),
                        DateTimeFormatter.ofPattern("h:mma", Locale.US));
                return time.format(DateTimeFormatter.ofPattern("HH:mm:ss"));
            }
            String[] parts = text.split(":");
            if (parts.length < 2 || parts.length > 3) {
                return null;
            }
            int hour = Integer.parseInt(parts[0]);
            int minute = Integer.parseInt(parts[1]);
            int second = parts.length == 3 ? Integer.parseInt(parts[2]) : 0;
            if (hour < 0 || hour > 23 || minute < 0 || minute > 59 || second < 0 || second > 59) {
                return null;
            }
            return String.format("%02d:%02d:%02d", hour, minute, second);
        } catch (Exception e) {
            return null;
        }
    }

    public static Time toSqlTime(String value) {
        String normalized = normalizeTime(value);
        return normalized == null ? null : Time.valueOf(normalized);
    }

    /** HH:mm:ss -> h:mm AM/PM for display. */
    public static String toDisplayTime(String value) {
        String normalized = normalizeTime(value);
        if (normalized == null) {
            return value;
        }
        return LocalTime.parse(normalized).format(DISPLAY_TIME);
    }

    public static boolean isValidTransactionId(String value) {
        return value != null && TRANSACTION.matcher(value.trim()).matches();
    }

    public static boolean isValidSeat(String seat) {
        if (seat == null) {
            return false;
        }
        String s = seat.trim().toUpperCase(Locale.US);
        if (SEAT_SINGLE.matcher(s).matches()) {
            return true;
        }
        java.util.regex.Matcher m = SEAT_COUPLE.matcher(s);
        if (m.matches()) {
            int first = Integer.parseInt(m.group(2));
            int second = Integer.parseInt(m.group(3));
            return first % 2 == 1 && second == first + 1;
        }
        return false;
    }

    /**
     * Parses "A1, A2, J3-4" into a de-duplicated list of upper-case seat labels.
     * Throws IllegalArgumentException for invalid input.
     */
    public static List<String> parseSeats(String rawSeats) {
        if (isBlank(rawSeats)) {
            throw new IllegalArgumentException("Please select at least one seat.");
        }
        Set<String> seats = new LinkedHashSet<>();
        for (String part : rawSeats.split(",")) {
            String seat = part.trim().toUpperCase(Locale.US).replace(" ", "");
            if (seat.isEmpty()) {
                continue;
            }
            if (!isValidSeat(seat)) {
                throw new IllegalArgumentException("Invalid seat: " + seat);
            }
            seats.add(seat);
        }
        if (seats.isEmpty()) {
            throw new IllegalArgumentException("Please select at least one seat.");
        }
        if (seats.size() > 20) {
            throw new IllegalArgumentException("You can book at most 20 seats at a time.");
        }
        return new ArrayList<>(seats);
    }

    public static int priceForSeat(String seat) {
        char row = seat.charAt(0);
        if (row >= 'A' && row <= 'C') {
            return 3000;
        }
        if (row >= 'D' && row <= 'F') {
            return 4000;
        }
        if (row >= 'G' && row <= 'I') {
            return 5000;
        }
        return 15000; // J / K couple seats
    }

    public static double calculateSeatPrice(List<String> seats) {
        int total = 0;
        for (String seat : seats) {
            total += priceForSeat(seat);
        }
        return total;
    }

    public static String join(List<String> values, String separator) {
        return values == null ? "" : String.join(separator, values);
    }

    public static String escapeHtml(String value) {
        if (value == null) {
            return "";
        }
        StringBuilder out = new StringBuilder(value.length() + 16);
        for (int i = 0; i < value.length(); i++) {
            char c = value.charAt(i);
            switch (c) {
                case '&': out.append("&amp;"); break;
                case '<': out.append("&lt;"); break;
                case '>': out.append("&gt;"); break;
                case '"': out.append("&quot;"); break;
                case '\'': out.append("&#39;"); break;
                default: out.append(c);
            }
        }
        return out.toString();
    }

    /** Only allows local, relative redirect targets (prevents open redirects). */
    public static String safeRedirect(String target, String fallback) {
        if (isBlank(target)) {
            return fallback;
        }
        String value = target.trim();
        if (value.startsWith("//") || value.contains("://") || value.contains("\\")
                || value.startsWith("javascript:") || value.contains("\r") || value.contains("\n")) {
            return fallback;
        }
        return value.startsWith("/") || value.endsWith(".jsp") || value.contains("?")
                ? value : fallback;
    }
}
