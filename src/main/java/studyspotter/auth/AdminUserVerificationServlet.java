package studyspotter.auth;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet("/admin/verify-user")
public class AdminUserVerificationServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        // Make sure only admins can use this servlet
        if (!"ADMIN".equals(request.getSession().getAttribute("role"))) {
            response.sendError(
                HttpServletResponse.SC_FORBIDDEN,
                "Only administrators can change verification status."
            );
            return;
        }

        int userId;

        // Get the selected user's ID
        try {
            userId = Integer.parseInt(request.getParameter("userId"));
        } catch (Exception e) {
            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "A valid user ID is required."
            );
            return;
        }

        String action = request.getParameter("action");

        // Only allow verify or unverify
        if (!"verify".equals(action) &&
            !"unverify".equals(action)) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid verification action."
            );
            return;
        }

        try {
            boolean verified = "verify".equals(action);

            UserDAO userDAO = new UserDAO();
            boolean updated = userDAO.setVerified(userId, verified);

            if (!updated) {
                response.sendError(
                    HttpServletResponse.SC_NOT_FOUND,
                    "User not found."
                );
                return;
            }

            String message = verified
                    ? "verified"
                    : "unverified";

            response.sendRedirect(
            	    request.getContextPath()
            	    + "/pages/auth/admin-dashboard.jsp?message="
            	    + message
            	
            );

        } catch (Exception e) {
            throw new ServletException(
                "Unable to update verification status.",
                e
            );
        }
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws IOException {

        response.sendError(
            HttpServletResponse.SC_METHOD_NOT_ALLOWED,
            "Use POST to change verification status."
        );
    }
}