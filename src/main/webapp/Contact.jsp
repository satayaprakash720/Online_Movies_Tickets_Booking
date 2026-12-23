<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="util.Csrf, util.Validation" %>
<%
    // Logged-in customer info (session attributes are set by LoginServlet).
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    String userEmail = (String) session.getAttribute("userEmail");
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

    String csrfToken = Csrf.token(request.getSession());
    String message = (String) request.getAttribute("message");
    String messageType = (String) request.getAttribute("messageType");
    String formName = request.getParameter("name") != null ? request.getParameter("name")
            : (userName != null ? userName : "");
    String formEmail = request.getParameter("email") != null ? request.getParameter("email")
            : (userEmail != null ? userEmail : "");
    String formSubject = request.getParameter("subject") != null ? request.getParameter("subject") : "";
    String formMessage = request.getParameter("message") != null ? request.getParameter("message") : "";
%>

<!DOCTYPE html>
<html lang="en">

<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Cinema - Contact</title>
  <script src="https://kit.fontawesome.com/1f4c1d77b5.js" crossorigin="anonymous"></script>
  <style>
    /* your full CSS (same as HTML file) */
    /* Top Navigation Bar */
    header { background-color:#0f1624; border-bottom:1px solid #1e2739; position:sticky; top:0; z-index:999; display:flex; align-items:center; justify-content:space-between; padding:0 2rem; height:60px; user-select:none;}
    .logo { display:flex; align-items:center; font-weight:700; font-size:1.5rem; letter-spacing:1.1px; color:#ffda00; font-family:"Arial Black", Arial, sans-serif; user-select:text;}
    .logo span { color:#02e296; font-weight:900; margin-left:0.15rem; letter-spacing:0; font-family:"Arial Black", Arial, sans-serif; font-size:1.55rem;}
    nav ul { list-style:none; display:flex; gap:2rem; align-items:center; margin:0; padding:0;}
    nav ul li { font-weight:600; font-size:1rem; color:#dde4ee; transition:color 0.25s ease;}
    nav ul li a { color:inherit; display:inline-block; padding:0.3rem 0.1rem; user-select:text; text-decoration:none;}
    nav ul li a.active, nav ul li a:hover { color:#ffda00;}
    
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
    
    .hamburger { display:none; flex-direction:column; gap:4px; cursor:pointer;}
    .hamburger div { width:22px; height:3px; background-color:#dde4ee; border-radius:2px; transition:all 0.3s ease;}
    .hamburger.active div:nth-child(1) { transform:translateY(6px) rotate(45deg);}
    .hamburger.active div:nth-child(2) { opacity:0;}
    .hamburger.active div:nth-child(3) { transform:translateY(-6px) rotate(-45deg);}
    @media (max-width:768px){ 
      nav ul{display:none; position:fixed; background-color:#0f1624; top:60px; right:0; width:200px; height:calc(100vh - 60px); flex-direction:column; padding-top:1rem; box-shadow:-4px 0 10px rgb(0 0 0 / 0.8); border-left:1px solid #1e2739; z-index:998;} 
      nav ul.show{display:flex;} 
      nav ul li{padding:0.75rem 1.5rem;} 
      .hamburger{display:flex;} 
    }
    *,*::before,*::after{ box-sizing:border-box;}
    body { margin:0; font-family:"Arial Black", Arial, sans-serif; background-color:rgb(104, 119, 97); color:#fff; line-height:1.6; -webkit-font-smoothing:antialiased; -moz-osx-font-smoothing:grayscale;}
    a{color:inherit; text-decoration:none; cursor:pointer;}
    img{max-width:100%; height:auto; display:block;}
    button,input,textarea{font-family:"Arial Black", Arial, sans-serif;}
    .container{max-width:1200px; margin:auto; padding:0 20px;}
    main{padding-top:40px; padding-bottom:80px; min-height:100vh;}
    .section-title{display:flex; align-items:center; font-weight:700; font-size:1.3rem; margin-bottom:25px; color:#fff;}
    .section-title::before{content:""; flex-shrink:0; width:40px; height:3px; background:#49f8de; border-radius:2px; margin-right:12px;}
    .cinemas-wrapper{display:grid; grid-template-columns:repeat(auto-fit, minmax(280px,1fr)); gap:24px; margin-bottom:60px;}
    .cinema-card{background-color:#19243f; border-radius:8px; box-shadow:0 2px 16px rgb(0 0 0 / 0.7); padding:20px; display:flex; flex-direction:column;  transition:box-shadow 0.3s ease;}
    .cinema-card:hover{box-shadow:0 4px 24px rgb(255 199 0 / 0.8);}
    .cinema-card .poster{ justify-content:center; border-radius:6px; overflow:hidden;  position:relative;   display:flex; align-items:center; }
    .cinema-card .poster img{object-fit:contain;}
    .cinema-title{font-weight:700; font-size:1.1rem; color:#fff; margin-bottom:14px;}
    .cinema-contact{font-size:0.9rem; color:#ddd; margin-bottom:12px; display:flex; gap:16px; flex-wrap:wrap;}
    .contact-item{display:flex; align-items:center; gap:8px;}
    .contact-item i{font-size:1rem; color:#ffc700;}
    .contact-text{color:#ddd;}
    .write-review-btn{align-self:flex-start; padding:7px 14px; background-color:#ffc700; border:none; border-radius:4px; color:#0d1426; font-weight:600; cursor:pointer; transition:0.3s ease;}
    .write-review-btn:hover{background-color:#e6b700;}
    .contact-section{display:flex; gap:30px; flex-wrap:wrap; margin-top:45px;}
    .contact-info{flex:1 1 300px; color:#9ad7d7; font-weight:700;}
    .contact-info p{font-weight:400; color:#c1dcdc; margin:10px 0 20px;}
    .contact-info strong{display:block; color:#fff; margin-bottom:6px; font-weight:600;}
    .contact-info .hotline{display:flex; align-items:center; gap:8px; font-weight:600; color:#c2c2c2; margin-bottom:12px;}
    .contact-info .hotline i{color:#49f8de;}
    .contact-info .social{font-weight:600; color:#c1c1c1; font-style:italic;}
    form.contact-form{flex:2 1 450px; background-color:#19243f; border-radius:8px; padding:20px; display:flex; flex-direction:column; gap:16px;}
    form .row{display:flex; gap:16px;}
    form .row>*{flex:1;}
    label{color:#7e7e8a; font-size:0.85rem; font-weight:600; margin-bottom:6px; display:block;}
    input[type="text"],input[type="email"],textarea{background-color:#0d1426; border:1px solid #19243f; border-radius:5px; color:#ccc; font-size:0.95rem; padding:10px 12px; width: 100%;}
    input:focus,textarea:focus{border-color:#49f8de; outline:none;}
    textarea{height:120px; resize: vertical;}
    .btn-submit{background-color:#ffc700; border:none; color:#0d1426; font-weight:700; padding:10px 18px; border-radius:5px; cursor:pointer; transition: background-color 0.3s ease;}
    .btn-submit:hover{background-color:#e6b700;}
    footer{display:flex; justify-content:space-between; align-items:center; padding:18px 20px; font-size:0.85rem; background-color:#12192c; color:#8b8b8b; border-top:1px solid #19243f; flex-wrap:wrap; gap:12px;}
    footer .right{font-weight:600; color:#fff;}
    
    /* Success/Error Messages */
    .message {
      padding: 15px;
      margin: 20px 0;
      border-radius: 5px;
      font-weight: 600;
    }
    .success { background: #d4edda; color: #155724; border: 1px solid #c3e6cb; }
    .error { background: #f8d7da; color: #721c24; border: 1px solid #f5c6cb; }
  </style>
</head>

<body>
  <header>
    <div class="logo">Cinema</div>
    <nav>
      <ul id="nav-list">
        <li><a href="index.jsp">Home</a></li>
        <li><a href="Movies.jsp">Movies</a></li>
        <li><a href="About.jsp">About Us</a></li>
        <li><a href="Contact.jsp" class="active">Contact</a></li>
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
    <div class="hamburger" id="hamburger">
      <div></div><div></div><div></div>
    </div>
  </header>

  <main class="container">
    <!-- Display success/error messages -->
    <% if (message != null) { %>
        <div class="message <%= "success".equals(messageType) ? "success" : "error" %>">
            <%= Validation.escapeHtml(message) %>
        </div>
    <% } %>

    <!-- Participating cinemas -->
    <section>
    
<article style="display: flex; gap: 16px; justify-content: center; align-items: center; flex-wrap: wrap; background-color: #19243f; padding: 20px; border-radius: 8px;">
  <div class="poster" style="text-align: center;">
    <img src="poster/hall1.webp" alt="Kanthayar Cinema" style="max-width: 300px; height: auto; display: inline-block; object-fit: cover;">
  </div>
  <div class="poster" style="text-align: center;">
    <img src="poster/hall2.webp" alt="Times City Cinema" style="max-width: 300px; height: auto; display: inline-block; object-fit: cover;">
  </div>
  <div class="poster" style="text-align: center;">
    <img src="poster/hall3.jpg" alt="Times City Cinema" style="max-width: 300px; height: auto; display: inline-block; object-fit: cover;">
  </div>
</article>

    
      <h2 class="section-title"> Cinema</h2>
      

                  
                  
      <div class="cinemas-wrapper">
  
        <article class="cinema-card">
        
          
          <h3 class="cinema-title">Cinema (KANTHAYAR)</h3>
          <div class="cinema-contact">
            <div class="contact-item"><i class="fas fa-mobile-alt"></i><span class="contact-text">09-777207601</span></div>
            <div class="contact-item"><i class="fas fa-map-marker-alt"></i><span class="contact-text">Kanthayar, Sein Gay Har, North Okkalapa, Yangon</span></div>
          </div>
        </article>
        
        <!-- Additional cinema cards can be uncommented as needed -->
        <%-- 
        <article class="cinema-card">
          <div class="poster"><img src="poster/hall1.webp" alt="Kanthayar Cinema"/></div>
          <div class="poster"><img src="poster/hall2.webp" alt="Times City Cinema"/></div>
          <h3 class="cinema-title">Cinema (TIMES CITY)</h3>
          <div class="cinema-contact">
            <div class="contact-item"><i class="fas fa-mobile-alt"></i><span class="contact-text">01-8601020</span></div>
            <div class="contact-item"><i class="fas fa-map-marker-alt"></i><span class="contact-text">TimesCity 7th floor, Kamayut, Yangon</span></div>
          </div>
        </article>
        --%>
        
        <%-- 
        <article class="cinema-card">
          <div class="poster"><img src="poster/hall3.jpg" alt="SuperOne Cinema"/></div>
          <h3 class="cinema-title">Cinema (SUPERONE)</h3>
          <div class="cinema-contact">
            <div class="contact-item"><i class="fas fa-mobile-alt"></i><span class="contact-text">09-760188775</span></div>
            <div class="contact-item"><i class="fas fa-map-marker-alt"></i><span class="contact-text">Nawaday SuperOne, Hlaingtharyar, Yangon</span></div>
          </div>
        </article>
        --%>
      </div>
    </section>

    <!-- Contact form -->
    <section class="contact-section">
      <div class="contact-info">
        <h2 style="color:#49f8de;margin:0">GET IN TOUCH</h2>
        <p>Whether you're curious about our cinemas, in love with our service, or have feedback for us, we'd love to hear from you.</p>
        <strong>Customer Relations Hotline</strong>
        <div class="hotline"><i class="fas fa-phone-alt"></i>09-786335921</div>
        <strong>Our Social Page</strong>
        <div class="social">No social pages available yet.</div>
      </div>
<form class="contact-form" method="post" action="ContactServlet">
        <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">
        <div class="row">
          <div>
            <label for="name">Name *</label>
            <input id="name" name="name" type="text" required maxlength="120"
                   value="<%= Validation.escapeHtml(formName) %>"
                   <%= userName != null ? "readonly" : "" %>>
          </div>
          <div>
            <label for="email">Email *</label>
            <input id="email" name="email" type="email" required maxlength="190"
                   value="<%= Validation.escapeHtml(formEmail) %>"
                   <%= userEmail != null ? "readonly" : "" %>>
          </div>
        </div>
        <div>
          <label for="subject">Subject *</label>
          <input id="subject" name="subject" type="text" required maxlength="200"
                 value="<%= Validation.escapeHtml(formSubject) %>">
        </div>
        <div>
          <label for="message">Message *</label>
          <textarea id="message" name="message" required maxlength="4000"><%= Validation.escapeHtml(formMessage) %></textarea>
        </div>
        <button type="submit" class="btn-submit">Send Your Message</button>
      </form>
    </section>
  </main>

  <footer>
    <div>© 2025 Cinema. All rights reserved.</div>
    <div class="right">Developed By : Cinema Team</div>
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

    // Auto-fill form for logged-in users
    document.addEventListener('DOMContentLoaded', function() {
      <% if(userId != null) { %>
        console.log('User is logged in, form fields pre-filled');
      <% } else { %>
        console.log('User is not logged in');
      <% } %>
    });
  </script>
</body>
</html>