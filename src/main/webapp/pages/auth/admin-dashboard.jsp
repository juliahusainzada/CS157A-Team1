<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="studyspotter.places.Place" %> 
<%@ page import="studyspotter.places.PlaceDAO" %>
<%@ page import="studyspotter.auth.UserDAO" %>
<%@ page import="studyspotter.auth.User" %>
<%@ page import="studyspotter.places.ReportDAO" %>
<%@ page import="studyspotter.places.Report" %>

<%
    UserDAO userDAO = new UserDAO();
    List<User> unverifiedUsers = userDAO.getUnverifiedUsers();
    ReportDAO reportDAO = new ReportDAO();
    List<Report> reports = reportDAO.getOpenReports();
    String verificationMessage = request.getParameter("message");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>Admin Dashboard - StudySpotter</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboards.css">
</head>

<body class="dashboard-page">
    <%@ include file="/WEB-INF/includes/header.jspf" %>
        <main class="dashboard-content">
            <h2 class="dashboard-title">Admin Dashboard</h2>
            <% if ("verified".equals(verificationMessage)) { %>
		    <p class="success-message" role="status">
		        User was verified successfully!
		    </p>
		<% } %>
            
        	<% if ("ADMIN".equals(role)) { %>
                <section class="dashboard-section" aria-labelledby="unverified-heading">
                <h2 id="unverified-heading">Unverified users (<%= unverifiedUsers.size() %>)</h2>
                <% if (unverifiedUsers.isEmpty()) { %>
                    <p>No users are waiting for verification.</p>
                <% } %>
                
                <% for (User user : unverifiedUsers) { %>
				    <p class="dashboard-user"><a href="${pageContext.request.contextPath}/pages/auth/admin-user-details.jsp?userId=<%= user.getUserId() %>"><%= escapeHtml(user.getEmail()) %></a> &bull;
				    <%= escapeHtml(user.getRole()) %>
				    </p>
				    
				    <!-- TODO: make detailed page to check studentIDs and institutions, 
				    business owners and their pending business claims, and then add an
				    option to verify them. -->
				<% } %>
                </section>
                <section class="dashboard-section" aria-labelledby="reports-heading">
                <h2 id="reports-heading">Reports (<%= reports.size() %>)</h2>
                <% if (reports.isEmpty()) { %>
                    <p>No open reports.</p>
                <% } %>
	                <% for (Report report : reports) { %>
	                <article class="spot-card">
				    <div class="report-card">
				        <p><strong>Reason: </strong><%= escapeHtml(report.getReason()) %>
				        </p>
				
				        <p><strong>Reported by:</strong>
				            <%= escapeHtml(report.getReporterEmail()) %>
				        </p>
				
				        <p><strong>Status:</strong>
				            <%= escapeHtml(report.getStatus()) %>
				        </p>
				
				        <% if (report.getPlaceName() != null) { %>
				            <p><strong>Place:</strong>
				                <%= escapeHtml(report.getPlaceName()) %>
				            </p>
				        <% } %>
				        <% if (report.getReviewText() != null) { %>
				            <p><strong>Review:</strong>
				                <%= escapeHtml(report.getReviewText()) %>
				            </p>
				        <% } %>
				    </div>
				    </article>
				<% } %>
                </section>
                
            <% } else {%>
            
            <p> You are not an admin. </p>
            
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

