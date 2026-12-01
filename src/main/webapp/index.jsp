<%@ page import="java.util.List" %>
<%@ page import="studyspotter.places.Place" %> 
<%@ page import="studyspotter.places.PlaceDAO" %>
<%@ page import="studyspotter.preferences.Preferences,studyspotter.preferences.PreferencesDAO" %>
<%
    // A student who opens the home page without a search
    // starts from their saved preferences instead
    if ("STUDENT".equals(session.getAttribute("role")) && request.getQueryString() == null) {
        Preferences preferences = new PreferencesDAO().getPreferences((Integer) session.getAttribute("userId"));
        if (preferences != null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp?" + preferences.toSearchQuery());
            return;
        }
    }
%>
<%!
    private String escapeHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }

    private String filterChoice(String value, String... allowed) {
        if (value == null) value = "";
        for (String choice : allowed) {
            if (choice.equals(value)) return value;
        }
        throw new IllegalArgumentException("Invalid filter selection. Please choose one of the listed options.");
    }

%>

<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>StudySpotter</title>
    <link rel="stylesheet" href="https://api.mapbox.com/mapbox-gl-js/v3.15.0/mapbox-gl.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/home.css">
</head>

<body>
    <%@ include file="/WEB-INF/includes/header.jspf" %>


    <!-- Display confirmation after successfully adding a study spot -->
    <% if ("1".equals(request.getParameter("added"))) { %>
        <div class="success-message" role="status" data-auto-dismiss>
            Study spot added successfully!
        </div>
    <% } %>

    <!-- Confirmation after submitting a report -->

    <% if ("1".equals(request.getParameter("reported"))) { %>
        <div class="success-message" role="status" data-auto-dismiss>
            Your feedback has been shared.
        </div>
    <% } %>

    <%
        String noise = request.getParameter("noise");
        String outlets = request.getParameter("outlets");
        String wifi = request.getParameter("wifi");
        String location = request.getParameter("location");
        String radius = request.getParameter("radius");
        String dietary = request.getParameter("dietary");
        String vibe = request.getParameter("vibe");
        String minimumSeating = request.getParameter("minimumSeating");
        String sort = request.getParameter("sort");
        double searchLatitude = 37.3352;
        double searchLongitude = -121.8811;
        String searchError = null;
        List<Place> places = java.util.Collections.emptyList();
        java.util.Set<Integer> savedPlaceIds = new java.util.HashSet<>();
        boolean canBookmark = "STUDENT".equals(role) && session.getAttribute("userId") instanceof Integer;

        try {
            noise = filterChoice(noise, "", "Quiet", "Moderate", "Loud");
            outlets = filterChoice(outlets, "", "Some", "Plenty");
            wifi = filterChoice(wifi, "", "Basic", "Strong");
            dietary = filterChoice(dietary, "", "Vegan", "Vegetarian", "Gluten-Free");
            vibe = filterChoice(vibe, "", "Outdoor Seating", "Natural Lighting", "Quiet Zone");
            minimumSeating = filterChoice(minimumSeating, "", "3", "4");
            radius = filterChoice(radius == null ? "5" : radius, "5", "10", "15");
            sort = filterChoice(sort == null ? "distance" : sort, "rating", "distance");

            // Blank searches use SJSU. Named locations require resolved coordinates.
            if (location != null && !location.isBlank()) {
                try {
                    searchLatitude = Double.parseDouble(request.getParameter("latitude"));
                    searchLongitude = Double.parseDouble(request.getParameter("longitude"));
                } catch (NumberFormatException | NullPointerException e) {
                    throw new IllegalArgumentException("Please search again to resolve your city or ZIP.");
                }

                if (!Double.isFinite(searchLatitude) || !Double.isFinite(searchLongitude)
                        || searchLatitude < -90 || searchLatitude > 90
                        || searchLongitude < -180 || searchLongitude > 180) {
                    throw new IllegalArgumentException("Invalid location coordinates. Please search again.");
                }
            }

            PlaceDAO placeDAO = new PlaceDAO();
            places = placeDAO.getFilteredPlaces(
                searchLatitude, searchLongitude, Integer.parseInt(radius),
                noise, outlets, wifi,
                minimumSeating.isEmpty() ? null : Integer.valueOf(minimumSeating),
                dietary, vibe, sort
            );
            if (canBookmark) {
                for (Place savedPlace : placeDAO.getSavedPlaces((Integer) session.getAttribute("userId"))) {
                    savedPlaceIds.add(savedPlace.getPlaceId());
                }
            }
        } catch (IllegalArgumentException e) {
            response.setStatus(400);
            searchError = e.getMessage();
        } catch (java.sql.SQLException e) {
            application.log("Unable to search study spots.", e);
            response.setStatus(500);
            searchError = "Unable to load spots right now. Please try again.";
        }
    %>

    <main class="home-layout">
    <section class="results-section" aria-label="Nearby study spots">
        <input type="hidden" name="latitude" id="search-latitude" form="spot-search" value="<%= searchLatitude %>">
        <input type="hidden" name="longitude" id="search-longitude" form="spot-search" value="<%= searchLongitude %>">
        <p id="location-status" class="location-status" role="status"></p>
            <noscript><p>Enable JavaScript to look up a city or ZIP. Blank locations search around SJSU.</p></noscript>

        <div class="results-toolbar">
            <details class="filters-menu">
                <summary><img src="${pageContext.request.contextPath}/images/icons/funnel.png" alt="" width="36" height="36">Filters</summary>
                <div class="filters-panel">
            <div class="search-filters">
                <select name="radius" form="spot-search" aria-label="Search radius">
                    <option value="5" <%= "5".equals(radius) ? "selected" : "" %>>Radius: 5 miles</option>
                    <option value="10" <%= "10".equals(radius) ? "selected" : "" %>>Radius: 10 miles</option>
                    <option value="15" <%= "15".equals(radius) ? "selected" : "" %>>Radius: 15 miles</option>
                </select>

                <select name="dietary" form="spot-search" aria-label="Dietary preference">
                    <option value="" <%= "".equals(dietary) ? "selected" : "" %>>Dietary: Any</option>
                    <option value="Vegan" <%= "Vegan".equals(dietary) ? "selected" : "" %>>Dietary: Vegan</option>
                    <option value="Vegetarian" <%= "Vegetarian".equals(dietary) ? "selected" : "" %>>Dietary: Vegetarian</option>
                    <option value="Gluten-Free" <%= "Gluten-Free".equals(dietary) ? "selected" : "" %>>Dietary: Gluten-Free</option>
                </select>
                <select name="vibe" form="spot-search" aria-label="Vibe">
                    <option value="" <%= "".equals(vibe) ? "selected" : "" %>>Vibe: Any</option>
                    <option value="Outdoor Seating" <%= "Outdoor Seating".equals(vibe) ? "selected" : "" %>>Vibe: Outdoor Seating</option>
                    <option value="Natural Lighting" <%= "Natural Lighting".equals(vibe) ? "selected" : "" %>>Vibe: Natural Lighting</option>
                    <option value="Quiet Zone" <%= "Quiet Zone".equals(vibe) ? "selected" : "" %>>Vibe: Quiet Zone</option>
                </select>
            </div>
            <fieldset class="workability-filters">
                <legend>Workability</legend>
                <div class="workability-row">
                    <select id="filter-noise" name="noise" form="spot-search" aria-label="Noise level">
                        <option value="">Noise: Any</option>
                        <option value="Quiet" <%= "Quiet".equals(noise) ? "selected" : "" %>>Noise: Quiet</option>
                        <option value="Moderate" <%= "Moderate".equals(noise) ? "selected" : "" %>>Noise: Moderate</option>
                        <option value="Loud" <%= "Loud".equals(noise) ? "selected" : "" %>>Noise: Loud</option>
                    </select>
                    <select id="filter-outlets" name="outlets" form="spot-search" aria-label="Outlet availability">
                        <option value="">Outlets: Any</option>
                        <option value="Some" <%= "Some".equals(outlets) ? "selected" : "" %>>Outlets: Few</option>
                        <option value="Plenty" <%= "Plenty".equals(outlets) ? "selected" : "" %>>Outlets: Plenty</option>
                    </select>
                    <select id="filter-wifi" name="wifi" form="spot-search" aria-label="Wi-Fi speed">
                        <option value="">Wi-Fi: Any</option>
                        <option value="Basic" <%= "Basic".equals(wifi) ? "selected" : "" %>>Wi-Fi: Basic</option>
                        <option value="Strong" <%= "Strong".equals(wifi) ? "selected" : "" %>>Wi-Fi: Strong</option>
                    </select>
                    <select id="filter-seating" name="minimumSeating" form="spot-search" aria-label="Seating availability">
                        <option value="" <%= "".equals(minimumSeating) ? "selected" : "" %>>Seating: Any</option>
                        <option value="3" <%= "3".equals(minimumSeating) ? "selected" : "" %>>Seating: Moderate or better</option>
                        <option value="4" <%= "4".equals(minimumSeating) ? "selected" : "" %>>Seating: Plenty</option>
                    </select>
                </div>
            </fieldset>
            <div class="filter-status">
                <a class="clear-filters" href="${pageContext.request.contextPath}/index.jsp">Clear all</a>
                <button type="submit" form="spot-search">Apply filters</button>
            </div>
                </div>
            </details>
            <label class="sort-control" for="filter-sort">Sort:
                <select id="filter-sort" name="sort" form="spot-search" onchange="this.form.requestSubmit()">
                    <option value="rating" <%= "rating".equals(sort) ? "selected" : "" %>>Highest rated</option>
                    <option value="distance" <%= "distance".equals(sort) ? "selected" : "" %>>Nearest</option>
                </select>
            </label>
        </div>
        <div class="spot-list" role="region" aria-label="Study spot results" tabindex="0">
        <% if (searchError != null) { %>
            <p class="location-error"><%= escapeHtml(searchError) %></p>
        <% } else if (places.isEmpty()) { %>
            <p class="empty-results">No spots match your filters. Try changing your selections.</p>
        <% } %>
        <%
            boolean defaultMetrics = "".equals(noise)
                    && "".equals(outlets)
                    && "".equals(wifi)
                    && "".equals(minimumSeating)
                    && "".equals(dietary)
                    && "".equals(vibe);

            for (Place place : places) {
                boolean bookmarked = savedPlaceIds.contains(place.getPlaceId());
                List<String> spotTags = new java.util.ArrayList<>();

                if (place.getReviewCount() > 0) {
                    if (defaultMetrics || !noise.isEmpty()) {
                        spotTags.add(String.format(
                            java.util.Locale.US, "Noise: %.1f", place.getAvgNoiseLevel()
                        ));
                    }

                    if (!outlets.isEmpty()) {
                        spotTags.add(String.format(
                            java.util.Locale.US, "Outlets: %.1f", place.getAvgOutletDensity()
                        ));
                    }

                    if (defaultMetrics || !wifi.isEmpty()) {
                        spotTags.add(String.format(
                            java.util.Locale.US, "Wi-Fi: %.1f", place.getAvgWifiSpeed()
                        ));
                    }

                    if (!minimumSeating.isEmpty()) {
                        spotTags.add(String.format(
                            java.util.Locale.US, "Seating: %.1f", place.getAvgSeatingAvailability()
                        ));
                    }
                }

                if (!dietary.isEmpty()) {
                    spotTags.add("Dietary: " + dietary);
                }

                if (!vibe.isEmpty()) {
                    spotTags.add("Vibe: " + vibe);
                }
        %>

            <article class="spot-card" data-latitude="<%= place.getLatitude() %>" data-longitude="<%= place.getLongitude() %>">
                <div class="spot-info">
                    <div class="spot-header">
                        <h3>
                            <a class="spot-details-link" href="${pageContext.request.contextPath}/pages/places/place-details.jsp?placeId=<%= place.getPlaceId() %>">
                                <%= escapeHtml(place.getName()) %>
                            </a>
                        </h3>
                        <% if (loggedInEmail != null) { %>
                        <div class="spot-actions">
                            <% if (canBookmark) { %>
                                <form class="bookmark-form" action="${pageContext.request.contextPath}/bookmark" method="POST">
                                    <input type="hidden" name="placeId" value="<%= place.getPlaceId() %>">
                                    <input type="hidden" name="action" value="<%= bookmarked ? "remove" : "save" %>">
                                    <input type="hidden" name="returnTo" value="home">
                                    <button type="submit" class="card-icon-button" aria-label="Bookmark <%= escapeHtml(place.getName()) %>" aria-pressed="<%= bookmarked %>">
                                        <img src="${pageContext.request.contextPath}/images/icons/bookmark-<%= bookmarked ? "filled" : "empty" %>.png" alt="" width="32" height="36">
                                    </button>
                                </form>
                            <% } else { %>
                                <button type="button" class="card-icon-button" disabled aria-label="Bookmarks are available to student accounts" title="Bookmarks are available to student accounts">
                                    <img src="${pageContext.request.contextPath}/images/icons/bookmark-empty.png" alt="" width="32" height="36">
                                </button>
                            <% } %>
                            <details class="spot-overflow">
                                <summary class="card-icon-button" aria-label="More options for <%= escapeHtml(place.getName()) %>">
                                    <img src="${pageContext.request.contextPath}/images/icons/overflow.png" alt="" width="36" height="36">
                                </summary>
                                <div class="spot-overflow-panel">
                                        <button type="button" class="report-toggle">
                                            <img src="${pageContext.request.contextPath}/images/icons/report.png" alt="" width="24" height="24">Report spot
                                        </button>
                                        <form class="report-form" action="${pageContext.request.contextPath}/report" method="POST" hidden>
                                            <input type="hidden" name="placeId" value="<%= place.getPlaceId() %>">
                                            <label for="report-reason-<%= place.getPlaceId() %>">Reason for reporting</label>
                                            <input id="report-reason-<%= place.getPlaceId() %>" type="text" name="reason" maxlength="255" required>
                                            <button type="submit">Submit report</button>
                                        </form>
                                </div>
                            </details>
                        </div>
                        <% } %>
                    </div>
                    <p class="spot-rating">
                        <% if (place.getReviewCount() == 0) { %>
                            Not yet rated
                        <% } else { %>
                            <span aria-hidden="true">&#9733;</span>
                            <%= String.format(java.util.Locale.US, "%.1f", place.getAvgStarRating()) %>
                            (<%= place.getReviewCount() %> <%= place.getReviewCount() == 1 ? "review" : "reviews" %>)
                            <span class="visually-hidden">, out of 5 stars</span>
                        <% } %>
                    </p>
                    <p class="spot-meta">
                        <%= escapeHtml(place.getCategory()) %>
                        &bull;
                        <%= String.format(java.util.Locale.US, "%.1f", place.getDistanceMiles()) %> miles away
                    </p>
                    <p class="spot-address">
                        <%= escapeHtml(place.getAddress()) %>
                    </p>
                    <% if (!spotTags.isEmpty()) { %>
                        <p class="spot-tags">
                            <% for (int i = 0; i < spotTags.size(); i++) { %>
                                <% if (i > 0) { %> &bull; <% } %>
                                <%= escapeHtml(spotTags.get(i)) %>
                            <% } %>
                        </p>
                    <% } %>
                    
                    <p class="bookmark-status" role="status"></p>
                </div>
            </article>

        <%
            }
        %>
        </div>
    </section>
    <section class="map-section" aria-label="Map of study spots">
        <div id="home-map" data-latitude="<%= searchLatitude %>" data-longitude="<%= searchLongitude %>" aria-label="Nearby study spots map"></div>
        <p id="map-status" class="map-status" role="status">Loading map…</p>
        <noscript><p>Enable JavaScript to view the map.</p></noscript>
        <% if (searchError == null) { %>
            <p class="results-count"><%= places.size() %> <%= places.size() == 1 ? "spot found" : "spots found" %></p>
        <% } %>
    </section>
    </main>

    <script src="${pageContext.request.contextPath}/js/mapbox-config.js" defer></script>
    <script src="https://api.mapbox.com/mapbox-gl-js/v3.15.0/mapbox-gl.js" defer></script>
    <script src="${pageContext.request.contextPath}/js/search-location.js" defer></script>
    <script src="${pageContext.request.contextPath}/js/home-map.js" defer></script>
    <script>
        document.querySelectorAll(".bookmark-form").forEach(function (form) {
            form.addEventListener("submit", async function (event) {
                event.preventDefault();
                const button = form.querySelector("button");
                const status = form.closest(".spot-card").querySelector(".bookmark-status");
                const action = form.elements.namedItem("action");
                button.disabled = true;
                status.textContent = "";
                try {
                    // getAttribute, because form.action would return the hidden input named "action"
                    const response = await fetch(form.getAttribute("action"), {
                        method: "POST",
                        headers: { Accept: "application/json" },
                        body: new URLSearchParams(new FormData(form))
                    });
                    if (response.redirected) {
                        window.location.assign(response.url);
                        return;
                    }
                    if (response.status !== 204) throw new Error("Bookmark update failed");
                    const saved = action.value === "save";
                    button.setAttribute("aria-pressed", String(saved));
                    const icon = button.querySelector("img");
                    icon.src = icon.src.replace(/bookmark-(empty|filled)\.png$/, "bookmark-" + (saved ? "filled" : "empty") + ".png");
                    action.value = saved ? "remove" : "save";
                    if (saved) {
                        icon.classList.add("bookmark-pulse");
                        icon.addEventListener("animationend", function () {
                            icon.classList.remove("bookmark-pulse");
                        }, { once: true });
                    }
                    status.dataset.autoDismiss = "true";
                    status.textContent = saved ? "Spot saved." : "Spot removed from saved spots.";
                } catch (error) {
                    status.dataset.autoDismiss = "false";
                    status.textContent = "Unable to update bookmark. Please try again.";
                } finally {
                    button.disabled = false;
                }
            });
        });

        const overflowMenus = document.querySelectorAll(".spot-overflow");
        overflowMenus.forEach(function (menu) {
            menu.addEventListener("toggle", function () {
                if (menu.open) {
                    overflowMenus.forEach(function (other) {
                        if (other !== menu) other.open = false;
                    });
                }
            });
            const reportToggle = menu.querySelector("button.report-toggle");
            if (reportToggle) {
                reportToggle.addEventListener("click", function () {
                    const form = menu.querySelector(".report-form");
                    form.hidden = false;
                    form.querySelector('input[name="reason"]').focus();
                });
            }
        });
        document.addEventListener("click", function (event) {
            overflowMenus.forEach(function (menu) {
                if (!menu.contains(event.target)) menu.open = false;
            });
        });
        document.addEventListener("keydown", function (event) {
            if (event.key === "Escape") {
                overflowMenus.forEach(function (menu) {
                    if (menu.open) {
                        menu.open = false;
                        menu.querySelector("summary").focus();
                    }
                });
            }
        });

    </script>

</body>
</html>
