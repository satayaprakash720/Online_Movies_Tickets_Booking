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

/** Requires an administrator session for every admin page/servlet. */
public class AdminFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;
        HttpSession session = req.getSession(false);

        if (session != null && session.getAttribute("adminId") != null) {
            chain.doFilter(request, response);
            return;
        }

        // Everyone signs in through the single unified login page.
        res.sendRedirect(req.getContextPath() + "/login.jsp?error="
                + URLEncoder.encode("Please sign in to continue.", StandardCharsets.UTF_8)
                + "&redirect=" + URLEncoder.encode("AdminDashboardServlet", StandardCharsets.UTF_8));
    }
}
