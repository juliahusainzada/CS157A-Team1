package studyspotter.places;

import java.io.IOException;
import java.sql.SQLException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

// Handles the "Write a review" form on the spot details page
@WebServlet("/review")
public class ReviewServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // Step 1: Only logged-in students can write reviews
        HttpSession session = request.getSession(false);

        if (session == null || !"STUDENT".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/pages/login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        // Step 2: Read the form inputs
        int placeId;
        int[] scores = new int[ReviewDAO.SCORE_COLUMNS.length];
        String reviewText = request.getParameter("reviewText"); // optional

        // Step 3: Validate (every score must be a whole number from 1 to 5)
        try {
            placeId = Integer.parseInt(request.getParameter("placeId"));

            for (int i = 0; i < scores.length; i++) {
                scores[i] = Integer.parseInt(request.getParameter(ReviewDAO.SCORE_COLUMNS[i]));

                if (scores[i] < 1 || scores[i] > 5) {
                    throw new NumberFormatException();
                }
            }
        } catch (NumberFormatException e) {
            response.sendError(400, "Each score must be a number from 1 to 5.");
            return;
        }

        // Step 4: Save the review to MySQL
        try {
            new ReviewDAO().addReview(placeId, userId, scores, reviewText);
        } catch (SQLException e) {
            throw new ServletException("Unable to save review.", e);
        }

        // Step 5: Go back to the spot's reviews with a success message
        response.sendRedirect(request.getContextPath()
                + "/pages/places/place-details.jsp?placeId=" + placeId + "&reviewed=1#reviews");
    }
}
