package model;

import java.sql.Timestamp;

public class UserRating {
    private int id;
    private int userId;
    private int movieId;
    private int rating; // 1-10
    private String comment;
    private Timestamp createdAt;
    private String userName; // display only

    public UserRating() {
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public int getMovieId() {
        return movieId;
    }

    public void setMovieId(int movieId) {
        this.movieId = movieId;
    }

    public int getRating() {
        return rating;
    }

    public void setRating(int rating) {
        this.rating = rating;
    }

    public String getComment() {
        return comment;
    }

    public void setComment(String comment) {
        this.comment = comment;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public String getUserName() {
        return userName;
    }

    public void setUserName(String userName) {
        this.userName = userName;
    }

    public int getStarRating() {
        return (int) Math.ceil(rating / 2.0);
    }

    @Override
    public String toString() {
        return "UserRating{id=" + id + ", userId=" + userId + ", movieId=" + movieId
                + ", rating=" + rating + '}';
    }
}
