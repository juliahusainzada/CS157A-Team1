package studyspotter.places;

import java.awt.image.BufferedImage;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import java.util.UUID;

import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;
import javax.imageio.stream.MemoryCacheImageInputStream;

import jakarta.servlet.http.Part;

final class PlaceImageStorage {

    static final int MAX_PHOTOS = 3;
    static final long MAX_PHOTO_BYTES = 5L * 1024 * 1024;
    private static final long MAX_PIXELS = 20_000_000;

    private PlaceImageStorage() {
    }

    static String savePhoto(
            Part part,
            Path directory,
            List<Path> createdFiles) throws IOException {

        if (part.getSize() == 0 || part.getSize() > MAX_PHOTO_BYTES) {
            throw new IllegalArgumentException("Each photo must be between 1 byte and 5 MB.");
        }

        BufferedImage photo;
        String format;

        // Inspect the image data instead of trusting the filename or Content-Type.
        try (InputStream input = part.getInputStream();
             ImageInputStream imageInput = new MemoryCacheImageInputStream(input)) {

            Iterator<ImageReader> readers = ImageIO.getImageReaders(imageInput);

            if (!readers.hasNext()) {
                throw new IllegalArgumentException("Please upload valid JPEG or PNG photos.");
            }

            ImageReader reader = readers.next();

            try {
                reader.setInput(imageInput, true, true);
                format = reader.getFormatName().toLowerCase(Locale.ROOT);

                if (!"jpeg".equals(format) && !"png".equals(format)) {
                    throw new IllegalArgumentException("Only JPEG and PNG photos are supported.");
                }

                int width = reader.getWidth(0);
                int height = reader.getHeight(0);

                if (width <= 0 || height <= 0 || (long) width * height > MAX_PIXELS) {
                    throw new IllegalArgumentException("Each photo must be at most 20 megapixels.");
                }

                photo = reader.read(0);

                if (photo == null) {
                    throw new IllegalArgumentException("One of the photos could not be read.");
                }
            } finally {
                reader.dispose();
            }
        } catch (IOException e) {
            throw new IllegalArgumentException("One of the photos is damaged or could not be read.", e);
        }

        String extension = "jpeg".equals(format) ? ".jpg" : ".png";
        String filename = UUID.randomUUID().toString() + extension;
        Path file = directory.resolve(filename);

        // Re-encode the decoded image and never overwrite an existing file.
        try (OutputStream output = Files.newOutputStream(
                file, StandardOpenOption.CREATE_NEW, StandardOpenOption.WRITE)) {

            createdFiles.add(file);

            if (!ImageIO.write(photo, format, output)) {
                throw new IOException("Unable to encode the uploaded photo.");
            }
        }

        if (Files.size(file) > MAX_PHOTO_BYTES) {
            throw new IllegalArgumentException(
                "One of the photos exceeds 5 MB after processing. Please choose a smaller image."
            );
        }

        return filename;
    }
}
