package studyspotter.preferences;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import studyspotter.DatabaseConnection;

// All the SQL for student preferences lives here
public class PreferencesDAO {

    // Load a student's saved preferences, or null if they haven't saved any yet
    public Preferences getPreferences(int userId) throws SQLException {
        String sql = """
            SELECT location, default_latitude, default_longitude, radius, work_style
            FROM UserPreferences
            WHERE user_id = ?
            """;

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, userId);

            try (ResultSet rs = statement.executeQuery()) {
                if (rs.next()) {
                    return new Preferences(
                        rs.getString("location"),
                        rs.getDouble("default_latitude"),
                        rs.getDouble("default_longitude"),
                        rs.getInt("radius"),
                        rs.getString("work_style")
                    );
                }
            }
        }
        return null;
    }

    // Save preferences: insert a row the first time, update it after that
    public void savePreferences(int userId, String location, Double latitude,
                                Double longitude, int radius, String workStyle)
            throws SQLException {

        String sql = """
            INSERT INTO UserPreferences
                (user_id, location, default_latitude, default_longitude, radius, work_style)
            VALUES (?, ?, ?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE
                location = VALUES(location),
                default_latitude = VALUES(default_latitude),
                default_longitude = VALUES(default_longitude),
                radius = VALUES(radius),
                work_style = VALUES(work_style)
            """;

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {

            statement.setInt(1, userId);
            statement.setString(2, location);
            statement.setObject(3, latitude);   // setObject allows null
            statement.setObject(4, longitude);
            statement.setInt(5, radius);
            statement.setString(6, workStyle);
            statement.executeUpdate();
        }
    }
}
