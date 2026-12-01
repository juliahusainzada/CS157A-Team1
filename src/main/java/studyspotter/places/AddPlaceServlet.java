package studyspotter.places;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.InvalidPathException;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collection;
import java.util.List;
import java.util.Set;
import java.util.HashSet;

import jakarta.servlet.ServletException;
import java.sql.SQLException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

@WebServlet("/add-place")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 5L * 1024 * 1024,
    maxRequestSize = 16L * 1024 * 1024
)
public class AddPlaceServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // Step 1: Check whether the user is logged in
        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("email") == null) {
            response.sendRedirect(
                request.getContextPath() + "/pages/login.jsp"
            );
            return;
        }

        Collection<Part> parts;

        try {
            parts = request.getParts();
        } catch (IllegalStateException e) {
            showUploadError(
                request, response,
                "Upload at most 3 photos, no larger than 5 MB each."
            );
            return;
        } catch (ServletException e) {
            showUploadError(
                request, response,
                "The upload could not be read. Please select your photos again."
            );
            return;
        }

        try {
            processSubmission(request, response, session, parts);
        } finally {
            for (Part part : parts) {
                try {
                    part.delete();
                } catch (IOException e) {
                    getServletContext().log("Unable to remove a temporary upload.", e);
                }
            }
        }
    }

    private void processSubmission(
            HttpServletRequest request,
            HttpServletResponse response,
            HttpSession session,
            Collection<Part> parts) throws ServletException, IOException {

        // Step 2: Retrieve form inputs
        String name = request.getParameter("name");
        String category = request.getParameter("category");
        String address = request.getParameter("address");
        String latitudeInput = request.getParameter("latitude");
        String longitudeInput = request.getParameter("longitude");

        String[] amenities = request.getParameterValues("amenities");

        // Step 3: Validate required fields
        if (name == null || name.trim().isEmpty()
                || category == null || category.trim().isEmpty()
                || address == null || address.trim().isEmpty()) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Please complete all required fields."
            );
            return;
        }

        name = name.trim();
        address = address.trim();

        if (name.length() > 255 || address.length() > 255) {
            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Name or address is too long."
            );
            return;
        }

        // Step 4: Validate category
        Set<String> validCategories = new HashSet<>(
            Arrays.asList("Cafe", "Library", "Park", "Classroom")
        );

        if (!validCategories.contains(category)) {
            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid category."
            );
            return;
        }

        // Step 5: Validate coordinates
        double latitude;
        double longitude;

        try {
            latitude = Double.parseDouble(latitudeInput);
            longitude = Double.parseDouble(longitudeInput);

            if (!Double.isFinite(latitude)
                    || !Double.isFinite(longitude)
                    || latitude < -90 || latitude > 90
                    || longitude < -180 || longitude > 180) {

                throw new NumberFormatException();
            }

        } catch (NumberFormatException | NullPointerException e) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Please select a valid location on the map."
            );
            return;
        }

        // Step 6: Validate selected amenity IDs
        Set<Integer> amenityIds = new HashSet<>();

        if (amenities != null) {
            try {
                for (String amenity : amenities) {
                    int id = Integer.parseInt(amenity);

                    if (id <= 0) {
                        throw new NumberFormatException();
                    }

                    amenityIds.add(id);
                }

            } catch (NumberFormatException e) {
                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid amenity selection."
                );
                return;
            }
        }

        // Step 7: Validate and store the optional photos.
        List<Part> photos = new ArrayList<>();

        for (Part part : parts) {
            if ("images".equals(part.getName())
                    && part.getSubmittedFileName() != null
                    && !part.getSubmittedFileName().isBlank()) {
                photos.add(part);
            }
        }

        if (photos.size() > PlaceImageStorage.MAX_PHOTOS) {
            showUploadError(request, response, "Please choose no more than 3 photos.");
            return;
        }

        List<Path> createdFiles = new ArrayList<>();
        List<String> imageFilenames = new ArrayList<>();
        boolean saved = false;
        PlaceDAO placeDAO = new PlaceDAO();

        try {
            if (!photos.isEmpty()) {
                String directory = getServletContext().getInitParameter("uploadDirectory");

                if (directory == null || directory.isBlank()) {
                    throw new IOException("Image storage has not been configured.");
                }

                Path configured = Path.of(directory.trim());

                if (!configured.isAbsolute()) {
                    throw new IOException("The upload directory must be an absolute path.");
                }

                Path uploadDirectory = configured.toRealPath();

                if (!Files.isDirectory(uploadDirectory) || !Files.isWritable(uploadDirectory)) {
                    throw new IOException("The upload directory is not writable.");
                }

                for (Part photo : photos) {
                    imageFilenames.add(PlaceImageStorage.savePhoto(photo, uploadDirectory, createdFiles));
                }
            }

            // Step 8: Commit the place, amenities, and image records together.
            placeDAO.addPlace(
                name,
                category,
                address,
                latitude,
                longitude,
                amenityIds,
                imageFilenames
            );
            saved = true;

        } catch (InvalidPathException e) {
            getServletContext().log("The upload directory is invalid.", e);
            showUploadError(
                request, response,
                "Photo storage is unavailable. Please try again or submit without photos."
            );
        } catch (IllegalArgumentException e) {
            showUploadError(request, response, e.getMessage());
        } catch (IOException e) {
            getServletContext().log("Unable to save study spot photos.", e);
            showUploadError(
                request, response,
                "Photos could not be saved. Please try again or submit without photos."
            );
        } catch (SQLException e) {
            // Check whether the location is a duplicate
            if (e.getMessage() != null
                    && e.getMessage().startsWith("Duplicate spot found:")) {

                // Store the duplicate message in the user's session
                session.setAttribute(
                    "duplicateMessage",
                    e.getMessage()
                );

                // Redirect back to the Add a Spot form
                response.sendRedirect(
                    request.getContextPath() + "/pages/places/add-place.jsp"
                );

            } else {
                throw new ServletException(
                    "Unable to add study spot.", e
                );
            }
        } finally {
            if (!saved) {
                for (Path file : createdFiles) {
                    try {
                        Files.deleteIfExists(file);
                    } catch (IOException e) {
                        getServletContext().log("Unable to remove a photo after a failed submission.", e);
                    }
                }
            }
        }

        if (saved) {
            response.sendRedirect(
                request.getContextPath() + "/index.jsp?added=1"
            );
        }
    }

    private void showUploadError(
            HttpServletRequest request,
            HttpServletResponse response,
            String message) throws IOException {

        request.getSession().setAttribute("uploadError", message);
        response.sendRedirect(request.getContextPath() + "/pages/places/add-place.jsp");
    }
}
