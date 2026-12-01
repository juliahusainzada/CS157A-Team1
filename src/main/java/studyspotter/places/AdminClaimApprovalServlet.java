package studyspotter.places;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet("/admin/approve-claim")

public class AdminClaimApprovalServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        if (!"ADMIN".equals(request.getSession().getAttribute("role"))) {
            response.sendError(
                HttpServletResponse.SC_FORBIDDEN,
                "Only administrators can approve claims."
            );
            return;
        }

        int claimId;
        int userId;

        try {
            claimId = Integer.parseInt(request.getParameter("claimId"));
            userId = Integer.parseInt(request.getParameter("userId"));
        } catch (NumberFormatException e) {
            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid claim or user ID."
            );
            return;
        }

        try {
            boolean approved = new ClaimDAO().approveClaim(claimId);

            if (!approved) {
                response.sendError(
                    HttpServletResponse.SC_NOT_FOUND,
                    "Pending claim request not found."
                );
                return;
            }

            response.sendRedirect(
                request.getContextPath()
                + "/pages/auth/admin-user-details.jsp"
                + "?userId=" + userId
                + "&message=claim-approved"
            );

        } catch (Exception e) {
            throw new ServletException(
                "Unable to approve business claim.",
                e
            );
        }
    }
}