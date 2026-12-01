<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="studyspotter.places.Place" %>
<%@ page import="studyspotter.places.PlaceDAO" %>
<%@ page import="studyspotter.places.PlaceImage" %>
<%@ page import="studyspotter.places.MenuItem" %>
<%@ page import="studyspotter.places.Review" %>
<%@ page import="java.util.List" %>

<%!
    private static final java.time.format.DateTimeFormatter REVIEW_DATE =
        java.time.format.DateTimeFormatter.ofPattern("MMM d, yyyy", java.util.Locale.US);

    private String escapeHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }

    /* "4.0 / 5" with the "/ 5" muted, or "Not yet rated" for an empty score. */
    private String scoreHtml(double score) {
        if (score == 0) return "<span class=\"score-empty\">Not yet rated</span>";
        return String.format(java.util.Locale.US, "%.1f<span class=\"score-max\"> / 5</span>", score);
    }

    private String scoreGrid(String extraClass, double noise, double outlets, double wifi,
                             double seating, double food, double ambience) {
        return "<div class=\"place-scores" + extraClass + "\">"
            + "<dl><dt>Noise</dt><dd>" + scoreHtml(noise) + "</dd></dl>"
            + "<dl><dt>Outlets</dt><dd>" + scoreHtml(outlets) + "</dd></dl>"
            + "<dl><dt>Wi-Fi</dt><dd>" + scoreHtml(wifi) + "</dd></dl>"
            + "<dl><dt>Seating</dt><dd>" + scoreHtml(seating) + "</dd></dl>"
            + "<dl><dt>Food quality</dt><dd>" + scoreHtml(food) + "</dd></dl>"
            + "<dl><dt>Ambience</dt><dd>" + scoreHtml(ambience) + "</dd></dl>"
            + "</div>";
    }

    /* One gallery photo; clicking it opens the full-size image in a new tab. */
    private String photoFigure(String contextPath, PlaceImage image, String placeName) {
        String caption = image.getCaption();
        boolean hasCaption = caption != null && !caption.isBlank();
        String src = contextPath + "/place-images/" + image.getImageId();
        return "<figure>"
            + "<a href=\"" + src + "\" target=\"_blank\" rel=\"noopener\">"
            + "<img src=\"" + src + "\" alt=\"" + escapeHtml(hasCaption ? caption : placeName)
            + "\" loading=\"lazy\" decoding=\"async\">"
            + "<span class=\"visually-hidden\"> (opens full-size photo in a new tab)</span>"
            + "</a>"
            + (hasCaption ? "<figcaption>" + escapeHtml(caption) + "</figcaption>" : "")
            + "</figure>";
    }
%>

<%
    Place place = null;
    String detailsError = null;
    Integer userId = (Integer) session.getAttribute("userId");
    boolean isStudent = userId != null && "STUDENT".equals(session.getAttribute("role"));
    boolean bookmarked = false;
    List<MenuItem> menuItems = java.util.Collections.emptyList();
    List<Review> reviews = java.util.Collections.emptyList();
    List<String> amenities = java.util.Collections.emptyList();

    try {
        int placeId = Integer.parseInt(request.getParameter("placeId"));
        if (placeId <= 0) {
            throw new NumberFormatException();
        }

        PlaceDAO placeDAO = new PlaceDAO();
        place = placeDAO.getPlaceById(placeId);
        if (place == null) {
            response.setStatus(404);
            detailsError = "This study spot could not be found.";
        } else {
            menuItems = placeDAO.getMenuItems(placeId);
            reviews = placeDAO.getReviews(placeId);
            amenities = placeDAO.getAmenities(placeId);
            if (isStudent) {
                bookmarked = placeDAO.isBookmarked(userId, placeId);
            }
        }
    } catch (NumberFormatException e) {
        response.setStatus(400);
        detailsError = "Please select a valid study spot from the home feed.";
    } catch (java.sql.SQLException e) {
        application.log("Unable to load study spot details.", e);
        response.setStatus(500);
        detailsError = "Unable to load this spot right now. Please try again.";
    }

    String contextPath = request.getContextPath();
    String reviewCountText = reviews.size() + (reviews.size() == 1 ? " review" : " reviews");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title><%= place == null ? "Spot Details" : escapeHtml(place.getName()) %> - StudySpotter</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/place-details.css">
