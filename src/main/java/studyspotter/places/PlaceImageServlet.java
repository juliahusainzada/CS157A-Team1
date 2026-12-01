package studyspotter.places;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.InvalidPathException;
import java.nio.file.NoSuchFileException;
import java.nio.file.Path;
import java.sql.SQLException;
import java.util.Locale;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/place-images/*")
public class PlaceImageServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        int imageId;

        try {
            String path = request.getPathInfo();
            imageId = Integer.parseInt(
                path == null || path.length() < 2 ? "" : path.substring(1)
            );

            if (imageId <= 0) {
                throw new NumberFormatException();
            }
        } catch (NumberFormatException e) {
            response.sendError(404);
            return;
        }

        PlaceImage image;

        try {
            image = new PlaceDAO().getImageById(imageId);
        } catch (SQLException e) {
            throw new ServletException("Unable to load place image.", e);
        }

        if (image == null) {
            response.sendError(404);
            return;
        }

        String directory = getServletContext().getInitParameter("uploadDirectory");

        if (directory == null || directory.isBlank()) {
            response.sendError(503, "Image storage has not been configured.");
            return;
        }

        Path base;

        try {
            Path configured = Path.of(directory.trim());
            if (!configured.isAbsolute()) {
                throw new InvalidPathException(directory, "Use an absolute path");
            }

            base = configured.toRealPath();

            if (!Files.isDirectory(base)) {
                throw new IOException("Image storage is not a directory.");
            }
        } catch (IOException | InvalidPathException e) {
            getServletContext().log("Unable to access the configured image directory.", e);
            response.sendError(503, "Image storage is unavailable.");
            return;
        }

        try {
            Path file = base.resolve(image.getFilename()).toRealPath();

            // Check the real path as well as the filename to prevent symlink escapes.
            if (image.getFilename().contains("/") || image.getFilename().contains("\\")
                    || !file.startsWith(base) || !Files.isRegularFile(file)) {
                response.sendError(404);
                return;
            }

            String filename = image.getFilename().toLowerCase(Locale.ROOT);
            String contentType;

            if (filename.endsWith(".jpg") || filename.endsWith(".jpeg")) {
                contentType = "image/jpeg";
            } else if (filename.endsWith(".png")) {
                contentType = "image/png";
            } else if (filename.endsWith(".webp")) {
                contentType = "image/webp";
            } else if (filename.endsWith(".gif")) {
                contentType = "image/gif";
            } else {
                response.sendError(404);
                return;
            }

            response.setContentType(contentType);
            response.setHeader("X-Content-Type-Options", "nosniff");
            response.setContentLengthLong(Files.size(file));

            try (InputStream input = Files.newInputStream(file)) {
                input.transferTo(response.getOutputStream());
            }
        } catch (NoSuchFileException | InvalidPathException e) {
            response.sendError(404);
        }
    }
}
