package dao;

/** Business-rule failure while creating/cancelling a booking. */
public class BookingException extends Exception {
    private static final long serialVersionUID = 1L;

    private final boolean seatConflict;

    public BookingException(String message) {
        this(message, false);
    }

    /**
     * @param seatConflict true when the chosen show/seat is no longer available
     *                     and the customer must pick a different seat/show
     */
    public BookingException(String message, boolean seatConflict) {
        super(message);
        this.seatConflict = seatConflict;
    }

    public BookingException(String message, Throwable cause) {
        super(message, cause);
        this.seatConflict = false;
    }

    public BookingException(String message, Throwable cause, boolean seatConflict) {
        super(message, cause);
        this.seatConflict = seatConflict;
    }

    public boolean isSeatConflict() {
        return seatConflict;
    }
}
