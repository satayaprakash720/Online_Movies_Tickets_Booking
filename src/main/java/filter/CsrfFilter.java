package filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import util.Csrf;

import java.io.IOException;

/** Rejects state-changing requests that do not carry the session CSRF token. */
public class CsrfFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

        String method = req.getMethod();
        boolean stateChanging = "POST".equalsIgnoreCase(method)
                || "PUT".equalsIgnoreCase(method)
                || "DELETE".equalsIgnoreCase(method)
                || "PATCH".equalsIgnoreCase(method);

        if (stateChanging && !Csrf.isValid(req)) {
            res.setStatus(HttpServletResponse.SC_FORBIDDEN);
            res.setContentType("text/html;charset=UTF-8");
            res.getWriter().println("<!DOCTYPE html><html><head><title>Session expired</title>"
                    + "<style>body{font-family:Arial;background:#0f1624;color:#dde4ee;padding:40px;}"
                    + "a{color:#ffda00;}</style></head><body>"
                    + "<h1>Session expired or invalid request</h1>"
                    + "<p>Your security token is missing or has expired. Please go back, reload the page "
                    + "and submit the form again.</p>"
                    + "<p><a href='" + req.getContextPath() + "/index.jsp'>Return to home</a></p>"
                    + "</body></html>");
            return;
        }
        chain.doFilter(request, response);
    }
}
