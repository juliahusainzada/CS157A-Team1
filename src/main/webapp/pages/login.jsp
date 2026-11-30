<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
	<title>Login - StudySpotter</title>
	<link rel="stylesheet" href="${pageContext.request.contextPath}/css/auth.css">
</head>

<body>
    <%@ include file="/WEB-INF/includes/header.jspf" %>
	<main class="auth-content">
		<h2>Log in</h2>
	
		<form class="auth-form" method="post"
		      action="${pageContext.request.contextPath}/login">
		
		    <div>
		        <label for="email">Email</label>
		        <input id="email" type="email" name="email" autocomplete="username" required>
		    </div>
		
		    <div>
		        <label for="password">Password</label>
		        <input id="password" type="password" name="password" autocomplete="current-password" required>
		    </div>
		
		    <button type="submit">Log In</button>
		</form>
		
		<%
		    String loginError = request.getParameter("error");
		%>
		
		<% if ("invalid".equals(loginError)) { %>
		    <p class="error" role="alert">Invalid email or password.</p>
		<% } else if ("inactive".equals(loginError)) { %>
		    <p class="error" role="alert">This account is inactive or banned.</p>
		<% } else if ("database".equals(loginError)) { %>
		    <p class="error" role="alert">A database error occurred. Please try again later.</p>
		<% } %>
		<p class="auth-switch">New to StudySpotter? <a href="${pageContext.request.contextPath}/pages/register.jsp">Sign up</a></p>
	</main>
	
</body>
</html>
