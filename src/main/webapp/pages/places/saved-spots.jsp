<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List,studyspotter.places.Place,studyspotter.places.PlaceDAO" %>
<%!
    private String escapeHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }

%>
<%
    if (!(session.getAttribute("userId") instanceof Integer)) {
        response.sendRedirect(request.getContextPath() + "/pages/login.jsp");
        return;
    }
    if (!"STUDENT".equals(session.getAttribute("role"))) {
        response.sendError(403, "Only students can access saved spots.");
        return;
    }
    List<Place> places = java.util.Collections.emptyList();
    String savedError = null;
    try {
        places = new PlaceDAO().getSavedPlaces((Integer) session.getAttribute("userId"));
    } catch (java.sql.SQLException e) {
        application.log("Unable to load saved spots.", e);
        response.setStatus(500);
        savedError = "Unable to load saved spots right now. Please try again.";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>Saved Spots - StudySpotter</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/saved-spots.css">
</head>
<body class="saved-spots-page">
    <%@ include file="/WEB-INF/includes/header.jspf" %>
    <main class="results-section">
        <div class="results-heading">
            <div>
                <h2>Saved Spots</h2>
                <p class="results-count"><%= places.size() %> <%= places.size() == 1 ? "saved spot" : "saved spots" %></p>
            </div>
        </div>
        <% if ("1".equals(request.getParameter("removed"))) { %>
            <p role="status" data-auto-dismiss>Spot removed from your saved spots.</p>
        <% } %>
        <% if (savedError != null) { %>
            <p class="location-error"><%= escapeHtml(savedError) %></p>
        <% } else if (places.isEmpty()) { %>
            <p class="empty-results">You haven't saved any spots yet. <a href="${pageContext.request.contextPath}/index.jsp">Explore spots</a> and save your favorites from their details pages.</p>
        <% } %>
        <% for (Place place : places) { %>
            <article class="spot-card saved-spot-card">
                <div class="spot-info">
                    <div class="spot-header">
                        <h3>
                            <a class="spot-details-link" href="${pageContext.request.contextPath}/pages/places/place-details.jsp?placeId=<%= place.getPlaceId() %>">
                                <%= escapeHtml(place.getName()) %>
                            </a>
                        </h3>
                        <form action="${pageContext.request.contextPath}/bookmark" method="POST">
                            <input type="hidden" name="placeId" value="<%= place.getPlaceId() %>">
                            <input type="hidden" name="action" value="remove">
                            <input type="hidden" name="returnTo" value="saved">
                            <button class="unsave-button" type="submit" aria-label="Remove <%= escapeHtml(place.getName()) %> from saved spots" title="Remove from saved spots">
                                <img src="${pageContext.request.contextPath}/images/icons/bookmark-filled.png" alt="" width="32" height="36">
                            </button>
                        </form>
                    </div>
                    <p class="rating"><span aria-hidden="true">&#9733;</span> <span class="visually-hidden">Rating: </span>
                            <%= place.getAvgStarRating() == 0
                                ? "Not yet rated"
                                : String.format(java.util.Locale.US, "%.1f", place.getAvgStarRating()) + " / 5" %>
                    </p>
                    <p class="spot-meta">
                        <%= escapeHtml(place.getCategory()) %>
                    </p>
                    <p class="spot-address">
                        <%= escapeHtml(place.getAddress()) %>
                    </p>
                    <p class="spot-tags">
                        Noise: <%= place.getAvgNoiseLevel() %> &middot;
                        Outlets: <%= place.getAvgOutletDensity() %> &middot;
                        Wi-Fi: <%= place.getAvgWifiSpeed() %>
                    </p>
                </div>
            </article>
        <% } %>
    </main>
</body>
</html>
