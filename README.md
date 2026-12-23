# 🎬 Online Movie Ticket Booking System

A full-stack movie ticket booking web application built with **Java 21, Jakarta EE (Tomcat 10.1), JSP/Servlets and MySQL 8**, with a modern dark-cinematic responsive UI.

Customers can browse movies and showtimes, pick seats on an interactive seat map, pay, view/cancel bookings and rate movies. Administrators get a dashboard to manage movies, showtimes, users and bookings — all through **one unified login page**.

> **Live Demo:** https://online-movies-ticket-booking.onrender.com
>
> Free Render instance: it sleeps after ~15 minutes of inactivity, so the first visit may take 30–90 seconds to wake up.

---

## ✨ Features

### Unified login
- **One login page for all users** — customers and administrators sign in from the same form.
- The server detects the account type automatically: admins are taken to the dashboard, customers to the page they were trying to reach (or the home page).
- Legacy `/AdminLoginServlet` and `adminLogin.jsp` links redirect to the unified login, so old bookmarks keep working.
- A signed-in customer who opens an admin URL can switch to an administrator account directly from the login page.

### Customer
- Register / login with securely hashed passwords (PBKDF2-HMAC-SHA256)
- Browse movies, search/filter by title, genre and rating
- Movie details page with cast, synopsis and user ratings & reviews
- Rate and review movies (one rating per movie per user)
- Hero slider home page with top-rated movies and perks
- Choose show date, showtime and seats on a live seat map (occupied seats loaded from the database)
- Seat pricing calculated on the server (never trusted from the browser)
- Couple seats (J/K rows) and regular seats (A–I rows)
- Payment page (KPay / Wave Pay / CB Pay) with QR code, transaction ID validation and tabbed methods
- Ticket-style booking confirmation page
- "My bookings" page with the ability to cancel a booking (seats are released)
- Contact form with server-side validation and venue info

### Administrator
- Dashboard with statistics (total movies, users, confirmed bookings, revenue)
- Tabbed panels for Movies, Users and Bookings
- Add / edit / delete movies
- Add / delete showtimes
- View all bookings (confirmed and cancelled)
- View user details with booking history and total spent
- Delete users (their bookings and ratings are removed in cascade)
- CSRF-protected, POST-only state-changing actions

### Security
- PBKDF2-HMAC-SHA256 password hashing with per-user random salt
- Prepared statements for every SQL query (no SQL injection)
- CSRF token required on every POST request (`CsrfFilter`)
- Role-based access filters (`AuthFilter`, `AdminFilter`)
- Output escaping in JSPs (XSS protection)
- Security headers filter (CSP, X-Frame-Options, nosniff, etc.)
- Session cookie `HttpOnly`, session fixation protection on login (fresh session)
- Safe post-login redirect validation (no open redirects)
- Logout is POST-only and invalidates the session
- Database credentials loaded from environment variables / `db.properties` (never hard-coded or committed)

---

## 🎨 UI / Front-end

- Shared design system in `src/main/webapp/assets/css/`:
  - `base.css` — design tokens, layout, header, footer, buttons, forms, alerts
  - `pages.css` — hero slider, movie cards, filters, movie details, auth pages
  - `booking.css` — booking steps, seat map, payment, confirmation, my bookings, about & contact
  - `admin.css` — dashboard stats, tabs, data tables, admin forms, user profile
- Behaviour in `assets/js/app.js`: sticky header, mobile navigation, user dropdown, hero slider, admin tabs, password show/hide, scroll reveal
- Shared JSP fragments in `WEB-INF/jspf/`: `head.jspf`, `site-header.jspf`, `site-footer.jspf`
- `assets/img/favicon.svg` site icon
- No external UI frameworks or CDNs — everything is served locally

---

## 🛠 Tech Stack

| Layer | Technology |
|---|---|
| Language | Java 21 |
| Web | Jakarta Servlet 6 / JSP 3.1 (Tomcat 10.1) |
| Database | MySQL 8 (`mysql-connector-j-8.4.0`) |
| JSON | Gson 2.8.9 |
| Frontend | JSP + vanilla JavaScript + CSS (no frameworks) |
| Build / Deploy | Eclipse Dynamic Web Project, Docker, Render |

---

## 📁 Project Structure

