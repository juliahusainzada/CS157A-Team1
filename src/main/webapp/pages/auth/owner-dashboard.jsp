<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="studyspotter.places.Place" %> 
<%@ page import="studyspotter.places.PlaceDAO" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="studyspotter.places.ClaimDAO" %>
<%@ page import="studyspotter.places.ClaimDAO.PendingClaim" %>
<%@ page import="studyspotter.places.ClaimDAO.ApprovedBusiness" %>

<%
    Object userIdObject = session.getAttribute("userId");

    if (!(userIdObject instanceof Integer)) {
        response.sendRedirect(request.getContextPath() + "/pages/login.jsp");
        return;
    }

    int ownerId = (Integer) userIdObject;

    List<PendingClaim> pendingClaims;
    List<ApprovedBusiness> approvedBusinesses;

    try {
        ClaimDAO claimDAO = new ClaimDAO();
        pendingClaims = claimDAO.getPendingClaims(ownerId);
        approvedBusinesses = claimDAO.getApprovedBusinesses(ownerId);

    } catch (SQLException e) {
        throw new jakarta.servlet.ServletException(
            "Unable to load owner dashboard...", e
        );
    }
%>


<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>Owner Dashboard - StudySpotter</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboards.css">
</head>

<body class="dashboard-page">
    <%@ include file="/WEB-INF/includes/header.jspf" %>
        <main class="dashboard-content">
            <h2 class="dashboard-title">Owner Dashboard</h2>
        	<% if ("OWNER".equals(role)) { %>
                

        		<section class="dashboard-section">
                
                <h2>Your businesses (<%= approvedBusinesses.size() %>)</h2>
			    <% if (approvedBusinesses.isEmpty()) { %>
			        <p>You do not have any approved businesses yet.</p>
			    <% } else { %>
			
			        <% for (ApprovedBusiness business : approvedBusinesses) { %>
			            <div class="business-card">
			                <h3><%= escapeHtml(business.getName()) %></h3>
			                <p>
			                    <strong>Category:</strong>
			                    <%= escapeHtml(business.getCategory()) %>
			                </p>
			                <p>
			                    <strong>Address:</strong>
			                    <%= escapeHtml(business.getAddress()) %>
			                </p>
			                <p>
			                    <strong>Rating:</strong>
			                    <%= business.getRating() %>
			                </p>
			                <a href="${pageContext.request.contextPath}/pages/places/place-details.jsp?placeId=<%= business.getPlaceId() %>">
			                    View Business
			                </a>
			            </div>
			        <% } %>
			    
				
				    <% } %>
				</section>
				<section class="dashboard-section">
				    
				
                    <h2>Pending businesses (<%= pendingClaims.size() %>)</h2>
				    <% if (pendingClaims.isEmpty()) { %>
				        <p>You do not have any pending claim requests.</p>
				    <% } else { %>
				
				        <% for (PendingClaim claim : pendingClaims) { %>
				            <div class="business-card">
				                <h3><%= escapeHtml(claim.getPlaceName()) %></h3>
				                <p>
				                    <strong>Address:</strong>
				                    <%= escapeHtml(claim.getAddress()) %>
				                </p>
				
				                <p>
				                    <strong>Status:</strong>
				                    <%= escapeHtml(claim.getStatus()) %>
				                </p>
				
				                <p>
				                    <strong>Submitted:</strong>
				                    <%= claim.getCreatedAt() %>
				                </p>
				
				                <p>
				                    Your request is waiting for approval! Hang tight!
				                </p>
				            </div>
				        <% } %>
				
				    <% } %>
				</section>
                <br>
                
                
            <% } else {%>
            
            <p> You are not a business owner. </p>
            
            <% } %>
        
        </main>
        </body>
        </html>
<%!
    private String escapeHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;").replace("<", "&lt;")
                .replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }
%>
