# 🚀 Free Deployment Guide — GitHub + Render + Free MySQL

This guide shows how to:
1. Upload the project to **GitHub** (free code hosting / portfolio)
2. Put the database on a **free MySQL host** (Aiven)
3. Run the website online for free on **Render** (Docker)

> ℹ️ **Why not GitHub Pages?** GitHub Pages only serves static HTML/CSS/JS. This project needs Java 21 + Tomcat (JSP/Servlets) + MySQL, so it must run on a Java-capable host. GitHub is used to store the code and trigger auto-deploys.

---

## 1. Upload the project to GitHub

The project already contains `.gitignore`, `Dockerfile`, `render.yaml` and `README.md`.

### Option A — GitHub Desktop (easiest)
1. Open **GitHub Desktop** and sign in with your GitHub account.
2. **File → Add local repository…**
3. Choose the project folder:
   `C:\Users\USER\Downloads\Online movie  TIcket Booking\J2EE__Thus_My_Final\Online_Movies_Tickets_Booking`
4. If it says *"This directory does not appear to be a Git repository"*, click **create a repository** here.
5. Check the **Changes** list:
   - ✅ Should be included: `src/`, `database/`, `.gitignore`, `Dockerfile`, `docker-entrypoint.sh`, `render.yaml`, `README.md`, `DEPLOY.md`, `.project`, `.classpath`
   - ❌ Must NOT be included: `build/`, `db.properties` (ignored automatically by `.gitignore`)
6. Write a summary (e.g. `Initial commit`) → **Commit to main**.
7. Click **Publish repository** → uncheck *Keep this code private* if you want it public → **Publish**.

### Option B — Command line
```bash
cd "C:\Users\USER\Downloads\Online movie  TIcket Booking\J2EE__Thus_My_Final\Online_Movies_Tickets_Booking"
git init -b main
git add .
git status                  # confirm db.properties and build/ are NOT listed
git commit -m "Initial commit"
```
Then create an empty repo on GitHub and run:
```bash
git remote add origin https://github.com/<YOUR_USERNAME>/online-movies-ticket-booking.git
git push -u origin main
```

### Uploading your other projects too
Repeat the same steps for each project folder — one GitHub repository per project. Your GitHub profile will then show all of them.

---

## 2. Create a free MySQL database (Aiven)

Render's free web service does not include a free MySQL database, so use a free MySQL provider. **Aiven** offers a free MySQL plan (1 GB storage) — no credit card normally required. *(Free plans of hosting providers change over time; if Aiven's free plan is unavailable, any MySQL 8 host works, e.g. Clever Cloud, Railway MySQL, or db4free.net for a quick demo.)*

1. Go to <https://aiven.io> → **Sign up** / **Log in**.
2. **Create service** → choose **MySQL**.
3. Select the **Free** plan.
4. Choose the region closest to you (e.g. **Singapore** / `ap-southeast-1` if you are in Cambodia).
5. Create the service and wait until status is **Running** (~2–5 minutes).
6. Open the service → **Overview** → copy the connection details:

| Field | Where to find it | Example |
|---|---|---|
| Host | Connection information → Host | `mysql-1a2b3c-yourname.aivencloud.com` |
| Port | Connection information → Port | `12345` |
| User | Connection information → User | `avnadmin` |
| Password | Connection information → Password (click show) | `AVNS_xxxxxxxx` |
| Database | Connection information → Database | `defaultdb` |

Also download the **CA Certificate** (`ca.pem`) from the service overview if you want to use MySQL Workbench with *Verify CA*.

### Import `database/schema.sql`
**Using MySQL Workbench (easy):**
1. Open MySQL Workbench → **+** next to *MySQL Connections*.
2. **Hostname:** the Aiven host · **Port:** the Aiven port · **Username:** `avnadmin` · **Password:** click *Store in Vault* and paste the Aiven password.
3. Go to the **SSL** tab → set **SSL Mode** to `Required` (or `Verify CA` and select `ca.pem`).
4. Click **Test Connection**, then **OK** to open it.
5. **File → Open SQL Script…** → choose `database\schema.sql`.
6. Click ⚡ (Execute) — it runs `CREATE DATABASE cinema_db;` and creates all tables + seed data.
   - If the host does **not** allow creating a new database, make a copy of `schema.sql`, delete the `CREATE DATABASE …;` statement and change `USE cinema_db;` to `USE defaultdb;`, then run the copy. Set the JDBC URL database name to `defaultdb` instead of `cinema_db`.

