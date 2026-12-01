package studyspotter.places;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

import studyspotter.DatabaseConnection;

// All the SQL for writing reviews lives here
public class ReviewDAO {

    // The seven 1-5 scores, in the same order as the Reviews table columns
    // The review form uses these same names for its inputs
    public static final String[] SCORE_COLUMNS = {
        "rating", "noise_level", "outlet_count", "seating",
        "wifi_speed", "food_quality", "ambiance"
    };

    // Save a new review, then update the spot's average scores
    // Both happen in one transaction, so they succeed or fail together
    // imageId is the review's photo in PlaceImages, or null if there is no photo
    public void addReview(int placeId, int userId, int[] scores, String reviewText,
                          Integer imageId) throws SQLException {

        String sql = """
            INSERT INTO Reviews
                (place_id, user_id, rating, noise_level, outlet_count, seating,
                 wifi_speed, food_quality, ambiance, review_text, image_id)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """;

        try (Connection connection = DatabaseConnection.getConnection()) {
            connection.setAutoCommit(false);

            try (PreparedStatement statement = connection.prepareStatement(sql)) {
                statement.setInt(1, placeId);
                statement.setInt(2, userId);

                // The seven scores fill placeholders 3 to 9
                for (int i = 0; i < scores.length; i++) {
                    statement.setInt(3 + i, scores[i]);
                }

                statement.setString(10, reviewText);
                statement.setObject(11, imageId); // setObject allows null
                statement.executeUpdate();

                updatePlaceAverages(connection, placeId);
                connection.commit();

            } catch (SQLException e) {
                // Undo the insert if anything failed
                connection.rollback();
                throw e;
            }
        }
    }

    // Recalculate a spot's average scores from all of its reviews
    // It takes the caller's connection so it runs inside the same transaction
    // The admin dashboard can call this after deleting a review
    public void updatePlaceAverages(Connection connection, int placeId)
            throws SQLException {

        // COALESCE turns "no reviews" (NULL) into 0
        String sql = """
            UPDATE Places SET
                avg_star_rating          = (SELECT COALESCE(AVG(rating), 0)       FROM Reviews WHERE place_id = ?),
                avg_noise_level          = (SELECT COALESCE(AVG(noise_level), 0)  FROM Reviews WHERE place_id = ?),
                avg_outlet_density       = (SELECT COALESCE(AVG(outlet_count), 0) FROM Reviews WHERE place_id = ?),
                avg_seating_availability = (SELECT COALESCE(AVG(seating), 0)      FROM Reviews WHERE place_id = ?),
                avg_wifi_speed           = (SELECT COALESCE(AVG(wifi_speed), 0)   FROM Reviews WHERE place_id = ?),
                avg_food_quality         = (SELECT COALESCE(AVG(food_quality), 0) FROM Reviews WHERE place_id = ?),
                avg_ambience_score       = (SELECT COALESCE(AVG(ambiance), 0)     FROM Reviews WHERE place_id = ?)
            WHERE place_id = ?
            """;

        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            // All 8 placeholders are the same place ID
            for (int i = 1; i <= 8; i++) {
                statement.setInt(i, placeId);
            }
            statement.executeUpdate();
        }
    }
}
