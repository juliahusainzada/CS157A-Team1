package studyspotter;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/report")
public class ReportServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        // Check whether user is logged in
        HttpSession session = request.getSession(false);

        if (session == null ||
                !(session.getAttribute("userId") instanceof Integer)) {
            response.sendRedirect(
                request.getContextPath() + "/pages/login.jsp"
            );
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        // Retrieve and validate form inputs
        // A spot report sends a placeId. A review report also sends a reviewId
        String reason = request.getParameter("reason");
        int placeId;
        Integer reviewId = null; // stays null for a spot report

        try {
            placeId = Integer.parseInt(request.getParameter("placeId"));

            if (request.getParameter("reviewId") != null) {
                reviewId = Integer.parseInt(request.getParameter("reviewId"));
            }

            if (placeId <= 0 || (reviewId != null && reviewId <= 0) || reason == null ||
                    reason.isBlank() || reason.length() > 255) {
                response.sendError(400, "Invalid report information.");
                return;
            }

        } catch (NumberFormatException e) {
            response.sendError(400, "Invalid place ID.");
            return;
        }

        // Insert report into MySQL
        String sql = """
            INSERT INTO Reports
                (reporter_id, place_id, review_id, reason, status)
            VALUES (?, ?, ?, ?, 'Open')
            """;

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            // A report targets one thing: the review if there is one, otherwise the spot
            statement.setInt(1, userId);
            statement.setObject(2, reviewId == null ? placeId : null);
            statement.setObject(3, reviewId);
            statement.setString(4, reason.trim());

            statement.executeUpdate();

            // Go back to where the report was made
            if (reviewId == null) {
                response.sendRedirect(
                    request.getContextPath() + "/index.jsp?reported=1"
                );
            } else {
                response.sendRedirect(request.getContextPath()
                    + "/pages/places/place-details.jsp?placeId=" + placeId + "&reported=1#reviews");
            }

        } catch (SQLException e) {
            throw new ServletException("Unable to submit report.", e);
        }
    }
}