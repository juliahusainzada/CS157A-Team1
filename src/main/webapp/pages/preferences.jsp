<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="studyspotter.preferences.Preferences,studyspotter.preferences.PreferencesDAO" %>
<%!
    private String escapeHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }

    // Marks the <option> that matches the saved value
    private String selected(String option, String savedValue) {
        return option.equals(savedValue) ? "selected" : "";
    }
%>
<%
    // Only logged-in students have preferences
    if (!"STUDENT".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/pages/login.jsp");
        return;
    }

    // Load saved preferences, or use defaults the first time
    Preferences preferences = new PreferencesDAO().getPreferences((Integer) session.getAttribute("userId"));
    if (preferences == null) {
        preferences = new Preferences(null, 0, 0, 5, "Quiet");
    }
    boolean hasLocation = preferences.getLocation() != null;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>Preferences - StudySpotter</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/auth.css">
</head>
<body>
    <%@ include file="/WEB-INF/includes/header.jspf" %>
    <main class="auth-content">
        <h2>Search preferences</h2>

        <% if ("1".equals(request.getParameter("saved"))) { %>
            <p role="status" data-auto-dismiss>Preferences saved! Your home search now starts from them.</p>
        <% } %>

        <%-- These ids match search-location.js, which looks up the city or ZIP --%>
        <form id="spot-search" class="auth-form" method="POST" action="${pageContext.request.contextPath}/preferences">
            <div>
                <label for="search-location">Default location (blank = SJSU)</label>
                <input id="search-location" type="text" name="location" maxlength="255"
                       value="<%= hasLocation ? escapeHtml(preferences.getLocation()) : "" %>"
                       placeholder="City or ZIP">
                <input id="search-latitude" type="hidden" name="latitude" value="<%= hasLocation ? preferences.getLatitude() : "" %>">
                <input id="search-longitude" type="hidden" name="longitude" value="<%= hasLocation ? preferences.getLongitude() : "" %>">
                <p id="location-status" role="status"></p>
            </div>

            <div>
                <label for="radius">Search radius</label>
                <select id="radius" name="radius">
                    <option value="5" <%= selected("5", preferences.getRadiusChoice()) %>>5 miles</option>
                    <option value="10" <%= selected("10", preferences.getRadiusChoice()) %>>10 miles</option>
                    <option value="15" <%= selected("15", preferences.getRadiusChoice()) %>>15 miles</option>
                </select>
            </div>

            <div>
                <label for="workStyle">Work style</label>
                <select id="workStyle" name="workStyle">
                    <option value="Quiet" <%= selected("Quiet", preferences.getWorkStyle()) %>>Quiet Focus (quiet spots)</option>
                    <option value="Ambient" <%= selected("Ambient", preferences.getWorkStyle()) %>>Ambient Buzz (moderate noise)</option>
                    <option value="Collaborative" <%= selected("Collaborative", preferences.getWorkStyle()) %>>Collaborative (any noise level)</option>
                </select>
            </div>

            <button type="submit" class="btn-search">Save preferences</button>
        </form>
    </main>

    <script src="${pageContext.request.contextPath}/js/mapbox-config.js" defer></script>
    <script src="${pageContext.request.contextPath}/js/search-location.js" defer></script>
</body>
</html>
