package studyspotter.preferences;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Arrays;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

// Handles the form on the Preferences page
@WebServlet("/preferences")
public class PreferencesServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // Step 1: Only logged-in students have preferences
        HttpSession session = request.getSession(false);

        if (session == null || !"STUDENT".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/pages/login.jsp");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        // Step 2: Read the form inputs
        String location = request.getParameter("location");
        String radius = request.getParameter("radius");
        String workStyle = request.getParameter("workStyle");
        Double latitude = null;
        Double longitude = null;

        // Step 3: Validate (only allow the choices shown on the form)
        if (!Arrays.asList("5", "10", "15").contains(radius)
                || !Arrays.asList("Quiet", "Ambient", "Collaborative").contains(workStyle)) {
            response.sendError(400, "Invalid radius or work style.");
            return;
        }

        if (location == null || location.isBlank()) {
            // A blank location means "search around SJSU", so save no location
            location = null;
        } else {
            location = location.trim();

            // The page looks up the city or ZIP and sends its coordinates
            try {
                latitude = Double.parseDouble(request.getParameter("latitude"));
                longitude = Double.parseDouble(request.getParameter("longitude"));

                if (location.length() > 255
                        || latitude < -90 || latitude > 90
                        || longitude < -180 || longitude > 180) {
                    throw new NumberFormatException();
                }
            } catch (NumberFormatException | NullPointerException e) {
                response.sendError(400, "Please enter a valid city or ZIP.");
                return;
            }
        }

        // Step 4: Save the preferences to MySQL
        try {
            new PreferencesDAO().savePreferences(
                userId, location, latitude, longitude, Integer.parseInt(radius), workStyle
            );
        } catch (SQLException e) {
            throw new ServletException("Unable to save preferences.", e);
        }

        // Step 5: Go back to the Preferences page with a success message
        response.sendRedirect(request.getContextPath() + "/pages/preferences.jsp?saved=1");
    }
}
