<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%
    String ctx = request.getContextPath();
    request.setAttribute("activeNav", "about");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>About us — Cinema</title>
    <%@ include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<%@ include file="/WEB-INF/jspf/site-header.jspf" %>

<main id="main">
    <section class="page-hero">
        <div class="container">
            <span class="eyebrow">About us</span>
            <h1>More than a movie.<br><span class="gradient-text">A place to remember.</span></h1>
            <p>Cinema brings people together on the big screen — with modern projection, immersive sound and an online booking experience that makes every visit effortless.</p>
        </div>
    </section>

    <div class="container" style="padding-bottom:72px;">
        <section class="about-story" aria-label="Our story">
            <div>
                <span class="eyebrow">Our story</span>
                <h2>Built for movie lovers, by movie lovers</h2>
                <p>From our first screening to today, our goal has stayed the same: give the local community a comfortable, welcoming place to enjoy great films together. Over the years we have grown into a favourite entertainment destination for families and friends.</p>
                <p>We keep investing in the experience — sharper projection, richer sound and a simple way to reserve your exact seat online before you arrive.</p>
                <div class="about-stats">
                    <div><strong>3</strong><span>Modern halls</span></div>
                    <div><strong>100%</strong><span>Online booking</span></div>
                    <div><strong>7 days</strong><span>Open every week</span></div>
                </div>
            </div>
            <div class="about-story-media">
                <img src="<%= ctx %>/poster/main.jpg" alt="Cinema auditorium with a large screen" loading="lazy">
            </div>
        </section>

        <section aria-labelledby="find-out-more-title" style="margin-bottom:56px;">
            <div class="section-head">
                <div>
                    <span class="eyebrow">Find out more about us</span>
                    <h2 class="section-title" id="find-out-more-title">What we've been building</h2>
                </div>
            </div>
            <div class="feature-grid">
                <div class="feature-item"><span class="tick" aria-hidden="true">✓</span><p>Provide quality entertainment to the local community.</p></div>
                <div class="feature-item"><span class="tick" aria-hidden="true">✓</span><p>Upgraded to the latest projection and sound technologies.</p></div>
                <div class="feature-item"><span class="tick" aria-hidden="true">✓</span><p>Introduced online ticket booking with live seat selection.</p></div>
                <div class="feature-item"><span class="tick" aria-hidden="true">✓</span><p>Included special screenings, private events and community film festivals.</p></div>
                <div class="feature-item"><span class="tick" aria-hidden="true">✓</span><p>Focused on excellent customer service at every visit.</p></div>
                <div class="feature-item"><span class="tick" aria-hidden="true">✓</span><p>Committed to providing a superior viewing experience.</p></div>
                <div class="feature-item"><span class="tick" aria-hidden="true">✓</span><p>Became a beloved entertainment destination for our community.</p></div>
                <div class="feature-item"><span class="tick" aria-hidden="true">✓</span><p>Continue to innovate and grow with our audience.</p></div>
            </div>
        </section>

        <section aria-labelledby="why-choose-title" style="margin-bottom:56px;">
            <div class="section-head">
                <div>
                    <span class="eyebrow">Why choose us</span>
                    <h2 class="section-title" id="why-choose-title">The Cinema difference</h2>
                </div>
            </div>
            <div class="why-grid">
                <div class="why-card">
                    <div class="why-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="2" y="4" width="20" height="14" rx="3"/><path d="M8 21h8M12 18v3"/><path d="m10 8 4 2.5L10 13z"/></svg>
                    </div>
                    <h3>User-friendly interface</h3>
                    <p>Browse movies, pick seats and pay in just a few taps — on any device.</p>
                </div>
                <div class="why-card">
                    <div class="why-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/><path d="m9 12 2 2 4-4"/></svg>
                    </div>
                    <h3>Your trusted partner</h3>
                    <p>Secure payments, verified seat prices and a booking you can rely on.</p>
                </div>
                <div class="why-card">
                    <div class="why-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/><path d="M8 10h8M8 14h5"/></svg>
                    </div>
                    <h3>Customer care</h3>
                    <p>Friendly support whenever you need help with a booking or a visit.</p>
                </div>
            </div>
        </section>

        <section aria-labelledby="best-team-members-title">
            <div class="section-head">
                <div>
                    <span class="eyebrow">Best team members</span>
                    <h2 class="section-title" id="best-team-members-title">The people behind your movie night</h2>
                    <p class="section-sub">A small, dedicated crew making sure every show runs smoothly.</p>
                </div>
            </div>
            <div class="team-grid">
                <div class="team-card">
                    <div class="team-avatar" aria-hidden="true">KT</div>
                    <h3>kty_ticket</h3>
                    <span>Ticket seller</span>
                </div>
                <div class="team-card">
                    <div class="team-avatar" aria-hidden="true">KM</div>
                    <h3>kty_Manager</h3>
                    <span>Manager</span>
                </div>
                <div class="team-card">
                    <div class="team-avatar" aria-hidden="true">ST</div>
                    <h3>spo_ticket</h3>
                    <span>Ticket seller</span>
                </div>
                <div class="team-card">
                    <div class="team-avatar" aria-hidden="true">SM</div>
                    <h3>spo_manager</h3>
                    <span>Manager</span>
                </div>
            </div>
        </section>

        <div class="cta-band">
            <div>
                <h2>Ready for your next movie night?</h2>
                <p>Browse what's showing and reserve your seats in under a minute.</p>
            </div>
            <div style="display:flex;gap:12px;flex-wrap:wrap;">
                <a href="<%= ctx %>/Movies.jsp" class="btn btn-primary btn-lg">Browse movies →</a>
                <a href="<%= ctx %>/Contact.jsp" class="btn btn-secondary btn-lg">Contact us</a>
            </div>
        </div>
    </div>
</main>

<%@ include file="/WEB-INF/jspf/site-footer.jspf" %>
</body>
</html>