**What you need for Render (write these down):**
```
CINEMA_DB_URL      = jdbc:mysql://HOST:PORT/cinema_db?sslMode=REQUIRED&serverTimezone=UTC&characterEncoding=UTF-8&allowPublicKeyRetrieval=true
CINEMA_DB_USER     = avnadmin
CINEMA_DB_PASSWORD = your Aiven password
```
> Use `defaultdb` in the URL instead of `cinema_db` if that is the database you imported into.
> `sslMode=REQUIRED` is needed because Aiven requires TLS connections. Do not use `useSSL=false` in production.

---

## 3. Deploy on Render (free)

1. Go to <https://render.com> → **Sign in with GitHub** (authorize Render to read your repos).
2. In the dashboard click **New → Blueprint**.
   - Select your repository `online-movies-ticket-booking`.
   - Render reads `render.yaml` automatically.
   - It will ask you to fill in the secret environment variables:
     - `CINEMA_DB_URL` — the JDBC URL from step 2
     - `CINEMA_DB_USER` — `avnadmin`
     - `CINEMA_DB_PASSWORD` — your Aiven password
   - Click **Apply** / **Deploy**.

**Alternative (manual, if Blueprint is not shown):**
- **New → Web Service** → connect the repo → **Runtime:** Docker → **Region:** Singapore → **Instance Type:** Free → add the same three environment variables → **Create Web Service**.

3. Render builds the Docker image (first build ~2–5 minutes). When the log shows `Server startup in ... milliseconds`, your app is live at:
   ```
   https://online-movies-ticket-booking.onrender.com
   ```
   (or the name Render gives you — the exact URL is shown at the top of the service page).

4. Open the URL → you should see the movie booking home page. Try registering a user and booking a seat.

### Important free-plan behavior
- Render's **free** web service **spins down after ~15 minutes of inactivity**. The next visit takes **30–60 seconds** to wake up — this is normal, just refresh/wait. During a demo or presentation, open the site a minute early.
- Free instance has **512 MB RAM**; the `Dockerfile` already limits the JVM heap (`-Xmx320m`) to fit.
- Every push to the `main` branch on GitHub automatically redeploys the site.
- If the first page shows an error, open **Logs** in Render and check the JDBC URL / DB password / whether the schema was imported.

---

## 4. Update the README with your live link
After deploying, edit `README.md`:
```markdown
> **Live Demo:** https://online-movies-ticket-booking.onrender.com
```
Commit and push — Render redeploys automatically (or use GitHub's web editor to edit README directly).

You can also use your existing `mylife.github.io` repo to build a small portfolio page (static HTML) with screenshots and links to the live demo + GitHub source.

---

## 5. Secure your public demo

The seed data in `database/schema.sql` contains known default accounts:
`admin@cinema.com / Admin@12345` and `user@cinema.com / User@12345`.

Since your repo is public, **change the admin password on your hosted database** before sharing the link widely.

1. Generate a new PBKDF2 hash locally (from the project folder, after Eclipse compiles the project):
   ```bash
   java -cp build/classes util.PasswordTool "YourNewStrongPassword"
   ```
2. Copy the printed line, e.g. `pbkdf2$sha256$120000$...$...`.
3. In MySQL Workbench (connected to the hosted DB) run:
   ```sql
   UPDATE admins SET password_hash = 'PASTE_THE_HASH_HERE' WHERE email = 'admin@cinema.com';
   UPDATE users  SET password_hash = 'PASTE_ANOTHER_HASH_HERE' WHERE email = 'user@cinema.com';
   ```
   (You can also change the admin email in the same statement.)
4. Log in on the live site to verify, and keep the new password private.
5. Never commit `db.properties`, your Aiven password, or Render environment variables to GitHub.

---

## 6. Troubleshooting

| Problem | Fix |
|---|---|
| Render build fails at `FROM tomcat:10.1-jdk21-temurin-jammy` | Make sure `Dockerfile` is in the repo root and Render's Dockerfile Path is `./Dockerfile` |
| Site shows 500 error / DB connection error | Check Render env vars: `CINEMA_DB_URL` (must include `sslMode=REQUIRED`), user, password; confirm Aiven service is running; confirm `schema.sql` was imported into the database named in the URL |
| `Communications link failure` | Wrong host/port, or Aiven service is powered off/rebuilding |
| `Public Key Retrieval is not allowed` | Add `sslMode=REQUIRED` (and optionally `allowPublicKeyRetrieval=true`) to `CINEMA_DB_URL` |
| App works but very slow on first open | Free Render service was asleep; wait 30–60 s and refresh |
| Render says port not detected | Use the included `Dockerfile` + `docker-entrypoint.sh` unchanged; it binds Tomcat to `$PORT` |
| `Access denied` during DB import | Use the Aiven password (not your Aiven account login) and user `avnadmin` |
| Need to reset hosted DB | Re-run `schema.sql` in Workbench (it drops and recreates all tables — all data is lost) |
