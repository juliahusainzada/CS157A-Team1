<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
	<title>Sign up - StudySpotter</title>
	<link rel="stylesheet" href="${pageContext.request.contextPath}/css/auth.css">
</head>

<body>
    <%@ include file="/WEB-INF/includes/header.jspf" %>
	<main class="auth-content">
		<h2>Create an account</h2>
	
		<form class="auth-form" method="post" action="${pageContext.request.contextPath}/register">
			<div>
			    <label for="email">Email</label>
			    <input id="email" type="email" name="email" autocomplete="username" required>
			</div>
			<div>
		    <label for="password">Password</label>
		    <input id="password" type="password" name="password" autocomplete="new-password" required>
		</div>
		
	    <div>
	        <label for="accountType">Account type:</label>

			<select id="accountType" name="accountType" required>
			    <option value="">Select account type</option>
			    <option value="STUDENT">Student</option>
			    <option value="OWNER">Business Owner</option>
			</select>
			
			<div id="studentFields" hidden>
			    <label for="studentId">Student ID:</label>
			    <input type="text" id="studentId" name="studentId">
			
			    <label for="institution">Institution:</label>
			    <input type="text" id="institution" name="institution">
			</div>
			
			<div id="ownerFields" hidden>
			    <label for="businessName">Business name:</label>
			    <input type="text" id="businessName" name="businessName">
			</div>
			
			<script>
			    const accountType = document.getElementById("accountType");
			    const studentFields = document.getElementById("studentFields");
			    const ownerFields = document.getElementById("ownerFields");
			
			    const studentId = document.getElementById("studentId");
			    const institution = document.getElementById("institution");
			    const businessName = document.getElementById("businessName");
			
			    function updateFields() {
			        const selectedType = accountType.value;
			
			        const isStudent = selectedType === "STUDENT";
			        const isOwner = selectedType === "OWNER";
			
			        studentFields.hidden = !isStudent;
			        ownerFields.hidden = !isOwner;
			
			        studentId.required = isStudent;
			        institution.required = isStudent;
			        businessName.required = isOwner;
			
			        if (!isStudent) {
			            studentId.value = "";
			            institution.value = "";
			        }
			
			        if (!isOwner) {
			            businessName.value = "";
			        }
			    }
			
			    accountType.addEventListener("change", updateFields);
			    updateFields();
			</script>
	    </div>
		    <!-- <div>
		        <label>Business proof:</label>
		        <input type="file" name="businessProof">
		        <p> Will add file option eventually, does not work for now.</p>
		    </div> -->
		
		    <button type="submit">Create Account</button>
		    
		</form>
	
	<%
	    String registrationError = request.getParameter("error");
	%>
	
	<%  if ("student_email".equals(registrationError)) { %>
	    <p class="error" role="alert">Students must use a valid .edu email address.</p>
	<% } else if ("institution".equals(registrationError)) { %>
	    <p class="error" role="alert">Please enter your institution.</p>
	<% } else if ("business".equals(registrationError)) { %>
	    <p class="error" role="alert">Please enter your business name.</p>
	<% } else if ("duplicate".equals(registrationError)) { %>
	    <p class="error" role="alert">An account with that email already exists.</p>
	<% } else if ("role".equals(registrationError)) { %>
	    <p class="error" role="alert">Please select a valid account type.</p>
	<% } %>
		<p class="auth-switch">Already have an account? <a href="${pageContext.request.contextPath}/pages/login.jsp">Log in</a></p>
	</main>
	
</body>
</html>
