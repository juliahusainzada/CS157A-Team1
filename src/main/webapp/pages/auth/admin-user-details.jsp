<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="studyspotter.auth.User" %>
<%@ page import="studyspotter.auth.UserDAO" %>
<%@ page import="studyspotter.places.ClaimDAO" %>
<%@ page import="studyspotter.places.ClaimDAO.PendingClaim" %>
<%@ page import="java.util.List" %>

<%
    if (!"ADMIN".equals(session.getAttribute("role"))) {
        response.sendError(HttpServletResponse.SC_FORBIDDEN, "Only administrators can view this page.");
        return;
    }

    int userId;
    try {
        userId = Integer.parseInt(request.getParameter("userId"));
    } catch (Exception e) {
        response.sendError(HttpServletResponse.SC_BAD_REQUEST, "A valid user ID is required.");
        return;
    }

    User user = new UserDAO().getUnverifiedUserById(userId);
    if (user == null) {
        response.sendError(HttpServletResponse.SC_NOT_FOUND, "Unverified user not found.");
        return;
    }

    List<PendingClaim> pendingClaims = List.of();
    if ("OWNER".equals(user.getRole())) {
        pendingClaims = new ClaimDAO().getPendingClaims(user.getUserId());
    }
%>
<%
    String message = request.getParameter("message");
%>

<% if ("claim-approved".equals(message)) { %>
    <p class="success-message" role="status">
        Business claim approved successfully.
    </p>
<% } %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>Review User - StudySpotter</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboards.css">
</head>
<body class="dashboard-page">
    <%@ include file="/WEB-INF/includes/header.jspf" %>
    <main class="dashboard-content">
        <p><a href="${pageContext.request.contextPath}/pages/auth/admin-dashboard.jsp">&larr; Back to Admin Dashboard</a></p>
        <h2 class="dashboard-title">Review unverified user</h2>

		
        <section class="dashboard-section user-details" aria-labelledby="user-heading">
            <h2 id="user-heading"><%= escapeHtml(user.getEmail()) %></h2>
            <p><strong>User ID:</strong> <%= user.getUserId() %></p>
            <p><strong>Account type:</strong> <%= escapeHtml(user.getRole()) %></p>
            <p><strong>Status:</strong> <%= escapeHtml(user.getStatus()) %></p>

            <% if ("STUDENT".equals(user.getRole())) { %>
                <h3>Student verification</h3>
                <p><strong>Student ID:</strong> <%= escapeHtml(user.getStudentId()) %></p>
                <p><strong>Institution:</strong> <%= escapeHtml(user.getInstitution()) %></p>
            <% } else if ("OWNER".equals(user.getRole())) { %>
                <h3>Business owner verification</h3>
                <p><strong>Business name:</strong> <%= escapeHtml(user.getBusinessName()) %></p>
                <h3>Pending claim requests (<%= pendingClaims.size() %>)</h3>
                <% if (pendingClaims.isEmpty()) { %>
                    <p>This owner has no pending claim requests.</p>
                <% } else { %>
                    <% for (PendingClaim claim : pendingClaims) { %>
                        <article class="business-card claim-card">
                            <h3><%= escapeHtml(claim.getPlaceName()) %></h3>
                            <p><strong>Address:</strong> <%= escapeHtml(claim.getAddress()) %></p>
                            <p><strong>Status:</strong> <%= escapeHtml(claim.getStatus()) %></p>
                            <p><strong>Submitted:</strong> <%= claim.getCreatedAt() %></p>
                            <% if (claim.getVerificationUrl() != null && !claim.getVerificationUrl().isBlank()) { %>
                                <p><strong>Verification document:</strong>
                                    <a href="<%= escapeHtml(claim.getVerificationUrl()) %>" target="_blank" rel="noopener">View document</a>
                                </p>
                            <% } %>
                            
                            <form action="${pageContext.request.contextPath}/admin/approve-claim" method="post">
					
							    <input type="hidden" name="claimId" value="<%= claim.getClaimId() %>">
							
							    <input type="hidden" name="userId" value="<%= user.getUserId() %>">
							
							    <button type="submit" class="btn-add-spot">
							        Approve claim
							    </button>
							</form>
                            
                            
                        </article>
                    <% } %>
                    
                <% } %>
            <% } else { %>
                <p>No student or business-owner verification details are available.</p>
            <% } %>
            
            <form action="${pageContext.request.contextPath}/admin/verify-user" method="post">

			    <input type="hidden" name="userId" value="<%= user.getUserId() %>">
			
			    		
		        <input type="hidden" name="action" value="verify">
		        <button type="submit" class="btn-add-spot">
		            Verify user
		        </button>
			    
			</form>
        </section>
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
