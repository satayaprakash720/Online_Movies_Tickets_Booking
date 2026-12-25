/* Cinema — shared UI behaviour (header, dropdown, hero slider, tabs, reveal) */
(function () {
    "use strict";

    /* Sticky header shadow on scroll */
    var header = document.getElementById("siteHeader");
    if (header) {
        var onScroll = function () {
            header.classList.toggle("scrolled", window.scrollY > 8);
        };
        window.addEventListener("scroll", onScroll, { passive: true });
        onScroll();
    }

    /* Mobile navigation */
    var navToggle = document.getElementById("navToggle");
    var siteNav = document.getElementById("siteNav");
    if (navToggle && siteNav) {
        var closeNav = function () {
            navToggle.classList.remove("open");
            siteNav.classList.remove("open");
            navToggle.setAttribute("aria-expanded", "false");
        };

        navToggle.addEventListener("click", function (e) {
            e.stopPropagation();
            var open = !siteNav.classList.contains("open");
            siteNav.classList.toggle("open", open);
            navToggle.classList.toggle("open", open);
            navToggle.setAttribute("aria-expanded", String(open));
        });

        siteNav.addEventListener("click", function (e) {
            if (e.target.closest("a")) {
                closeNav();
            }
        });

        document.addEventListener("click", function (e) {
            if (siteNav.classList.contains("open")
                && !siteNav.contains(e.target)
                && !navToggle.contains(e.target)) {
                closeNav();
            }
        });

        window.addEventListener("resize", function () {
            if (window.innerWidth > 1023) {
                closeNav();
            }
        });

        document.addEventListener("keydown", function (e) {
            if (e.key === "Escape") {
                closeNav();
            }
        });
    }

    /* User dropdown */
    var userMenu = document.getElementById("userMenu");
    var avatarBtn = document.getElementById("userAvatarBtn");
    if (userMenu && avatarBtn) {
        var closeMenu = function () {
            userMenu.classList.remove("open");
            avatarBtn.setAttribute("aria-expanded", "false");
        };

        avatarBtn.addEventListener("click", function (e) {
            e.stopPropagation();
            var open = !userMenu.classList.contains("open");
            userMenu.classList.toggle("open", open);
            avatarBtn.setAttribute("aria-expanded", String(open));
        });

        document.addEventListener("click", function (e) {
            if (!userMenu.contains(e.target)) {
                closeMenu();
            }
        });

        document.addEventListener("keydown", function (e) {
            if (e.key === "Escape") {
                closeMenu();
            }
        });
    }

    /* Show / hide password toggles */
    document.querySelectorAll("[data-toggle-password]").forEach(function (btn) {
        btn.addEventListener("click", function () {
            var selector = btn.getAttribute("data-toggle-password");
            var input = selector ? document.querySelector(selector) : null;
            if (!input) {
                return;
            }
            var show = input.type === "password";
            input.type = show ? "text" : "password";
            btn.textContent = show ? "Hide" : "Show";
            btn.setAttribute("aria-label", show ? "Hide password" : "Show password");
        });
    });

    /* Home hero slider */
    var hero = document.querySelector("[data-hero]");
    if (hero) {
        var slides = Array.prototype.slice.call(hero.querySelectorAll(".hero-slide"));
        if (slides.length > 1) {
            var dotsWrap = hero.querySelector("[data-hero-dots]");
            var prevBtn = hero.querySelector("[data-hero-prev]");
            var nextBtn = hero.querySelector("[data-hero-next]");
            var current = 0;
            var timer = null;

            var render = function (index) {
                current = (index + slides.length) % slides.length;
                slides.forEach(function (slide, i) {
                    slide.classList.toggle("active", i === current);
                });
                if (dotsWrap) {
                    Array.prototype.forEach.call(dotsWrap.children, function (dot, i) {
                        dot.classList.toggle("active", i === current);
                        dot.setAttribute("aria-current", i === current ? "true" : "false");
                    });
                }
            };

            var startAuto = function () {
                stopAuto();
                timer = setInterval(function () { render(current + 1); }, 5500);
            };

            var stopAuto = function () {
                if (timer) {
                    clearInterval(timer);
                    timer = null;
                }
            };

            if (dotsWrap) {
                slides.forEach(function (_, i) {
                    var dot = document.createElement("button");
                    dot.type = "button";
                    dot.setAttribute("aria-label", "Go to slide " + (i + 1));
                    dot.addEventListener("click", function () {
                        render(i);
                        startAuto();
                    });
                    dotsWrap.appendChild(dot);
                });
            }

            if (prevBtn) {
                prevBtn.addEventListener("click", function () { render(current - 1); startAuto(); });
            }
            if (nextBtn) {
                nextBtn.addEventListener("click", function () { render(current + 1); startAuto(); });
            }

            hero.addEventListener("mouseenter", stopAuto);
            hero.addEventListener("mouseleave", startAuto);

            var touchX = null;
            hero.addEventListener("touchstart", function (e) {
                touchX = e.changedTouches[0].clientX;
            }, { passive: true });
            hero.addEventListener("touchend", function (e) {
                if (touchX === null) {
                    return;
                }
                var dx = e.changedTouches[0].clientX - touchX;
                if (Math.abs(dx) > 45) {
                    render(current + (dx < 0 ? 1 : -1));
                    startAuto();
                }
                touchX = null;
            }, { passive: true });

            render(0);
            startAuto();
        }
    }

    /* Admin tabs: buttons with data-tab-target="movies|users|bookings" */
    var tabButtons = document.querySelectorAll("[data-tab-target]");
    if (tabButtons.length) {
        tabButtons.forEach(function (btn) {
            btn.addEventListener("click", function () {
                var targetId = btn.getAttribute("data-tab-target");
                tabButtons.forEach(function (b) {
                    b.classList.toggle("active", b === btn);
                    b.setAttribute("aria-selected", b === btn ? "true" : "false");
                });
                document.querySelectorAll(".tab-content").forEach(function (panel) {
                    panel.classList.toggle("active", panel.id === targetId);
                });
            });
        });
    }

    /* Reveal on scroll */
    var revealItems = document.querySelectorAll(".reveal");
    if (revealItems.length && "IntersectionObserver" in window) {
        var observer = new IntersectionObserver(function (entries) {
            entries.forEach(function (entry) {
                if (entry.isIntersecting) {
                    entry.target.classList.add("in");
                    observer.unobserve(entry.target);
                }
            });
        }, { threshold: 0.08, rootMargin: "0px 0px -30px 0px" });
        revealItems.forEach(function (item) { observer.observe(item); });
    } else {
        revealItems.forEach(function (item) { item.classList.add("in"); });
    }
})();
