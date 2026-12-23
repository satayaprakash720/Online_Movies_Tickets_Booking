-- ============================================================
-- Online Movie Ticket Booking - MySQL 8 schema and seed data
-- Run:  mysql -u root -p < database/schema.sql
-- ============================================================

CREATE DATABASE IF NOT EXISTS cinema_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE cinema_db;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS booking_seats;
DROP TABLE IF EXISTS user_ratings;
DROP TABLE IF EXISTS contact_messages;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS showtimes;
DROP TABLE IF EXISTS movies;
DROP TABLE IF EXISTS admins;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS admin;
SET FOREIGN_KEY_CHECKS = 1;

-- ------------------------------------------------------------
-- Users (customers)
-- password_hash stores PBKDF2 hashes: pbkdf2$sha256$<iter>$<salt>$<hash>
-- ------------------------------------------------------------
CREATE TABLE users (
  id            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  email         VARCHAR(190) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  full_name     VARCHAR(120) NOT NULL,
  phone         VARCHAR(30)  NULL,
  role          VARCHAR(20)  NOT NULL DEFAULT 'user',
  created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_email (email),
  CONSTRAINT chk_users_role CHECK (role IN ('user', 'admin'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Administrators (kept separate from customers on purpose)
-- ------------------------------------------------------------
CREATE TABLE admins (
  id            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  email         VARCHAR(190) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  full_name     VARCHAR(120) NOT NULL,
  created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_admins_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Movies
-- ------------------------------------------------------------
CREATE TABLE movies (
  id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  title        VARCHAR(200) NOT NULL,
  genre        VARCHAR(80)  NULL,
  rating       DECIMAL(4,2) NULL,
  description  TEXT         NULL,
  poster_url   VARCHAR(500) NULL,
  duration     VARCHAR(40)  NULL,
  release_date VARCHAR(40)  NULL,
  language     VARCHAR(60)  NULL,
  director     VARCHAR(120) NULL,
  cast_members VARCHAR(500) NULL,
  age_rating   VARCHAR(20)  NULL,
  created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_movies_title (title),
  CONSTRAINT chk_movies_rating CHECK (rating IS NULL OR (rating >= 0 AND rating <= 10))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Showtimes
-- ------------------------------------------------------------
CREATE TABLE showtimes (
  id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  movie_id    INT UNSIGNED NOT NULL,
  show_date   DATE         NOT NULL,
  show_time   TIME         NOT NULL,
  theater     VARCHAR(60)  NOT NULL DEFAULT 'Main Hall',
  PRIMARY KEY (id),
  UNIQUE KEY uq_showtimes_slot (movie_id, show_date, show_time, theater),
  KEY idx_showtimes_movie_date (movie_id, show_date),
  CONSTRAINT fk_showtimes_movie FOREIGN KEY (movie_id)
    REFERENCES movies (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Bookings
-- ------------------------------------------------------------
CREATE TABLE bookings (
  id             INT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id        INT UNSIGNED NOT NULL,
  showtime_id    INT UNSIGNED NULL,
  movie_id       INT UNSIGNED NULL,
  show_date      DATE         NOT NULL,
  show_time      TIME         NOT NULL,
  theater        VARCHAR(60)  NOT NULL DEFAULT 'Main Hall',
  seats          VARCHAR(500) NOT NULL,
  seat_ids       VARCHAR(500) NULL,
  total_price    DECIMAL(10,2) NOT NULL,
  status         VARCHAR(20)  NOT NULL DEFAULT 'confirmed',
  payment_method VARCHAR(40)  NULL,
  transaction_id VARCHAR(60)  NULL,
  booking_date   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_bookings_transaction (transaction_id),
  KEY idx_bookings_user (user_id),
  KEY idx_bookings_movie (movie_id),
  KEY idx_bookings_showtime (showtime_id),
  CONSTRAINT fk_bookings_user FOREIGN KEY (user_id)
    REFERENCES users (id) ON DELETE CASCADE,
  CONSTRAINT fk_bookings_movie FOREIGN KEY (movie_id)
    REFERENCES movies (id) ON DELETE SET NULL,
  CONSTRAINT fk_bookings_showtime FOREIGN KEY (showtime_id)
    REFERENCES showtimes (id) ON DELETE SET NULL,
  CONSTRAINT chk_bookings_status CHECK (status IN ('pending', 'confirmed', 'cancelled'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Seats reserved per booking. The unique key on (showtime_id, seat_number)
-- is what makes double-booking impossible even under concurrent requests.
-- Cancelling a booking deletes these rows, releasing the seats.
-- ------------------------------------------------------------
CREATE TABLE booking_seats (
  id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  booking_id  INT UNSIGNED NOT NULL,
  showtime_id INT UNSIGNED NOT NULL,
  seat_number VARCHAR(10)  NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_booking_seats_slot (showtime_id, seat_number),
  KEY idx_booking_seats_booking (booking_id),
  CONSTRAINT fk_booking_seats_booking FOREIGN KEY (booking_id)
    REFERENCES bookings (id) ON DELETE CASCADE,
  CONSTRAINT fk_booking_seats_showtime FOREIGN KEY (showtime_id)
    REFERENCES showtimes (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Payments
-- ------------------------------------------------------------
CREATE TABLE payments (
  id             INT UNSIGNED NOT NULL AUTO_INCREMENT,
  booking_id     INT UNSIGNED NOT NULL,
  payment_method VARCHAR(40)  NOT NULL,
  transaction_id VARCHAR(60)  NOT NULL,
  amount         DECIMAL(10,2) NOT NULL,
  status         VARCHAR(20)  NOT NULL DEFAULT 'paid',
  paid_at        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_payments_transaction (transaction_id),
  KEY idx_payments_booking (booking_id),
  CONSTRAINT fk_payments_booking FOREIGN KEY (booking_id)
    REFERENCES bookings (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Ratings (one per user per movie)
-- ------------------------------------------------------------
CREATE TABLE user_ratings (
  id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id    INT UNSIGNED NOT NULL,
  movie_id   INT UNSIGNED NOT NULL,
  rating     TINYINT UNSIGNED NOT NULL,
  comment    VARCHAR(1000) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_user_ratings_user_movie (user_id, movie_id),
  KEY idx_user_ratings_movie (movie_id),
  CONSTRAINT fk_user_ratings_user FOREIGN KEY (user_id)
    REFERENCES users (id) ON DELETE CASCADE,
  CONSTRAINT fk_user_ratings_movie FOREIGN KEY (movie_id)
    REFERENCES movies (id) ON DELETE CASCADE,
  CONSTRAINT chk_user_ratings_value CHECK (rating BETWEEN 1 AND 10)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Contact messages
-- ------------------------------------------------------------
CREATE TABLE contact_messages (
  id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name       VARCHAR(120) NOT NULL,
  email      VARCHAR(190) NOT NULL,
  subject    VARCHAR(200) NOT NULL,
  message    TEXT         NOT NULL,
  user_id    INT UNSIGNED NULL,
  created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_contact_messages_user (user_id),
  CONSTRAINT fk_contact_messages_user FOREIGN KEY (user_id)
    REFERENCES users (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Seed data
-- ============================================================

-- Default administrator: admin@cinema.com / Admin@12345
INSERT INTO admins (email, password_hash, full_name) VALUES
('admin@cinema.com',
 'pbkdf2$sha256$120000$Y2luZW1hLWFkbWluLXNhbA==$Pb6uKcpKBa/Hr3aq0ejCdO7Rn5AJMJudWDdsqIR4OQA=',
 'Cinema Administrator');

-- Demo customer: user@cinema.com / User@12345
INSERT INTO users (email, password_hash, full_name, phone, role) VALUES
('user@cinema.com',
 'pbkdf2$sha256$120000$Y2luZW1hLXVzZXItc2FsdA==$5gqfhnN2Cpla0DzBdZBcmc+BDrXTRwa5EKSPxUTrl6Y=',
 'Demo User', '09-000000000', 'user');

INSERT INTO movies (title, genre, rating, description, poster_url, duration, release_date, language, director, cast_members, age_rating) VALUES
('The Last Horizon', 'Sci-Fi', 8.5, 'A crew of explorers races to save a dying colony on the edge of the solar system.', 'poster/p1.jpeg', '2h 12m', '2025-11-14', 'English', 'A. Director', 'Lead Actor, Lead Actress', 'PG-13'),
('Midnight in Yangon', 'Drama', 8.0, 'Two strangers meet on a late-night train and change each other''s lives forever.', 'poster/p2.jpeg', '1h 48m', '2025-10-03', 'Burmese', 'M. Director', 'Actor One, Actor Two', 'PG'),
('Echoes of the Deep', 'Horror', 7.5, 'A deep-sea research team discovers something ancient beneath the ocean floor.', 'poster/p3.jpeg', '1h 55m', '2025-09-20', 'English', 'H. Director', 'Actor Three, Actor Four', 'R'),
('Golden Hearts', 'Romance', 9.0, 'A heartwarming story about love, family and second chances.', 'poster/p4.jpeg', '2h 05m', '2025-12-01', 'Burmese', 'R. Director', 'Actor Five, Actor Six', 'PG'),
('Thunder Run', 'Action', 7.8, 'An ex-soldier must race against time to stop a heist in the city.', 'poster/p5.jpeg', '2h 00m', '2025-08-15', 'English', 'X. Director', 'Actor Seven, Actor Eight', 'PG-13'),
('Starlight Melody', 'Music', 8.2, 'A young singer dreams of making it big on the national stage.', 'poster/p6.jpeg', '1h 42m', '2025-07-11', 'Burmese', 'S. Director', 'Actor Nine, Actor Ten', 'PG');

INSERT INTO showtimes (movie_id, show_date, show_time, theater) VALUES
(1, CURDATE() + INTERVAL 1 DAY, '10:00:00', 'Main Hall'),
(1, CURDATE() + INTERVAL 1 DAY, '13:30:00', 'Main Hall'),
(1, CURDATE() + INTERVAL 1 DAY, '18:00:00', 'Main Hall'),
(1, CURDATE() + INTERVAL 2 DAY, '19:30:00', 'Main Hall'),
(2, CURDATE() + INTERVAL 1 DAY, '11:00:00', 'Main Hall'),
(2, CURDATE() + INTERVAL 1 DAY, '16:00:00', 'Main Hall'),
(2, CURDATE() + INTERVAL 2 DAY, '14:00:00', 'Main Hall'),
(3, CURDATE() + INTERVAL 1 DAY, '20:00:00', 'Main Hall'),
(3, CURDATE() + INTERVAL 3 DAY, '21:00:00', 'Main Hall'),
(4, CURDATE() + INTERVAL 1 DAY, '12:00:00', 'Main Hall'),
(4, CURDATE() + INTERVAL 1 DAY, '17:30:00', 'Main Hall'),
(5, CURDATE() + INTERVAL 2 DAY, '15:00:00', 'Main Hall'),
(5, CURDATE() + INTERVAL 3 DAY, '18:30:00', 'Main Hall'),
(6, CURDATE() + INTERVAL 2 DAY, '11:30:00', 'Main Hall'),
(6, CURDATE() + INTERVAL 3 DAY, '14:30:00', 'Main Hall');
