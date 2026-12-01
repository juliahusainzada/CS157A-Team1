<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<!DOCTYPE html>
<html lang="en">

<%!
    // Escape HTML to safely display user-submitted spot names
    private String escapeHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }

%>

<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>Add a Spot - StudySpotter</title>
         
    <link
    	href="https://api.mapbox.com/mapbox-gl-js/v3.15.0/mapbox-gl.css"
    	rel="stylesheet"
    >
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/add-place.css">
    <!-- Get access to Mapbox’s location search functionality -->
    <script src="https://api.mapbox.com/search-js/v1.6.0/web.js"></script>
</head>

<body class="add-place-page">

    <%@ include file="/WEB-INF/includes/header.jspf" %>

	<main class="add-spot-section">
	    <h2>Add a New Study Spot</h2>
	    <%
	        // Retrieve duplicate message stored by AddPlaceServlet
	        String duplicateMessage =
	            (String) session.getAttribute("duplicateMessage");
            String uploadError = (String) session.getAttribute("uploadError");
	        
	    	// Remove message so it only appears once
	        session.removeAttribute("duplicateMessage");
            session.removeAttribute("uploadError");
	    %>
	
	    <% if (duplicateMessage != null) { %>
	        <div class="duplicate-warning">
	            <strong>
	                A study spot already exists near this location!
	            </strong>
	
	            <p>
	                <%= escapeHtml(duplicateMessage) %>
	            </p>
	
	            <p>
	                Please review the existing spot before submitting another.
	            </p>
	
	        </div>
	    <% } %>

        <% if (uploadError != null) { %>
            <p class="error" role="alert"><%= escapeHtml(uploadError) %></p>
        <% } %>
	
	    <p>
	        Know a great place to study?
	        Share it with the StudySpotter community!
	    </p>

        <form class="add-spot-form"
              action="${pageContext.request.contextPath}/add-place"
              method="POST"
              enctype="multipart/form-data">

            <!-- Location Search -->
            <span id="location-search-label" class="field-label">Search for a Location</span>

			<div id="location-search-container" role="group" aria-labelledby="location-search-label"></div>

            <p>Can't find your location? You'll be able to drop a pin on the map.</p>

            <!-- Map placeholder -->
            <div id="map"></div>
            <p id="selected-location" role="status">
            	Click anywhere on the map to select a location.
            </p>

            <!-- Spot Name -->
            <label for="name">Spot Name</label>

            <input
                type="text"
                id="name"
                name="name"
                placeholder="e.g. MLK Library - 4th Floor"
                maxlength="255"
                required>

            <!-- Category -->
            <label for="category">Category</label>

            <select id="category" name="category" required>
                <option value="">Select a category</option>
                <option value="Cafe">Cafe</option>
                <option value="Library">Library</option>
                <option value="Park">Park</option>
                <option value="Classroom">Classroom</option>
            </select>

            <!-- Address -->
            <label for="address">Address</label>

            <input
                type="text"
                id="address"
                name="address"
                placeholder="Select a location or enter an address"
                maxlength="255"
                required>

            <!-- Coordinates: populated by map later -->
            <input type="hidden" id="latitude" name="latitude">
            <input type="hidden" id="longitude" name="longitude">

            <label for="images">Photos (optional)</label>
            <input
                type="file"
                id="images"
                name="images"
                accept="image/jpeg,image/png"
                aria-describedby="photo-help photo-status"
                multiple>
            <p id="photo-help">Choose up to 3 JPEG or PNG photos, 5 MB each (up to 20 megapixels).</p>
            <p id="photo-status" role="status"></p>

            <!-- Amenities -->
            <fieldset class="amenities-fieldset">

                <legend>Amenities</legend>

                <p>Select all that apply:</p>

                <label>
                    <input type="checkbox" name="amenities" value="1">
                    Free Wi-Fi
                </label>

                <label>
                    <input type="checkbox" name="amenities" value="2">
                    Power Outlets
                </label>

                <label>
                    <input type="checkbox" name="amenities" value="3">
                    Quiet Zone
                </label>

                <label>
                    <input type="checkbox" name="amenities" value="4">
                    Outdoor Seating
                </label>

                <label>
                    <input type="checkbox" name="amenities" value="5">
                    Study Tables
                </label>

                <label>
                    <input type="checkbox" name="amenities" value="6">
                    Coffee
                </label>

                <label>
                    <input type="checkbox" name="amenities" value="7">
                    Tea
                </label>

                <label>
                    <input type="checkbox" name="amenities" value="8">
                    Printing
                </label>

                <label>
                    <input type="checkbox" name="amenities" value="9">
                    Whiteboards
                </label>

                <label>
                    <input type="checkbox" name="amenities" value="10">
                    Natural Lighting
                </label>

            </fieldset>

            <button type="submit" class="btn-add-spot">
                Submit Spot
            </button>
            
        </form>

    </main>
    
    <script src="${pageContext.request.contextPath}/js/mapbox-config.js"></script>
    <script src="https://api.mapbox.com/mapbox-gl-js/v3.15.0/mapbox-gl.js"></script>
	<script src="${pageContext.request.contextPath}/js/place-map.js"></script>
    <script src="${pageContext.request.contextPath}/js/add-place.js" defer></script>

</body>
</html>
