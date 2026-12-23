<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%
    // Get user session to check if logged in
    String userId = (String) session.getAttribute("userId");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>About Us - Cinema Everywhere</title>
    <style>
        /* Reset & base */
        *, *::before, *::after {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: "Arial Black", Arial, sans-serif;
            background-color: #0f1419;
            color: #dde4ee;
            line-height: 1.6;
            -webkit-font-smoothing: antialiased;
            -moz-osx-font-smoothing: grayscale;
            min-height: 100vh;
            overflow-x: hidden;
        }

        a {
            text-decoration: none;
            color: inherit;
        }

        a:hover, button:hover {
            cursor: pointer;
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
        }

        .logo {
            display: flex;
            align-items: center;
            font-weight: 700;
            font-size: 1.5rem;
            letter-spacing: 1.1px;
            color: #ffda00;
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
        }

        nav ul li a.active, nav ul li a:hover {
            color: #ffda00;
        }

        /* Hamburger menu */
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

        /* Page Header */
        .page-header {
            background: linear-gradient(135deg, #1a2739 0%, #0f1624 100%);
            padding: 4rem 2rem;
            text-align: center;
            border-bottom: 1px solid #1e2739;
        }

        .page-title {
            font-size: 3rem;
            color: #ffda00;
            margin-bottom: 1rem;
            text-shadow: 2px 2px 0 #b28500;
        }

        .page-subtitle {
            font-size: 1.2rem;
            color: #dde4eecc;
            max-width: 600px;
            margin: 0 auto;
        }

        /* About Content */
        .about-content {
            max-width: 1200px;
            margin: 3rem auto;
            padding: 0 2rem;
        }

        .about-section {
            background-color: #1a2739;
            border-radius: 12px;
            padding: 2.5rem;
            margin-bottom: 2rem;
            border: 1px solid #2a3a4d;
        }

        .section-title {
            color: #16c79c;
            font-size: 1.8rem;
            margin-bottom: 1.5rem;
            border-left: 4px solid #16c79c;
            padding-left: 1rem;
        }

        .about-text {
            color: #dde4ee;
            font-size: 1.1rem;
            line-height: 1.7;
            margin-bottom: 1.5rem;
        }

        /* Mission & Vision */
        .mission-vision {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 2rem;
            margin: 3rem 0;
        }

        .mission-card, .vision-card {
            background: linear-gradient(145deg, #1a2739 0%, #0f1624 100%);
            padding: 2rem;
            border-radius: 12px;
            border: 1px solid #2a3a4d;
            text-align: center;
        }

        .mission-card h3, .vision-card h3 {
            color: #ffda00;
            font-size: 1.5rem;
            margin-bottom: 1rem;
        }

        /* Team Section */
        .team-section {
            margin: 4rem 0;
        }

        .team-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 2rem;
            margin-top: 2rem;
        }

        .team-member {
            background-color: #1a2739;
            border-radius: 12px;
            padding: 2rem;
            text-align: center;
            border: 1px solid #2a3a4d;
            transition: transform 0.3s ease;
        }

        .team-member:hover {
            transform: translateY(-5px);
            border-color: #16c79c;
        }

        .member-photo {
            width: 120px;
            height: 120px;
            border-radius: 50%;
            background: linear-gradient(45deg, #16c79c, #ffda00);
            margin: 0 auto 1rem;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2.5rem;
            color: #0f1624;
            font-weight: bold;
        }

        .member-name {
            color: #ffda00;
            font-size: 1.3rem;
            margin-bottom: 0.5rem;
        }

        .member-role {
            color: #16c79c;
            font-size: 1rem;
            margin-bottom: 1rem;
            font-weight: 600;
        }

        .member-bio {
            color: #dde4eecc;
            font-size: 0.95rem;
            line-height: 1.5;
        }

        /* Stats Section */
        .stats-section {
            background: linear-gradient(135deg, #1a2739 0%, #0f1624 100%);
            padding: 3rem 2rem;
            border-radius: 12px;
            margin: 3rem 0;
            border: 1px solid #2a3a4d;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 2rem;
            text-align: center;
        }

        .stat-item {
            padding: 1.5rem;
        }

        .stat-number {
            color: #ffda00;
            font-size: 2.5rem;
            font-weight: bold;
            margin-bottom: 0.5rem;
        }

        .stat-label {
            color: #16c79c;
            font-size: 1.1rem;
            font-weight: 600;
        }

        /* Footer */
        footer {
            background-color: #0f1624;
            border-top: 1px solid #1e2739;
            padding: 2rem;
            color: #8494b4cc;
            font-size: 0.9rem;
            text-align: center;
        }

        .footer-content {
            max-width: 1200px;
            margin: 0 auto;
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 2rem;
            text-align: left;
        }

        .footer-section h3 {
            color: #ffda00;
            margin-bottom: 1rem;
            font-size: 1.2rem;
        }

        .footer-section p {
            line-height: 1.6;
            margin-bottom: 1rem;
        }

        .footer-bottom {
            margin-top: 2rem;
            padding-top: 1rem;
            border-top: 1px solid #1e2739;
            text-align: center;
        }

        /* Responsive */
        @media (max-width: 768px) {
            .page-title {
                font-size: 2.2rem;
            }
            
            .about-section {
                padding: 1.5rem;
            }
            
            .mission-vision {
                grid-template-columns: 1fr;
            }
            
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .footer-content {
                grid-template-columns: 1fr;
                text-align: center;
            }
        }
    </style>
</head>
<body>
    <header>
        <div class="logo">Cinema</div>
        <nav>
            <ul id="nav-list">
                <li><a href="index.jsp">Home</a></li>
                <li><a href="Movies.jsp">Movies</a></li>
                <li><a href="About.jsp" class="active">About Us</a></li>
                <li><a href="Contact.jsp">Contact</a></li>
                <li><a href="register.jsp">Sign up</a></li>
                <% if(userId != null) { %>
                    <li><a href="logout.jsp">Logout</a></li>
                <% } else { %>
                    <li><a href="login.jsp">Login</a></li>
                <% } %>
            </ul>
        </nav>
        <div class="hamburger" id="hamburger">
            <div></div>
            <div></div>
            <div></div>
        </div>
    </header>

    <div class="page-header">
        <h1 class="page-title">About Cinema</h1>
        <p class="page-subtitle">Discover the story behind your favorite movie destination</p>
    </div>

    <div class="about-content">
        <div class="about-section">
            <h2 class="section-title">Our Story</h2>
            <p class="about-text">
                Welcome to <strong>Cinema</strong>, where the magic of movies comes to life! Founded in 2010, 
                we've been dedicated to bringing the ultimate cinematic experience to movie lovers everywhere. 
                From blockbuster hits to independent gems, we curate the finest selection of films to satisfy 
                every taste and preference.
            </p>
            <p class="about-text">
                Our journey began with a simple passion for storytelling and a belief that everyone deserves 
                access to exceptional entertainment. Over the years, we've grown from a single-screen theater 
                to a premier destination for film enthusiasts, constantly innovating to enhance your movie-going 
                experience.
            </p>
        </div>

        <div class="mission-vision">
            <div class="mission-card">
                <h3>Our Mission</h3>
                <p>To create unforgettable cinematic experiences that inspire, entertain, and connect communities through the power of storytelling and cutting-edge technology.</p>
            </div>
            <div class="vision-card">
                <h3>Our Vision</h3>
                <p>To be the leading destination for movie lovers, setting new standards in entertainment excellence and customer satisfaction worldwide.</p>
            </div>
        </div>

        <div class="stats-section">
            <div class="stats-grid">
                <div class="stat-item">
                    <div class="stat-number">50K+</div>
                    <div class="stat-label">Happy Customers</div>
                </div>
                <div class="stat-item">
                    <div class="stat-number">1000+</div>
                    <div class="stat-label">Movies Screened</div>
                </div>
                <div class="stat-item">
                    <div class="stat-number">15+</div>
                    <div class="stat-label">Years Experience</div>
                </div>
                <div class="stat-item">
                    <div class="stat-number">24/7</div>
                    <div class="stat-label">Customer Support</div>
                </div>
            </div>
        </div>

        <div class="team-section">
            <h2 class="section-title">Meet Our Team</h2>
            <div class="team-grid">
                <div class="team-member">
                    <div class="member-photo">SM</div>
                    <h3 class="member-name">Satya Manager</h3>
                    <div class="member-role">Founder & CEO</div>
                    <p class="member-bio">With over 20 years in the entertainment industry, Satya leads our vision with passion and innovation.</p>
                </div>
                <div class="team-member">
                    <div class="member-photo">AC</div>
                    <h3 class="member-name">Alex Cinema</h3>
                    <div class="member-role">Head of Operations</div>
                    <p class="member-bio">Ensuring every visit to Cinema is seamless and memorable for our valued customers.</p>
                </div>
                <div class="team-member">
                    <div class="member-photo">MF</div>
                    <h3 class="member-name">Movie Fan</h3>
                    <div class="member-role">Content Curator</div>
                    <p class="member-bio">Our film expert who handpicks the best movies to bring you diverse and exciting content.</p>
                </div>
                <div class="team-member">
                    <div class="member-photo">CS</div>
                    <h3 class="member-name">Customer Star</h3>
                    <div class="member-role">Customer Experience</div>
                    <p class="member-bio">Dedicated to making sure every customer feels valued and has an exceptional experience.</p>
                </div>
            </div>
        </div>

        <div class="about-section">
            <h2 class="section-title">Why Choose Cinema?</h2>
            <p class="about-text">
                At <strong>Cinema</strong>, we're committed to excellence in every aspect of your movie experience. 
                From our state-of-the-art projection systems and immersive sound technology to our comfortable seating 
                and premium concessions, every detail is designed with you in mind.
            </p>
            <p class="about-text">
                We believe that going to the movies should be more than just watching a film—it should be an event, 
                a memory in the making. That's why we go above and beyond to create an atmosphere where stories come 
                alive and moments become memories.
            </p>
        </div>
    </div>

    <footer>
        <div class="footer-content">
            <div class="footer-section">
                <h3>About Cinema</h3>
                <p>Your premier destination for exceptional movie experiences. We bring the magic of cinema to life with cutting-edge technology and unparalleled service.</p>
            </div>
            <div class="footer-section">
                <h3>Quick Links</h3>
                <p><a href="index.jsp">Home</a></p>
                <p><a href="Movies.jsp">Movies</a></p>
                <p><a href="About.jsp">About Us</a></p>
                <p><a href="Contact.jsp">Contact</a></p>
            </div>
            <div class="footer-section">
                <h3>Contact Info</h3>
                <p>Email: info@cinema.com</p>
                <p>Phone: +1 (555) 123-CINE</p>
                <p>Address: 123 Movie Street, Cinema City</p>
            </div>
        </div>
        <div class="footer-bottom">
            <div>© 2025 Cinema. All rights reserved.</div>
            <div>Developed By: Satya Cinema Team</div>
        </div>
    </footer>

    <script>
        // Responsive nav toggle
        const hamburger = document.getElementById("hamburger");
        const navList = document.getElementById("nav-list");
        hamburger.addEventListener("click", () => {
            hamburger.classList.toggle("active");
            navList.classList.toggle("show");
        });
    </script>
</body>
</html>