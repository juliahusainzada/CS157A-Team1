package studyspotter.preferences;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

// A student's saved search settings (one row of the UserPreferences table)
public class Preferences {
    private String location;   // e.g. "Downtown San Jose", or null for SJSU
    private double latitude;   // only used when location is not null
    private double longitude;
    private int radius;        // miles
    private String workStyle;  // "Quiet", "Ambient" or "Collaborative"

    public Preferences(String location, double latitude, double longitude,
                       int radius, String workStyle) {
        this.location = location;
        this.latitude = latitude;
        this.longitude = longitude;
        this.radius = radius;
        this.workStyle = workStyle;
    }

    public String getLocation() {
        return location;
    }

    public double getLatitude() {
        return latitude;
    }

    public double getLongitude() {
        return longitude;
    }

    public String getWorkStyle() {
        return workStyle;
    }

    // The home page only offers 5, 10 or 15 miles, so round up to one of those
    public String getRadiusChoice() {
        if (radius <= 5) return "5";
        if (radius <= 10) return "10";
        return "15";
    }

    // Turn the preferences into a home page search, for example:
    // radius=5&noise=Quiet&location=Downtown+San+Jose&latitude=37.33&longitude=-121.88
    public String toSearchQuery() {
        // Work style picks the starting noise filter ("" means any noise level)
        String noise = "";
        if ("Quiet".equals(workStyle)) noise = "Quiet";
        if ("Ambient".equals(workStyle)) noise = "Moderate";

        String query = "radius=" + getRadiusChoice() + "&noise=" + noise;

        if (location != null) {
            query += "&location=" + URLEncoder.encode(location, StandardCharsets.UTF_8)
                   + "&latitude=" + latitude
                   + "&longitude=" + longitude;
        }
        return query;
    }
}