</head>
<body class="place-details-page">
    <%@ include file="/WEB-INF/includes/header.jspf" %>

    <main class="place-details">
        <%
            String claimStatus = request.getParameter("claim");
            String claimMessage = null;
            String claimType = "success";

            if ("success".equals(claimStatus)) {
                claimMessage = "Your claim has been submitted for admin review!";
            } else if ("duplicate".equals(claimStatus)) {
                claimMessage = "You already have a pending claim for this business.";
                claimType = "warning";
            } else if ("owned".equals(claimStatus)) {
                claimMessage = "This business has already been claimed.";
                claimType = "error";
            }
        %>

        <% if (claimMessage != null) { %>
            <div id="claim-toast" class="claim-toast <%= claimType %>" role="status" data-auto-dismiss>
                <%= escapeHtml(claimMessage) %>
            </div>
        <% } %>
        <% if ("1".equals(request.getParameter("reviewed"))) { %>
            <p class="detail-feedback" role="status" data-auto-dismiss>Thanks! Your review was posted.</p>
        <% } %>
        <% if ("1".equals(request.getParameter("reported"))) { %>
            <p class="detail-feedback" role="status" data-auto-dismiss>Thanks! Your report was sent to the admins.</p>
        <% } %>

        <% if (detailsError != null) { %>
            <h2>Spot Details</h2>
            <p><%= escapeHtml(detailsError) %></p>
        <% } else { %>
            <section class="place-overview" aria-labelledby="place-name">
                <div class="place-overview-info">
                    <p class="spot-meta"><%= escapeHtml(place.getCategory()) %></p>
                    <h2 id="place-name"><%= escapeHtml(place.getName()) %></h2>
                    <p class="spot-address"><%= escapeHtml(place.getAddress()) %></p>
                    <p class="rating">
                        <% if (reviews.isEmpty()) { %>
                            Not yet rated
                        <% } else { %>
                            <span aria-hidden="true">&#9733;</span>
                            <span class="visually-hidden">Overall rating: </span>
                            <%= scoreHtml(place.getAvgStarRating()) %>
                            <span class="review-count">(<%= reviewCountText %>)</span>
                        <% } %>
                    </p>
                </div>
                <div class="place-overview-actions">
                    <% if (isStudent) { %>
                        <form action="${pageContext.request.contextPath}/bookmark" method="POST">
                            <input type="hidden" name="placeId" value="<%= place.getPlaceId() %>">
                            <input type="hidden" name="action" value="<%= bookmarked ? "remove" : "save" %>">
                            <button class="bookmark-button" type="submit" aria-pressed="<%= bookmarked %>" aria-label="Bookmark this spot">
                                <img src="${pageContext.request.contextPath}/images/icons/bookmark-<%= bookmarked ? "filled" : "empty" %>.png" alt="" width="20" height="24">
                                <%= bookmarked ? "Saved" : "Save spot" %>
                            </button>
                        </form>
                    <% } else if (userId == null) { %>
                        <a class="bookmark-button" href="${pageContext.request.contextPath}/pages/login.jsp">Log in to bookmark</a>
                    <% } %>
                </div>
            </section>

            <% List<PlaceImage> images = place.getImages(); %>
            <% if (!images.isEmpty()) { %>
                <section class="place-photos" aria-label="Photos of this spot">
                    <div class="gallery-hero">
                        <% for (int i = 0; i < Math.min(3, images.size()); i++) { %>
                            <%= photoFigure(contextPath, images.get(i), place.getName()) %>
                        <% } %>
                    </div>
                    <% if (images.size() > 3) { %>
                        <div class="gallery-more">
                            <% for (int i = 3; i < images.size(); i++) { %>
                                <%= photoFigure(contextPath, images.get(i), place.getName()) %>
                            <% } %>
                        </div>
                    <% } %>
                </section>
            <% } %>

            <div class="place-detail-layout">
                <div class="place-main-column">
                    <section class="study-conditions" aria-labelledby="conditions-heading">
                        <h2 id="conditions-heading">Study conditions</h2>
                        <p class="section-note">
                            <%= reviews.isEmpty() ? "No reviews yet" : "Based on " + reviewCountText %>
                        </p>
                        <%= scoreGrid("", place.getAvgNoiseLevel(), place.getAvgOutletDensity(),
                                place.getAvgWifiSpeed(), place.getAvgSeatingAvailability(),
                                place.getAvgFoodQuality(), place.getAvgAmbienceScore()) %>
                    </section>

                    <section class="place-detail-section" id="reviews" aria-labelledby="reviews-heading">
                        <div class="detail-section-heading">
                            <h2 id="reviews-heading">Reviews <span class="heading-count">(<%= reviews.size() %>)</span></h2>
                            <% if (isStudent) { %>
                                <a class="text-action" href="#write-review">Write a review</a>
                            <% } %>
                        </div>
                        <% if (reviews.isEmpty()) { %>
                            <p class="detail-placeholder">No reviews for this spot yet.</p>
                        <% } else { %>
                            <% for (Review review : reviews) { %>
                                <article class="place-detail-entry review-entry">
                                    <div class="detail-entry-heading">
                                        <div>
                                            <h3>Student review</h3>
                                            <p class="review-date">
                                                <time datetime="<%= review.getCreatedAt().toLocalDate() %>">
                                                    <%= review.getCreatedAt().format(REVIEW_DATE) %>
                                                </time>
                                            </p>
                                        </div>
                                        <span class="rating">
                                            <span aria-hidden="true">&#9733;</span>
                                            <span class="visually-hidden">Rating: </span>
                                            <%= scoreHtml(review.getRating()) %>
                                        </span>
                                    </div>
                                    <% if (review.getReviewText() != null && !review.getReviewText().isBlank()) { %>
                                        <p class="review-text"><%= escapeHtml(review.getReviewText()) %></p>
                                    <% } %>
                                    <% if (review.getImageId() != null) { %>
                                        <a class="review-photo" href="${pageContext.request.contextPath}/place-images/<%= review.getImageId() %>" target="_blank" rel="noopener">
                                            <img src="${pageContext.request.contextPath}/place-images/<%= review.getImageId() %>" alt="Photo from this review" loading="lazy" decoding="async">
                                            <span class="visually-hidden"> (opens full-size photo in a new tab)</span>
                                        </a>
                                    <% } %>
                                    <details class="review-breakdown" open>
                                        <summary>Category scores</summary>
                                        <%= scoreGrid(" review-scores", review.getNoiseLevel(), review.getOutletCount(),
                                                review.getWifiSpeed(), review.getSeating(),
                                                review.getFoodQuality(), review.getAmbiance()) %>
                                    </details>
                                    <% if (userId != null) { %>
                                        <details class="report-details">
                                            <summary>
                                                <img src="${pageContext.request.contextPath}/images/icons/report.png" alt="" width="18" height="18">
                                                Report review
                                            </summary>
                                            <form action="${pageContext.request.contextPath}/report" method="POST">
                                                <input type="hidden" name="placeId" value="<%= place.getPlaceId() %>">
                                                <input type="hidden" name="reviewId" value="<%= review.getReviewId() %>">
                                                <label for="report-review-<%= review.getReviewId() %>">Reason for reporting</label>
                                                <input id="report-review-<%= review.getReviewId() %>" type="text" name="reason" maxlength="255" required>
                                                <button type="submit">Submit report</button>
                                            </form>
                                        </details>
                                    <% } %>
                                </article>
                            <% } %>
                        <% } %>
                    </section>

                    <%@ include file="/WEB-INF/includes/review-form.jspf" %>
                </div>

                <aside class="place-side-column" aria-label="Venue information">
                    <section aria-labelledby="amenities-heading">
                        <h2 id="amenities-heading">Amenities</h2>
                        <% if (amenities.isEmpty()) { %>
                            <p class="detail-placeholder">No amenities listed for this spot yet.</p>
                        <% } else { %>
                            <ul class="place-amenities">
                                <% for (String amenity : amenities) { %>
                                    <li><%= escapeHtml(amenity) %></li>
                                <% } %>
                            </ul>
                        <% } %>
                    </section>

                    <section class="place-detail-section" aria-labelledby="menu-heading">
                        <h2 id="menu-heading">Menu</h2>
                        <% if (menuItems.isEmpty()) { %>
                            <p class="detail-placeholder">No menu items listed for this spot yet.</p>
                        <% } else { %>
                            <% for (MenuItem item : menuItems) { %>
                                <article class="menu-item">
                                    <div class="detail-entry-heading">
                                        <h3><%= escapeHtml(item.getName()) %></h3>
                                        <span><%= item.getPrice() == null ? "Price unavailable" : "$" + item.getPrice().toPlainString() %></span>
                                    </div>
                                    <% if (item.getDescription() != null && !item.getDescription().isBlank()) { %>
                                        <p><%= escapeHtml(item.getDescription()) %></p>
                                    <% } %>
                                    <% if (item.getDietaryFlags() != null && !item.getDietaryFlags().isBlank()) { %>
                                        <p class="menu-dietary"><%= escapeHtml(item.getDietaryFlags()) %></p>
                                    <% } %>
                                </article>
                            <% } %>
                        <% } %>
                    </section>

                    <% if (userId != null) { %>
                        <details class="report-details place-detail-section">
                            <summary>
                                <img src="${pageContext.request.contextPath}/images/icons/report.png" alt="" width="18" height="18">
                                Report this spot
                            </summary>
                            <form action="${pageContext.request.contextPath}/report" method="POST">
                                <input type="hidden" name="placeId" value="<%= place.getPlaceId() %>">
                                <label for="report-place-reason">Reason for reporting</label>
                                <input id="report-place-reason" type="text" name="reason" maxlength="255" required>
                                <button type="submit">Submit report</button>
                            </form>
                        </details>
                    <% } %>

                    <% if ("OWNER".equals(session.getAttribute("role"))) { %>
                        <section class="place-detail-section place-ownership" aria-labelledby="ownership-heading">
                            <h2 id="ownership-heading">Business ownership</h2>
                            <% if (place.getOwnerUserId() == null) { %>
                                <form action="${pageContext.request.contextPath}/claim-business" method="POST">
                                    <input type="hidden" name="placeId" value="<%= place.getPlaceId() %>">
                                    <label for="verification-url">Verification document URL</label>
                                    <input id="verification-url" type="url" name="verificationUrl" maxlength="250" required>
                                    <button type="submit">Claim this business</button>
                                </form>
                            <% } else { %>
                                <p class="detail-placeholder">Business already claimed.</p>
                            <% } %>
                        </section>
                    <% } %>
                </aside>
            </div>
        <% } %>
    </main>
</body>
</html>