```
Online_Movies_Tickets_Booking/
├── database/
│   └── schema.sql              # MySQL 8 schema + seed data
├── src/main/java/
│   ├── controller/             # Servlets (unified login, register, booking, admin, ...)
│   ├── dao/                    # JDBC data access objects
│   ├── filter/                 # Encoding, security headers, CSRF, auth, admin
│   ├── model/                  # Plain Java models
│   ├── util/                   # DBConnection, PasswordUtil, Validation, Csrf
│   ├── db.properties.example   # Copy to db.properties and edit
│   └── db.properties           # Local config (ignored by git)
├── src/main/webapp/
│   ├── *.jsp                   # Pages
│   ├── assets/
│   │   ├── css/                # base, pages, booking, admin styles
│   │   ├── js/app.js           # Shared UI behaviour
│   │   └── img/favicon.svg
│   ├── poster/                 # Movie posters, hall photos, QR images
│   └── WEB-INF/
│       ├── jspf/               # head, site-header, site-footer fragments
│       ├── web.xml             # Filters, session config, error pages
│       └── lib/                # MySQL driver + Gson jars
├── Dockerfile                  # Tomcat 10.1 + JDK 21 image for hosting
├── docker-entrypoint.sh        # Binds Tomcat to $PORT
├── render.yaml                 # Render Blueprint (free plan)
├── DEPLOY.md                   # Step-by-step free deployment guide
└── .gitignore
```

---

## 🚀 Run Locally

### Prerequisites
- JDK 21
- Apache Tomcat 10.1
- MySQL 8
- Eclipse IDE for Enterprise Java and Web Developers (or any IDE)

### 1. Create the database
```bash
mysql -u root -p < database/schema.sql
```
This creates the `cinema_db` database, tables and seed data.

### 2. Configure the connection
Copy `src/main/java/db.properties.example` to `src/main/java/db.properties` and set your MySQL password:
```properties
db.url=jdbc:mysql://localhost:3306/cinema_db?useUnicode=true&characterEncoding=UTF-8&serverTimezone=UTC&useSSL=false&allowPublicKeyRetrieval=true
db.user=root
db.password=YOUR_MYSQL_PASSWORD
db.driver=com.mysql.cj.jdbc.Driver
```

Environment variables `CINEMA_DB_URL`, `CINEMA_DB_USER`, `CINEMA_DB_PASSWORD` and `CINEMA_DB_DRIVER` override these values.

### 3. Run in Eclipse
1. **File → Import → Existing Projects into Workspace** → select the project folder.
2. Add **Apache Tomcat 10.1** as a server and add the project to it.
3. Start the server and open:
   `http://localhost:8080/Online_Movies_Tickets_Booking/`

### Seed accounts (local development only)

| Role | Email | Password |
|---|---|---|
| Admin | `admin@cinema.com` | `Admin@12345` |
| Customer | `user@cinema.com` | `User@12345` |

Both accounts sign in through the **same** login page (`/login.jsp`).

> ⚠️ **Before publishing the repo or deploying publicly, change these passwords** (see [DEPLOY.md](DEPLOY.md#5-secure-your-public-demo)).

---

## ⚙️ Configuration

| Variable | Description | Example |
|---|---|---|
| `CINEMA_DB_URL` | JDBC URL | `jdbc:mysql://host:port/defaultdb?sslMode=REQUIRED&serverTimezone=UTC&characterEncoding=UTF-8` |
| `CINEMA_DB_USER` | Database user | `avnadmin` |
| `CINEMA_DB_PASSWORD` | Database password | `********` |
| `CINEMA_DB_DRIVER` | JDBC driver class | `com.mysql.cj.jdbc.Driver` (default) |
| `PORT` | Port Tomcat listens on (set by host, handled by Dockerfile) | `10000` |

Resolution order: JVM system property → environment variable → `db.properties` → built-in local defaults.

---

## 🎟 Booking Rules

- **Seat layout:** rows A–I single seats (1–10); rows J–K couple seats (pairs: 1-2, 3-4, … 9-10)
- **Price per seat:** rows A–C = 3,000 MMK · rows D–F = 4,000 MMK · rows G–I = 5,000 MMK · rows J/K (couple pair) = 15,000 MMK
- The total is always computed on the server from the selected seats.
- A seat can only be booked once per showtime/date (enforced by a database unique constraint + transaction).
- Payment methods are stored normalized: `KPay`, `Wave Pay`, `CB Pay`.
- Cancelling a booking releases its seats.

---

## ☁️ Deployment (Free)

This project is ready to deploy on **Render** using the included `Dockerfile` and `render.yaml`, with a free MySQL database (e.g. Aiven).

📖 Follow the complete step-by-step guide in **[DEPLOY.md](DEPLOY.md)**.

> GitHub Pages cannot run JSP/Servlets/MySQL — it only serves static HTML/CSS/JS. Use GitHub to store the code and Render (or another Java host) to run the app.

---

## 📄 License

Created for educational / coursework purposes.
