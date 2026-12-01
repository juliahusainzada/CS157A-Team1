CREATE DATABASE IF NOT EXISTS `studyspotter`
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE `studyspotter`;

CREATE TABLE IF NOT EXISTS `Users` (
    user_id INT NOT NULL AUTO_INCREMENT,
    email VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    status ENUM('Active', 'Banned') NOT NULL DEFAULT 'Active',
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id),
    UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `Student` (
    user_id INT NOT NULL,
    student_id VARCHAR(50),
    institution VARCHAR(255) NOT NULL,
    PRIMARY KEY (user_id),
    CONSTRAINT fk_student_user
        FOREIGN KEY (user_id) REFERENCES `Users` (user_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `Owner` (
    user_id INT NOT NULL,
    certification VARCHAR(255),
    business_name VARCHAR(255) NOT NULL,
    PRIMARY KEY (user_id),
    CONSTRAINT fk_owner_user
        FOREIGN KEY (user_id) REFERENCES `Users` (user_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE IF NOT EXISTS `Admin` (
    user_id INT NOT NULL,
    access_level VARCHAR(50) NOT NULL DEFAULT 'Moderator',
    PRIMARY KEY (user_id),
    CONSTRAINT fk_admin_user
        FOREIGN KEY (user_id) REFERENCES `Users` (user_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `UserPreferences` (
    user_id INT NOT NULL,
    location VARCHAR(255),
    work_style VARCHAR(50) NOT NULL,
    radius INT NOT NULL DEFAULT 5,
    default_latitude DECIMAL(10, 8),
    default_longitude DECIMAL(11, 8),
    pref_cafe BOOLEAN NOT NULL DEFAULT TRUE,
    pref_library BOOLEAN NOT NULL DEFAULT TRUE,
    pref_park BOOLEAN NOT NULL DEFAULT FALSE,
    pref_classroom BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (user_id),
    CONSTRAINT fk_preferences_student
        FOREIGN KEY (user_id) REFERENCES `Student` (user_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_preferences_radius CHECK (radius > 0),
    CONSTRAINT chk_preferences_latitude CHECK (
        default_latitude IS NULL OR default_latitude BETWEEN -90 AND 90
    ),
    CONSTRAINT chk_preferences_longitude CHECK (
        default_longitude IS NULL OR default_longitude BETWEEN -180 AND 180
    )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `Places` (
    place_id INT NOT NULL AUTO_INCREMENT,
    owner_user_id INT,
    category VARCHAR(50) NOT NULL,
    name VARCHAR(255) NOT NULL,
    address VARCHAR(255) NOT NULL,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    avg_star_rating DECIMAL(3, 2) NOT NULL DEFAULT 0.00,
    avg_noise_level DECIMAL(3, 2) NOT NULL DEFAULT 0.00,
    avg_outlet_density DECIMAL(3, 2) NOT NULL DEFAULT 0.00,
    avg_seating_availability DECIMAL(3, 2) NOT NULL DEFAULT 0.00,
    avg_wifi_speed DECIMAL(3, 2) NOT NULL DEFAULT 0.00,
    avg_food_quality DECIMAL(3, 2) NOT NULL DEFAULT 0.00,
    avg_ambience_score DECIMAL(3, 2) NOT NULL DEFAULT 0.00,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (place_id),
    CONSTRAINT fk_places_owner
        FOREIGN KEY (owner_user_id) REFERENCES `Owner` (user_id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_places_latitude CHECK (latitude BETWEEN -90 AND 90),
    CONSTRAINT chk_places_longitude CHECK (longitude BETWEEN -180 AND 180),
    CONSTRAINT chk_places_star_rating CHECK (avg_star_rating BETWEEN 0 AND 5),
    CONSTRAINT chk_places_noise_rating CHECK (avg_noise_level BETWEEN 0 AND 5),
    CONSTRAINT chk_places_outlet_rating CHECK (avg_outlet_density BETWEEN 0 AND 5),
    CONSTRAINT chk_places_seating_rating CHECK (avg_seating_availability BETWEEN 0 AND 5),
    CONSTRAINT chk_places_wifi_rating CHECK (avg_wifi_speed BETWEEN 0 AND 5),
    CONSTRAINT chk_places_food_rating CHECK (avg_food_quality BETWEEN 0 AND 5),
    CONSTRAINT chk_places_ambience_rating CHECK (avg_ambience_score BETWEEN 0 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `PlaceImages` (
    image_id INT NOT NULL AUTO_INCREMENT,
    place_id INT NOT NULL,
    filename VARCHAR(255) NOT NULL,
    caption VARCHAR(255),
    display_order INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (image_id),
    KEY idx_place_images_order (place_id, display_order, image_id),
    CONSTRAINT fk_place_images_place
        FOREIGN KEY (place_id) REFERENCES `Places` (place_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `Amenities` (
    amenity_id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    PRIMARY KEY (amenity_id),
    UNIQUE KEY uq_amenities_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `PlaceAmenities` (
    place_id INT NOT NULL,
    amenities_id INT NOT NULL,
    PRIMARY KEY (place_id, amenities_id),
    CONSTRAINT fk_place_amenities_place
        FOREIGN KEY (place_id) REFERENCES `Places` (place_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_place_amenities_amenity
        FOREIGN KEY (amenities_id) REFERENCES `Amenities` (amenity_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `Reviews` (
    review_id INT NOT NULL AUTO_INCREMENT,
    place_id INT NOT NULL,
    user_id INT NOT NULL,
    rating TINYINT NOT NULL,
    noise_level TINYINT NOT NULL,
    outlet_count TINYINT NOT NULL,
    seating TINYINT NOT NULL,
    wifi_speed TINYINT NOT NULL,
    food_quality TINYINT NOT NULL,
    ambiance TINYINT NOT NULL,
    review_text TEXT,
    image_id INT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (review_id),
    CONSTRAINT fk_reviews_image
        FOREIGN KEY (image_id) REFERENCES `PlaceImages` (image_id)
        ON DELETE SET NULL,
    CONSTRAINT fk_reviews_place
        FOREIGN KEY (place_id) REFERENCES `Places` (place_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_reviews_user
        FOREIGN KEY (user_id) REFERENCES `Student` (user_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_reviews_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT chk_reviews_noise CHECK (noise_level BETWEEN 1 AND 5),
    CONSTRAINT chk_reviews_outlets CHECK (outlet_count BETWEEN 1 AND 5),
    CONSTRAINT chk_reviews_seating CHECK (seating BETWEEN 1 AND 5),
    CONSTRAINT chk_reviews_wifi CHECK (wifi_speed BETWEEN 1 AND 5),
    CONSTRAINT chk_reviews_food CHECK (food_quality BETWEEN 1 AND 5),
    CONSTRAINT chk_reviews_ambiance CHECK (ambiance BETWEEN 1 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `MenuItems` (
    menu_item_id INT NOT NULL AUTO_INCREMENT,
    place_id INT NOT NULL,
    name VARCHAR(255) NOT NULL,
    price DECIMAL(8, 2),
    description TEXT,
    dietary_flags VARCHAR(255),
    PRIMARY KEY (menu_item_id),
    CONSTRAINT fk_menu_items_place
        FOREIGN KEY (place_id) REFERENCES `Places` (place_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


CREATE TABLE IF NOT EXISTS `ClaimRequests` (
    claim_id INT NOT NULL AUTO_INCREMENT,
    user_id INT NOT NULL,
    place_id INT NOT NULL,
    verification_document_url VARCHAR(500),
    status VARCHAR(30) NOT NULL DEFAULT 'Pending',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (claim_id),
    CONSTRAINT fk_claims_owner
        FOREIGN KEY (user_id) REFERENCES `Owner` (user_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_claims_place
        FOREIGN KEY (place_id) REFERENCES `Places` (place_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `SavedPlaces` (
    user_id INT NOT NULL,
    place_id INT NOT NULL,
    saved_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, place_id),
    CONSTRAINT fk_saved_places_student
        FOREIGN KEY (user_id) REFERENCES `Student` (user_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_saved_places_place
        FOREIGN KEY (place_id) REFERENCES `Places` (place_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `Reports` (
    report_id INT NOT NULL AUTO_INCREMENT,
    reporter_id INT NOT NULL,
    reason VARCHAR(255) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'Open',
    place_id INT,
    review_id INT,
    target_user_id INT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (report_id),
    CONSTRAINT fk_reports_reporter
        FOREIGN KEY (reporter_id) REFERENCES `Users` (user_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_reports_place
        FOREIGN KEY (place_id) REFERENCES `Places` (place_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_reports_review
        FOREIGN KEY (review_id) REFERENCES `Reviews` (review_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_reports_target_user
        FOREIGN KEY (target_user_id) REFERENCES `Users` (user_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;




-- 30 users: 10 students, 10 owners, 10 admins
INSERT INTO Users
(user_id, email, password_hash, status, is_verified)
VALUES
(1, 'maya.chen@sjsu.edu', 'hash001', 'Active', TRUE),
(2, 'liam.garcia@sjsu.edu', 'hash002', 'Active', TRUE),
(3, 'sofia.patel@sjsu.edu', 'hash003', 'Active', TRUE),
(4, 'noah.kim@sjsu.edu', 'hash004', 'Active', TRUE),
(5, 'emma.wilson@sjsu.edu', 'hash005', 'Active', TRUE),
(6, 'ethan.lee@sjsu.edu', 'hash006', 'Active', TRUE),
(7, 'ava.martinez@sjsu.edu', 'hash007', 'Active', TRUE),
(8, 'oliver.brown@sjsu.edu', 'hash008', 'Active', TRUE),
(9, 'mia.davis@sjsu.edu', 'hash009', 'Active', TRUE),
(10, 'james.thompson@sjsu.edu', 'hash010', 'Active', TRUE),

(11, 'owner1@voyagercoffee.com', 'hash011', 'Active', TRUE),
(12, 'owner2@academiccoffee.com', 'hash012', 'Active', TRUE),
(13, 'owner3@peets.com', 'hash013', 'Active', TRUE),
(14, 'owner4@philzcoffee.com', 'hash014', 'Active', TRUE),
(15, 'owner5@librarycafe.com', 'hash015', 'Active', TRUE),
(16, 'owner6@sevenleaves.com', 'hash016', 'Active', TRUE),
(17, 'owner7@chromaticcoffee.com', 'hash017', 'Active', TRUE),
(18, 'owner8@storyroad.com', 'hash018', 'Active', TRUE),
(19, 'owner9@spartanmarket.com', 'hash019', 'Active', TRUE),
(20, 'owner10@campusspot.com', 'hash020', 'Active', TRUE),

(21, 'admin1@studyspotter.com', 'hash021', 'Active', TRUE),
(22, 'admin2@studyspotter.com', 'hash022', 'Active', TRUE),
(23, 'admin3@studyspotter.com', 'hash023', 'Active', TRUE),
(24, 'admin4@studyspotter.com', 'hash024', 'Active', TRUE),
(25, 'admin5@studyspotter.com', 'hash025', 'Active', TRUE),
(26, 'admin6@studyspotter.com', 'hash026', 'Active', TRUE),
(27, 'admin7@studyspotter.com', 'hash027', 'Active', TRUE),
(28, 'admin8@studyspotter.com', 'hash028', 'Active', TRUE),
(29, 'admin9@studyspotter.com', 'hash029', 'Active', TRUE),
(30, 'admin10@studyspotter.com', 'hash030', 'Active', TRUE);

INSERT INTO Student
(user_id, student_id, institution)
VALUES
(1, '100000001', 'San Jose State University'),
(2, '100000002', 'San Jose State University'),
(3, '100000003', 'San Jose State University'),
(4, '100000004', 'San Jose State University'),
(5, '100000005', 'San Jose State University'),
(6, '100000006', 'San Jose State University'),
(7, '100000007', 'San Jose State University'),
(8, '100000008', 'San Jose State University'),
(9, '100000009', 'San Jose State University'),
(10, '100000010', 'San Jose State University');

INSERT INTO Owner
(user_id, certification, business_name)
VALUES
(11, 'Business License', 'Voyager Craft Coffee'),
(12, 'Business License', 'Academic Coffee'),
(13, 'Business License', 'Peets Coffee'),
(14, 'Business License', 'Philz Coffee'),
(15, 'Business License', 'Library Cafe'),
(16, 'Business License', '7 Leaves Cafe'),
(17, 'Business License', 'Chromatic Coffee'),
(18, 'Business License', 'Story Road Coffee'),
(19, 'Business License', 'Spartan Market'),
(20, 'Business License', 'Campus Spot Cafe');

INSERT INTO Admin
(user_id, access_level)
VALUES
(21, 'Moderator'),
(22, 'Moderator'),
(23, 'Senior Moderator'),
(24, 'Administrator'),
(25, 'Moderator'),
(26, 'Moderator'),
(27, 'Administrator'),
(28, 'Moderator'),
(29, 'Senior Moderator'),
(30, 'Administrator');

INSERT INTO UserPreferences
(user_id, location, work_style, radius, default_latitude,
 default_longitude, pref_cafe, pref_library, pref_park, pref_classroom)
VALUES
(1, 'Downtown San Jose', 'Quiet', 5, 37.3352, -121.8811, TRUE, TRUE, FALSE, FALSE),
(2, 'SJSU Campus', 'Collaborative', 3, 37.3352, -121.8811, TRUE, FALSE, FALSE, TRUE),
(3, 'Japantown San Jose', 'Quiet', 8, 37.3480, -121.8947, TRUE, TRUE, TRUE, FALSE),
(4, 'Willow Glen', 'Quiet', 10, 37.3060, -121.9000, TRUE, FALSE, TRUE, FALSE),
(5, 'Santa Clara', 'Collaborative', 12, 37.3541, -121.9552, TRUE, TRUE, FALSE, TRUE),
(6, 'Milpitas', 'Quiet', 15, 37.4323, -121.8996, FALSE, TRUE, TRUE, FALSE),
(7, 'Campbell', 'Collaborative', 10, 37.2872, -121.9500, TRUE, FALSE, TRUE, FALSE),
(8, 'Downtown San Jose', 'Quiet', 5, 37.3352, -121.8811, FALSE, TRUE, FALSE, TRUE),
(9, 'Sunnyvale', 'Collaborative', 15, 37.3688, -122.0363, TRUE, FALSE, FALSE, TRUE),
(10, 'Mountain View', 'Quiet', 20, 37.3861, -122.0839, TRUE, TRUE, TRUE, FALSE);

INSERT INTO Places
(owner_user_id, category, name, address, latitude, longitude,
 avg_star_rating, avg_noise_level, avg_outlet_density,
 avg_seating_availability, avg_wifi_speed, avg_food_quality,
 avg_ambience_score)
VALUES
(11, 'Cafe', 'Voyager Craft Coffee', '87 N San Pedro Street, San Jose', 37.3390, -121.8940, 4.7, 2, 5, 4, 5, 5, 5),
(12, 'Cafe', 'Academic Coffee', '499 S 2nd Street, San Jose', 37.3300, -121.8810, 4.3, 3, 4, 4, 5, 5, 4),
(13, 'Cafe', 'Peets Coffee Santana Row', '3055 Olin Avenue, San Jose', 37.3218, -121.9470, 4.2, 3, 3, 4, 5, 4, 4),
(14, 'Cafe', 'Philz Coffee Willow Glen', '1100 Lincoln Avenue, San Jose', 37.3050, -121.9000, 4.5, 2, 3, 4, 5, 5, 5),
(15, 'Library', 'Dr. Martin Luther King Jr. Library', '150 E San Fernando Street, San Jose', 37.3354, -121.8850, 4.8, 1, 5, 5, 5, 1, 5),
(16, 'Cafe', '7 Leaves Cafe', '375 Santana Row, San Jose', 37.3210, -121.9480, 4.4, 3, 3, 4, 4, 5, 4),
(17, 'Cafe', 'Chromatic Coffee Co.', '460 Lincoln Avenue, San Jose', 37.3060, -121.9005, 4.6, 2, 4, 4, 5, 5, 5),
(18, 'Cafe', 'Story Road Coffee', '2051 Story Road, San Jose', 37.3290, -121.8370, 4.1, 3, 3, 3, 4, 4, 4),
(19, 'Classroom', 'SJSU Student Union', '211 S 9th Street, San Jose', 37.3350, -121.8800, 4.4, 2, 5, 5, 5, 1, 4),
(20, 'Park', 'Municipal Rose Garden', 'Naglee Avenue, San Jose', 37.3330, -121.9280, 4.6, 1, 1, 4, 2, 1, 5);

INSERT INTO Amenities
(name, category)
VALUES
('Free Wi-Fi', 'Infrastructure'),
('Power Outlets', 'Infrastructure'),
('Quiet Zone', 'Environment'),
('Outdoor Seating', 'Environment'),
('Study Tables', 'Infrastructure'),
('Coffee', 'Food/Drink'),
('Tea', 'Food/Drink'),
('Printing', 'Infrastructure'),
('Whiteboards', 'Infrastructure'),
('Natural Lighting', 'Environment');

INSERT INTO Reviews
(place_id, user_id, rating, noise_level, outlet_count, seating,
 wifi_speed, food_quality, ambiance, review_text)
VALUES
(1, 1, 5, 2, 5, 4, 5, 5, 5, 'Great coffee and plenty of outlets.'),
(2, 2, 4, 3, 4, 4, 5, 5, 4, 'Good study environment during the afternoon.'),
(3, 3, 4, 3, 3, 4, 5, 4, 4, 'Comfortable location with reliable Wi-Fi.'),
(4, 4, 5, 2, 3, 4, 5, 5, 5, 'Relaxed atmosphere and good seating.'),
(5, 5, 5, 1, 5, 5, 5, 1, 5, 'Excellent quiet place for studying.'),
(6, 6, 4, 3, 3, 4, 4, 5, 4, 'Good drinks and a moderate noise level.'),
(7, 7, 5, 2, 4, 4, 5, 5, 5, 'One of my favorite places to work.'),
(8, 8, 4, 3, 3, 3, 4, 4, 4, 'Decent study spot with available seating.'),
(9, 9, 5, 2, 5, 5, 5, 1, 4, 'Lots of tables and convenient outlets.'),
(10, 10, 4, 1, 1, 4, 2, 1, 5, 'Peaceful outdoor location.');

-- Derive all place averages from the reviews inserted above.
-- Places without reviews use 0, matching ReviewDAO.updatePlaceAverages.
UPDATE Places p
LEFT JOIN (
    SELECT place_id,
           AVG(rating) AS star_rating,
           AVG(noise_level) AS noise_level,
           AVG(outlet_count) AS outlet_density,
           AVG(seating) AS seating_availability,
           AVG(wifi_speed) AS wifi_speed,
           AVG(food_quality) AS food_quality,
           AVG(ambiance) AS ambience_score
    FROM Reviews
    GROUP BY place_id
) r ON r.place_id = p.place_id
SET p.avg_star_rating = COALESCE(r.star_rating, 0),
    p.avg_noise_level = COALESCE(r.noise_level, 0),
    p.avg_outlet_density = COALESCE(r.outlet_density, 0),
    p.avg_seating_availability = COALESCE(r.seating_availability, 0),
    p.avg_wifi_speed = COALESCE(r.wifi_speed, 0),
    p.avg_food_quality = COALESCE(r.food_quality, 0),
    p.avg_ambience_score = COALESCE(r.ambience_score, 0);

INSERT INTO MenuItems
(place_id, name, price, description, dietary_flags)
VALUES
(1, 'Cold Brew', 5.25, 'Cold brewed coffee', 'Vegan'),
(1, 'Almond Croissant', 4.75, 'Fresh almond pastry', 'Vegetarian'),
(2, 'Latte', 5.50, 'Espresso with steamed milk', 'Vegetarian'),
(2, 'Blueberry Muffin', 3.75, 'Fresh blueberry muffin', 'Vegetarian'),
(3, 'Iced Coffee', 4.95, 'House iced coffee', 'Vegan'),
(4, 'Philtered Soul', 5.25, 'Hazelnut flavored coffee', 'Vegetarian'),
(6, 'House Milk Tea', 6.00, 'Signature milk tea', 'Vegetarian'),
(7, 'Espresso', 3.50, 'Double shot espresso', 'Vegan'),
(8, 'Matcha Latte', 5.75, 'Green tea latte', 'Vegetarian'),
(9, 'Breakfast Sandwich', 7.50, 'Egg and cheese sandwich', 'Vegetarian');

INSERT INTO ClaimRequests
(user_id, place_id, verification_document_url, status)
VALUES
(11, 1, 'docs/voyager-license.pdf', 'Approved'),
(12, 2, 'docs/academic-license.pdf', 'Approved'),
(13, 3, 'docs/peets-license.pdf', 'Approved'),
(14, 4, 'docs/philz-license.pdf', 'Approved'),
(15, 5, 'docs/library-license.pdf', 'Pending'),
(16, 6, 'docs/sevenleaves-license.pdf', 'Approved'),
(17, 7, 'docs/chromatic-license.pdf', 'Approved'),
(18, 8, 'docs/storyroad-license.pdf', 'Pending'),
(19, 9, 'docs/spartan-license.pdf', 'Approved'),
(20, 10, 'docs/campus-license.pdf', 'Pending');

INSERT INTO SavedPlaces
(user_id, place_id)
VALUES
(1, 5),
(2, 1),
(3, 2),
(4, 7),
(5, 9),
(6, 3),
(7, 4),
(8, 6),
(9, 10),
(10, 8);

INSERT INTO PlaceAmenities
(place_id, amenities_id)
VALUES
(1, 1),
(1, 2),
(2, 1),
(3, 2),
(4, 4),
(5, 3),
(5, 5),
(6, 6),
(7, 10),
(9, 8);

INSERT INTO Reports
(reporter_id, reason, status, place_id, review_id, target_user_id)
VALUES
(1, 'Incorrect place information', 'Open', 1, NULL, NULL),
(2, 'Inappropriate review content', 'Resolved', NULL, 2, NULL),
(3, 'Duplicate place listing', 'Open', 3, NULL, NULL),
(4, 'Spam review', 'Resolved', NULL, 4, NULL),
(5, 'User harassment', 'Open', NULL, NULL, 15),
(6, 'Incorrect address', 'Under Review', 6, NULL, NULL),
(7, 'Offensive language in review', 'Resolved', NULL, 7, NULL),
(8, 'False business information', 'Open', 8, NULL, NULL),
(9, 'Suspicious user activity', 'Under Review', NULL, NULL, 19),
(10, 'Duplicate review', 'Resolved', NULL, 10, NULL);

-- Link the available demo photos to places by name rather than assuming IDs.
-- Existing image records are kept, so this script can be run more than once.
INSERT INTO `PlaceImages`
    (place_id, filename, display_order)
SELECT p.place_id, images.filename, images.display_order
FROM `Places` p
JOIN (
    SELECT 'Voyager Craft Coffee' AS place_name,
           'voyager-coffee-1.jpg' AS filename, 0 AS display_order
    UNION ALL SELECT 'Voyager Craft Coffee', 'voyager-coffee-2.jpeg', 1
    UNION ALL SELECT 'Voyager Craft Coffee', 'voyager-coffee-3.jpg', 2
    UNION ALL SELECT 'Academic Coffee', 'academic-coffee-1.jpg', 0
    UNION ALL SELECT 'Academic Coffee', 'academic-coffee-2.jpg', 1
    UNION ALL SELECT 'Academic Coffee', 'academic-coffee-3.jpg', 2
    UNION ALL SELECT 'Peets Coffee Santana Row', 'peets-santana-row-1.jpg', 0
    UNION ALL SELECT 'Peets Coffee Santana Row', 'peets-santana-row-2.jpg', 1
    UNION ALL SELECT 'Philz Coffee Willow Glen', 'philz-willow-glen-1.jpg', 0
    UNION ALL SELECT 'Philz Coffee Willow Glen', 'philz-willow-glen-2.jpeg', 1
    UNION ALL SELECT 'Philz Coffee Willow Glen', 'philz-willow-glen-3.jpg', 2
    UNION ALL SELECT 'Dr. Martin Luther King Jr. Library', 'mlk-library-1.jpg', 0
    UNION ALL SELECT 'Dr. Martin Luther King Jr. Library', 'mlk-library-2.jpg', 1
    UNION ALL SELECT 'Dr. Martin Luther King Jr. Library', 'mlk-library-3.jpg', 2
    UNION ALL SELECT '7 Leaves Cafe', '7-leaves-1.jpg', 0
    UNION ALL SELECT '7 Leaves Cafe', '7-leaves-2.jpg', 1
    UNION ALL SELECT '7 Leaves Cafe', '7-leaves-3.jpeg', 2
    UNION ALL SELECT 'Chromatic Coffee Co.', 'chromatic-coffee-1.jpg', 0
    UNION ALL SELECT 'Chromatic Coffee Co.', 'chromatic-coffee-2.jpg', 1
    UNION ALL SELECT 'Chromatic Coffee Co.', 'chromatic-coffee-3.jpg', 2
    UNION ALL SELECT 'SJSU Student Union', 'sjsu-student-union-1.jpg', 0
    UNION ALL SELECT 'SJSU Student Union', 'sjsu-student-union-2.jpg', 1
    UNION ALL SELECT 'SJSU Student Union', 'sjsu-student-union-3.jpg', 2
    UNION ALL SELECT 'Municipal Rose Garden', 'municipal-rose-garden-1.jpg', 0
    UNION ALL SELECT 'Municipal Rose Garden', 'municipal-rose-garden-2.jpeg', 1
) images ON images.place_name = p.name
LEFT JOIN `PlaceImages` existing
    ON existing.place_id = p.place_id AND existing.filename = images.filename
WHERE existing.image_id IS NULL
ORDER BY p.place_id, images.display_order;
