<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="util.Validation" %>
<%
    // Logged-in customer/admin info from session.
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    String userRole = (String) session.getAttribute("userRole");
    boolean isAdmin = "admin".equalsIgnoreCase(userRole)
            || session.getAttribute("adminId") != null;

    // Generate user avatar from name
    String userAvatar = "";
    if (userName != null && !userName.trim().isEmpty()) {
        String[] nameParts = userName.trim().split("\\s+");
        if (nameParts.length >= 2) {
            userAvatar = nameParts[0].substring(0, 1) + nameParts[nameParts.length - 1].substring(0, 1);
        } else {
            userAvatar = userName.length() >= 2 ? userName.substring(0, 2) : userName + "U";
        }
        userAvatar = userAvatar.toUpperCase();
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Cinema - About Us</title>
  <script src="https://cdn.tailwindcss.com"></script>
  <style>
  *{
  font-family: "Arial Black", Arial, sans-serif;
  }
  
    body {
      background-color: rgb(104, 119, 97);
      font-family: "Arial Black", Arial, sans-serif;
    }

    /* Top Navigation Bar */
    header {
      background-color: #0f1624;
      border-bottom: 1px solid #1e2739;
      position: sticky;
      top: 0;
      z-index: 999;
      display: flex;
      align-items: center;
      justify-content: space-between;
      padding: 0 2rem;
      height: 60px;
      user-select: none;
    }

    .logo {
      display: flex;
      align-items: center;
      font-weight: 700;
      font-size: 1.5rem;
      letter-spacing: 1.1px;
      color: #ffda00;
      font-family: "Arial Black", Arial, sans-serif;
      user-select: text;
    }

    .logo span {
      color: #02e296;
      font-weight: 900;
      margin-left: 0.15rem;
      letter-spacing: 0;
      font-family: "Arial Black", Arial, sans-serif;
    }

    nav ul {
      list-style: none;
      display: flex;
      gap: 2rem;
      align-items: center;
      margin: 0;
      padding: 0;
    }

    nav ul li {
      font-weight: 600;
      font-size: 1rem;
      color: #dde4ee;
      transition: color 0.25s ease;
    }

    nav ul li a {
      color: inherit;
      display: inline-block;
      padding: 0.3rem 0.1rem;
      user-select: text;
      text-decoration: none;
    }

    nav ul li a.active,
    nav ul li a:hover {
      color: #ffda00;
    }

    /* User Avatar and Dropdown */
    .user-avatar {
      width: 40px;
      height: 40px;
      border-radius: 50%;
      background: linear-gradient(135deg, #ffda00, #16c79c);
      display: flex;
      align-items: center;
      justify-content: center;
      font-weight: 700;
      font-size: 1rem;
      color: #0f1624;
      cursor: pointer;
      transition: transform 0.3s ease;
    }

    .user-avatar:hover {
      transform: scale(1.1);
    }

    .user-menu {
      position: relative;
    }

    .user-dropdown {
      position: absolute;
      top: 100%;
      right: 0;
      background-color: #1a2739;
      border: 1px solid #2a3a4d;
      border-radius: 8px;
      padding: 0.5rem 0;
      min-width: 180px;
      box-shadow: 0 4px 12px rgba(0, 0, 0, 0.5);
      display: none;
      z-index: 1000;
    }

    .user-dropdown.show {
      display: block;
    }

    .user-dropdown-item {
      padding: 0.75rem 1rem;
      color: #dde4ee;
      transition: background-color 0.3s ease;
      display: block;
      text-decoration: none;
    }

    .user-dropdown-item:hover {
      background-color: #2a3a4d;
      color: #ffda00;
    }

    .user-info {
      padding: 0.75rem 1rem;
      border-bottom: 1px solid #2a3a4d;
      color: #ffda00;
      font-weight: 600;
    }

    .admin-badge {
      background-color: #16c79c;
      color: #0f1624;
      padding: 2px 8px;
      border-radius: 12px;
      font-size: 0.7rem;
      font-weight: bold;
      margin-left: 8px;
    }

    /* Hamburger for small screen */
    .hamburger {
      display: none;
      flex-direction: column;
      gap: 4px;
      cursor: pointer;
    }

    .hamburger div {
      width: 22px;
      height: 3px;
      background-color: #dde4ee;
      border-radius: 2px;
      transition: all 0.3s ease;
    }

    /* Responsive menu open animation */
    .hamburger.active div:nth-child(1) {
      transform: translateY(6px) rotate(45deg);
    }

    .hamburger.active div:nth-child(2) {
      opacity: 0;
    }

    .hamburger.active div:nth-child(3) {
      transform: translateY(-6px) rotate(-45deg);
    }

    @media (max-width: 768px) {
      nav ul {
        display: none;
        position: fixed;
        background-color: #0f1624;
        top: 60px;
        right: 0;
        width: 200px;
        height: calc(100vh - 60px);
        flex-direction: column;
        padding-top: 1rem;
        box-shadow: -4px 0 10px rgb(0 0 0 / 0.8);
        border-left: 1px solid #1e2739;
        z-index: 998;
      }

      nav ul.show {
        display: flex;
      }

      nav ul li {
        padding: 0.75rem 1.5rem;
      }

      .hamburger {
        display: flex;
      }
    }

    /* Custom colors override for teal highlights */
    .text-teal-custom {
      color: yellow;
    }

    .border-teal-custom {
      border-color: #2dd4bf;
    }

    /* Custom scrollbar for carousel */
    .carousel-scroll::-webkit-scrollbar {
      height: 8px;
    }

    .carousel-scroll::-webkit-scrollbar-track {
      background: transparent;
    }

    .carousel-scroll::-webkit-scrollbar-thumb {
      background-color: #2dd4bf;
      border-radius: 10px;
    }
  </style>
</head>

<body class="min-h-screen flex flex-col">
  <header>
    <div class="logo" aria-label="Cinema logo, brand name">Cinema</div>
    <nav aria-label="Primary navigation">
      <ul id="nav-list">
        <li><a href="index.jsp">Home</a></li>
        <li><a href="Movies.jsp">Movies</a></li>
        <li><a href="About.jsp" class="active">About Us</a></li>
        <li><a href="Contact.jsp">Contact</a></li>
        <% if(userId != null) { %>
          <li class="user-menu">
            <div class="user-avatar" id="user-avatar">
              <%= Validation.escapeHtml(userAvatar) %>
              <% if(isAdmin) { %>
                <span class="admin-badge">ADMIN</span>
              <% } %>
            </div>
            <div class="user-dropdown" id="user-dropdown">
              <div class="user-info">
                <%= Validation.escapeHtml(userName != null ? userName : "User") %>
                <% if(isAdmin) { %>
                  <div style="font-size: 0.8rem; color: #16c79c; margin-top: 4px;">Administrator</div>
                <% } %>
              </div>
              <% if(isAdmin) { %>
                <a href="AdminDashboardServlet" class="user-dropdown-item">Admin Dashboard</a>
              <% } %>
              <form action="logout" method="post" style="margin:0;"><input type="hidden" name="csrfToken" value="<%= util.Validation.escapeHtml(util.Csrf.token(session)) %>"><button type="submit" class="user-dropdown-item" style="background:none;border:none;width:100%;text-align:left;cursor:pointer;font-family:inherit;font-size:inherit;">Logout</button></form>
            </div>
          </li>
        <% } else { %>
          <li><a href="login.jsp">Login</a></li>
        <% } %>
      </ul>
    </nav>
    <div class="hamburger" id="hamburger" aria-label="Toggle menu" aria-expanded="false" role="button" tabindex="0">
      <div></div>
      <div></div>
      <div></div>
    </div>
  </header>

  <main class="flex-grow max-w-7xl mx-auto px-6 py-10">
    <section aria-labelledby="find-out-more-title" class="mb-16">
      <h2 id="find-out-more-title" class="text-white font-semibold text-lg flex items-center mb-6">
        <span class="border-l-4 border-teal-custom inline-block mr-3 h-5"></span>
        FIND OUT MORE ABOUT US
      </h2>

      <ul class="space-y-3 text-slate-300 text-sm max-w-4xl">
        <li class="flex items-start gap-3">
          <span>ðŸ”ˆ</span>
          <p class="font-semibold">
            Provide quality entertainment to the local community.
          </p>
        </li>
        <li class="flex items-start gap-3">
          <span>ðŸ§‘â€ðŸ”¬</span>
          <p class="font-semibold">
            Upgraded to the latest projection and sound technologies.
          </p>
        </li>
        <li class="flex items-start gap-3">
          <span>ðŸŽŸï¸</span>
          <p class="font-semibold">Introduced online ticket booking.</p>
        </li>
        <li class="flex items-start gap-3">
          <span>ðŸŽƒ</span>
          <p class="font-semibold">
            Included special screenings, private events, and community film
            festivals.
          </p>
        </li>
        <li class="flex items-start gap-3">
          <span>ðŸ…</span>
          <p class="font-semibold">Focused on excellent customer service.</p>
        </li>
        <li class="flex items-start gap-3">
          <span>ðŸ›‹ï¸</span>
          <p class="font-semibold">
            Committed to providing a superior viewing experience.
          </p>
        </li>
        <li class="flex items-start gap-3">
          <span>â¤ï¸</span>
          <p class="font-semibold">
            Became a beloved entertainment destination.
          </p>
        </li>
        <li class="flex items-start gap-3">
          <span>ðŸ“</span>
          <p class="font-semibold">Continue to innovate and grow.</p>
        </li>
      </ul>

      <!-- Carousel section -->
      <div class="mt-10 max-w-4xl mx-auto relative">
        <div class="carousel-scroll flex space-x-6 overflow-x-auto scrollbar-hide snap-x snap-mandatory" tabindex="0"
          aria-label="Image carousel showing cinema related promotional images">
          <img class="min-w-[320px] max-w-[320px] rounded-lg snap-center"
            src="https://storage.googleapis.com/workspace-0f70711f-8b4e-4d94-86f1-2a93ccde5887/image/74de9f0a-b7ec-4a93-bbb8-d0dd624d13c1.png"
            alt="Red cinema ticket graphic with the text Cinema Ticket Theatre 3 Seat C17 Admit One"
            onerror="this.onerror=null;this.src='https://storage.googleapis.com/workspace-0f70711f-8b4e-4d94-86f1-2a93ccde5887/image/643a4809-8803-49ce-9d22-61e38b649604.png'" />
          <img class="min-w-[320px] max-w-[320px] rounded-lg snap-center"
            src="https://storage.googleapis.com/workspace-0f70711f-8b4e-4d94-86f1-2a93ccde5887/image/f47701d7-4504-4ce2-8a0d-26a4de8c4aab.png"
            alt="Blue promotional banner showing event and booking with images of cinema theatre seats in four quadrants"
            onerror="this.onerror=null;this.src='https://placehold.co/320x180?text=Image+Unavailable'" />
          <img class="min-w-[320px] max-w-[320px] rounded-lg snap-center"
            src="https://storage.googleapis.com/workspace-0f70711f-8b4e-4d94-86f1-2a93ccde5887/image/23e4d38e-928b-4745-a31c-21e7d1bc2e72.png"
            alt="Placeholder image for upcoming movie poster showing bright colors and title"
            onerror="this.onerror=null;this.src='https://placehold.co/320x180?text=Image+Unavailable'" />
        </div>
        <!-- Carousel indicators -->
        <div class="absolute bottom-2 left-1/2 transform -translate-x-1/2 flex space-x-2">
          <button class="w-2 h-2 rounded-full bg-teal-custom" aria-label="Slide 1"></button>
          <button class="w-2 h-2 rounded-full bg-slate-700" aria-label="Slide 2"></button>
          <button class="w-2 h-2 rounded-full bg-slate-700" aria-label="Slide 3"></button>
        </div>
      </div>
    </section>

    <section aria-labelledby="why-choose-title" class="mb-16 max-w-4xl mx-auto">
      <h2 id="why-choose-title" class="text-white font-semibold text-lg flex items-center mb-6">
        <span class="border-l-4 border-teal-custom inline-block mr-3 h-5"></span>
        WHY CHOOSE US
      </h2>

      <div class="grid grid-cols-1 sm:grid-cols-3 gap-6">
        <div class="bg-slate-800 rounded-lg p-6 flex flex-col items-center justify-center space-y-2">
          <svg xmlns="http://www.w3.org/2000/svg" class="h-8 w-8 text-teal-custom" fill="none" viewBox="0 0 24 24"
            stroke="currentColor">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
              d="M9 17v-2a2 2 0 00-2-2H5v6h2a2 2 0 002-2v-2M15 11V9a2 2 0 00-2-2H9v10h2a2 2 0 002-2v-2M21 7h-2v10h2a2 2 0 002-2V9a2 2 0 00-2-2z" />
          </svg>
          <p class="text-sm font-semibold text-center">
            User-Friendly Interface
          </p>
        </div>
        <div class="bg-slate-800 rounded-lg p-6 flex flex-col items-center justify-center space-y-2">
          <svg xmlns="http://www.w3.org/2000/svg" class="h-8 w-8 text-teal-custom" fill="none" viewBox="0 0 24 24"
            stroke="currentColor">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M18 9l-3 3m0 0l-3-3m3 3V4m1 6v6" />
          </svg>
          <p class="text-sm font-semibold text-center">
            Your Trusted Partner
          </p>
        </div>
        <div class="bg-slate-800 rounded-lg p-6 flex flex-col items-center justify-center space-y-2">
          <svg xmlns="http://www.w3.org/2000/svg" class="h-8 w-8 text-teal-custom" fill="none" viewBox="0 0 24 24"
            stroke="currentColor">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
              d="M18 13v6a2 2 0 01-2 2H8a2 2 0 01-2-2v-6" />
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
              d="M12 11c1.657 0 3-1.567 3-3.5S13.657 4 12 4 9 5.567 9 7.5 10.343 11 12 11z" />
          </svg>
          <p class="text-sm font-semibold text-center">Customer Care</p>
        </div>
      </div>
    </section>

    <section aria-labelledby="best-team-members-title" class="mb-16 max-w-5xl mx-auto">
      <h2 id="best-team-members-title" class="text-white font-semibold text-lg flex items-center mb-6">
        <span class="border-l-4 border-teal-custom inline-block mr-3 h-5"></span>
        BEST TEAM MEMBERS
      </h2>
      <div class="relative">
        <div class="flex space-x-6 overflow-x-auto scrollbar-hide snap-x snap-mandatory" tabindex="0"
          aria-label="Team members carousel">
          <!-- Team member cards -->
          <article class="min-w-[180px] bg-slate-800 rounded-md p-4 snap-center flex flex-col items-center space-y-3">
            <div
              class="w-24 h-24 rounded-lg bg-slate-700 border border-slate-600 flex justify-center items-center text-slate-400">
              <!-- placeholder silhouette -->
              <svg xmlns="http://www.w3.org/2000/svg" class="h-12 w-12" fill="currentColor" viewBox="0 0 24 24"
                stroke="none">
                <path
                  d="M12 12c2.67 0 4-1.33 4-4s-1.33-4-4-4-4 1.33-4 4 1.33 4 4 4zM12 14c-4 0-6 2-6 4v2h12v-2c0-2-2-4-6-4z" />
              </svg>
            </div>
            <h3 class="text-white font-bold text-center">kty_ticket</h3>
            <p class="text-teal-custom text-sm lowercase">ticket-seller</p>
          </article>

          <article class="min-w-[180px] bg-slate-800 rounded-md p-4 snap-center flex flex-col items-center space-y-3">
            <div
              class="w-24 h-24 rounded-lg bg-slate-700 border border-slate-600 flex justify-center items-center text-slate-400">
              <!-- placeholder silhouette -->
              <svg xmlns="http://www.w3.org/2000/svg" class="h-12 w-12" fill="currentColor" viewBox="0 0 24 24"
                stroke="none">
                <path
                  d="M12 12c2.67 0 4-1.33 4-4s-1.33-4-4-4-4 1.33-4 4 1.33 4 4 4zM12 14c-4 0-6 2-6 4v2h12v-2c0-2-2-4-6-4z" />
              </svg>
            </div>
            <h3 class="text-white font-bold text-center">kty_Manager</h3>
            <p class="text-teal-custom text-sm lowercase">manager</p>
          </article>

          <article class="min-w-[180px] bg-slate-800 rounded-md p-4 snap-center flex flex-col items-center space-y-3">
            <div
              class="w-24 h-24 rounded-lg bg-slate-700 border border-slate-600 flex justify-center items-center text-slate-400">
              <!-- placeholder silhouette -->
              <svg xmlns="http://www.w3.org/2000/svg" class="h-12 w-12" fill="currentColor" viewBox="0 0 24 24"
                stroke="none">
                <path
                  d="M12 12c2.67 0 4-1.33 4-4s-1.33-4-4-4-4 1.33-4 4 1.33 4 4 4zM12 14c-4 0-6 2-6 4v2h12v-2c0-2-2-4-6-4z" />
              </svg>
            </div>
            <h3 class="text-white font-bold text-center">spo_ticket</h3>
            <p class="text-teal-custom text-sm lowercase">ticket-seller</p>
          </article>

          <article class="min-w-[180px] bg-slate-800 rounded-md p-4 snap-center flex flex-col items-center space-y-3">
            <div
              class="w-24 h-24 rounded-lg bg-slate-700 border border-slate-600 flex justify-center items-center text-slate-400">
              <!-- placeholder silhouette -->
              <svg xmlns="http://www.w3.org/2000/svg" class="h-12 w-12" fill="currentColor" viewBox="0 0 24 24"
                stroke="none">
                <path
                  d="M12 12c2.67 0 4-1.33 4-4s-1.33-4-4-4-4 1.33-4 4 1.33 4 4 4zM12 14c-4 0-6 2-6 4v2h12v-2c0-2-2-4-6-4z" />
              </svg>
            </div>
            <h3 class="text-white font-bold text-center">spo_manager</h3>
            <p class="text-teal-custom text-sm lowercase">manager</p>
          </article>
        </div>
        <!-- Carousel navigation -->
        <button aria-label="Previous team member"
          class="absolute top-1/2 -translate-y-1/2 left-0 bg-slate-700 p-1 rounded-full shadow-md text-white hover:bg-teal-custom transition focus:outline-none hidden md:block"
          id="team-prev-btn">
          <svg xmlns="http://www.w3.org/2000/svg" class="h-6 w-6" fill="none" stroke="currentColor" stroke-width="2"
            stroke-linecap="round" stroke-linejoin="round" viewBox="0 0 24 24">
            <polyline points="15 18 9 12 15 6"></polyline>
          </svg>
        </button>
        <button aria-label="Next team member"
          class="absolute top-1/2 -translate-y-1/2 right-0 bg-slate-700 p-1 rounded-full shadow-md text-white hover:bg-teal-custom transition focus:outline-none hidden md:block"
          id="team-next-btn">
          <svg xmlns="http://www.w3.org/2000/svg" class="h-6 w-6" fill="none" stroke="currentColor" stroke-width="2"
            stroke-linecap="round" stroke-linejoin="round" viewBox="0 0 24 24">
            <polyline points="9 18 15 12 9 6"></polyline>
          </svg>
        </button>
      </div>
    </section>
  </main>

  <footer
    class="bg-slate-900 border-t border-slate-700 py-6 px-6 flex flex-col md:flex-row justify-between text-slate-500 text-xs">
    <p>Â© 2025 Cinema. All rights reserved.</p>
    <p class="mt-2 md:mt-0">Developed By : Cinema Team</p>
  </footer>

  <script>
    // Responsive nav toggle
    const hamburger = document.getElementById("hamburger");
    const navList = document.getElementById("nav-list");
    if (hamburger && navList) {
      hamburger.addEventListener("click", () => {
        hamburger.classList.toggle("active");
        navList.classList.toggle("show");
      });
    }

    // User dropdown functionality
    const userAvatar = document.getElementById("user-avatar");
    const userDropdown = document.getElementById("user-dropdown");
    if (userAvatar && userDropdown) {
      userAvatar.addEventListener("click", (e) => {
        e.stopPropagation();
        userDropdown.classList.toggle("show");
      });
      
      // Close dropdown when clicking outside
      document.addEventListener('click', () => {
        userDropdown.classList.remove('show');
      });
    }

    // Team member carousel buttons
    const teamCarousel = document.querySelector(
      '[aria-label="Team members carousel"]'
    );
    const prevBtn = document.getElementById("team-prev-btn");
    const nextBtn = document.getElementById("team-next-btn");

    if (prevBtn && nextBtn) {
      prevBtn.addEventListener("click", () => {
        teamCarousel.scrollBy({ left: -200, behavior: "smooth" });
      });
      nextBtn.addEventListener("click", () => {
        teamCarousel.scrollBy({ left: 200, behavior: "smooth" });
      });
    }

    // Carousel indicators sync
    const carousel = document.querySelector(".carousel-scroll");
    const indicators = document.querySelectorAll(".absolute.bottom-2 button");

    if (carousel && indicators.length > 0) {
      carousel.addEventListener("scroll", () => {
        const scrollLeft = carousel.scrollLeft;
        const width = carousel.offsetWidth;
        const slides = carousel.children.length;
        const index = Math.round(scrollLeft / width);
        indicators.forEach((btn, i) => {
          btn.classList.toggle("bg-teal-custom", i === index);
          btn.classList.toggle("bg-slate-700", i !== index);
        });
      });

      // Clicking on indicator jumps to slide
      indicators.forEach((btn, idx) => {
        btn.addEventListener("click", () => {
          carousel.scrollTo({
            left: carousel.offsetWidth * idx,
            behavior: "smooth",
          });
        });
      });
    }
  </script>
</body>
</html>