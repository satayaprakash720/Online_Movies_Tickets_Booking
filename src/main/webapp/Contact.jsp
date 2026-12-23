<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ page import="util.Csrf, util.Validation" %>
<%
    // Logged-in customer info (session attributes are set by LoginServlet).
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    String userEmail = (String) session.getAttribute("userEmail");

    String csrfToken = Csrf.token(request.getSession());
    String message = (String) request.getAttribute("message");
    String messageType = (String) request.getAttribute("messageType");
    String formName = request.getParameter("name") != null ? request.getParameter("name")
            : (userName != null ? userName : "");
    String formEmail = request.getParameter("email") != null ? request.getParameter("email")
            : (userEmail != null ? userEmail : "");
    String formSubject = request.getParameter("subject") != null ? request.getParameter("subject") : "";
    String formMessage = request.getParameter("message") != null ? request.getParameter("message") : "";
    String ctx = request.getContextPath();
    request.setAttribute("activeNav", "contact");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Contact — Cinema</title>
    <%@ include file="/WEB-INF/jspf/head.jspf" %>
</head>
<body>
<%@ include file="/WEB-INF/jspf/site-header.jspf" %>

<main id="main">
    <section class="page-hero">
        <div class="container">
            <span class="eyebrow">Contact</span>
            <h1>We'd love to <span class="gradient-text">hear from you</span></h1>
            <p>Whether you're curious about our cinemas, love our service, or have feedback for us — send us a message and we'll get back to you soon.</p>
        </div>
    </section>

    <div class="container" style="padding-bottom:72px;">
        <% if (message != null) { %>
            <div class="alert <%= "success".equals(messageType) ? "alert-success" : "alert-error" %>" role="<%= "success".equals(messageType) ? "status" : "alert" %>">
                <%= Validation.escapeHtml(message) %>
            </div>
        <% } %>

        <div class="contact-layout">
            <div class="contact-info-stack">
                <div class="info-tile">
                    <div class="tile-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72c.12.96.36 1.9.7 2.81a2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45c.91.34 1.85.58 2.81.7A2 2 0 0 1 22 16.92z"/></svg>
                    </div>
                    <div>
                        <small>Customer relations hotline</small>
                        <strong>09-786335921</strong>
                        <p>Every day, 9:00 AM – 9:00 PM</p>
                    </div>
                </div>

                <div class="info-tile">
                    <div class="tile-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"/><circle cx="12" cy="10" r="3"/></svg>
                    </div>
                    <div>
                        <small>Visit our cinema</small>
                        <strong>Cinema (Kanthayar)</strong>
                        <p>Kanthayar, Sein Gay Har, North Okkalapa, Yangon · 09-777207601</p>
                    </div>
                </div>

                <div class="info-tile">
                    <div class="tile-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M18 2h-3a5 5 0 0 0-5 5v3H7v4h3v8h4v-8h3l1-4h-4V7a1 1 0 0 1 1-1h3z"/></svg>
                    </div>
                    <div>
                        <small>Our social page</small>
                        <strong>Coming soon</strong>
                        <p>No social pages available yet — stay tuned.</p>
                    </div>
                </div>
            </div>

            <section class="card contact-form-card" aria-labelledby="contact-form-title">
                <h2 id="contact-form-title">Send us a message</h2>
                <p>Fill in the form and our team will reply as soon as possible.</p>

                <form method="post" action="<%= ctx %>/ContactServlet">
                    <input type="hidden" name="csrfToken" value="<%= Validation.escapeHtml(csrfToken) %>">

                    <div class="form-row-2">
                        <div class="form-group">
                            <label for="name">Name *</label>
                            <input id="name" name="name" type="text" required maxlength="120"
                                   value="<%= Validation.escapeHtml(formName) %>"
                                   <%= userName != null ? "readonly" : "" %>>
                        </div>
                        <div class="form-group">
                            <label for="email">Email *</label>
                            <input id="email" name="email" type="email" required maxlength="190"
                                   value="<%= Validation.escapeHtml(formEmail) %>"
                                   <%= userEmail != null ? "readonly" : "" %>>
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="subject">Subject *</label>
                        <input id="subject" name="subject" type="text" required maxlength="200"
                               placeholder="How can we help?"
                               value="<%= Validation.escapeHtml(formSubject) %>">
                    </div>

                    <div class="form-group">
                        <label for="message">Message *</label>
                        <textarea id="message" name="message" required maxlength="4000"
                                  placeholder="Write your message here…"><%= Validation.escapeHtml(formMessage) %></textarea>
                    </div>

                    <button type="submit" class="btn btn-primary btn-lg btn-block">Send your message</button>
                </form>
            </section>
        </div>

        <section aria-labelledby="cinema-title">
            <div class="section-head">
                <div>
                    <span class="eyebrow">Our venue</span>
                    <h2 class="section-title" id="cinema-title">Cinema (Kanthayar)</h2>
                    <p class="section-sub">A comfortable, modern big-screen experience in the heart of North Okkalapa.</p>
                </div>
                <span class="chip">📍 Kanthayar, Sein Gay Har, North Okkalapa, Yangon</span>
            </div>
            <div class="halls-grid">
                <div class="hall-card">
                    <img src="<%= ctx %>/poster/hall1.webp" alt="Cinema hall 1" loading="lazy">
                    <span>Hall 1</span>
                </div>
                <div class="hall-card">
                    <img src="<%= ctx %>/poster/hall2.webp" alt="Cinema hall 2" loading="lazy">
                    <span>Hall 2</span>
                </div>
                <div class="hall-card">
                    <img src="<%= ctx %>/poster/hall3.jpg" alt="Cinema hall 3" loading="lazy">
                    <span>Hall 3</span>
                </div>
            </div>
        </section>
    </div>
</main>

<%@ include file="/WEB-INF/jspf/site-footer.jspf" %>
</body>
</html>
