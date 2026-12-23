package filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

/** Requires a logged-in customer for booking pages. */
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;
        HttpSession session = req.getSession(false);

        if (session != null && session.getAttribute("userId") != null) {
            chain.doFilter(request, response);
            return;
        }

        String action = req.getParameter("action");
        if (action != null && action.startsWith("get")) {
            res.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            res.setContentType("application/json;charset=UTF-8");
            res.getWriter().print("{\"success\":false,\"message\":\"Please sign in again.\"}");
            return;
        }

        String target = req.getRequestURI();
        String query = req.getQueryString();
        if (query != null) {
            target += "?" + query;
        }
        res.sendRedirect(req.getContextPath() + "/login.jsp?redirect="
                + URLEncoder.encode(target, StandardCharsets.UTF_8));
    }
}
