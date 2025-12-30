<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Check if user is logged in (userId attribute must be set)
    String userId = (String) session.getAttribute("userId");

    if (userId == null || userId.isEmpty()) {
        // User is not logged in - show error and redirect option
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Access Denied - Online Admission System</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Access Denied</p>
    </div>

    <div class="container">
        <div class="form-container" style="max-width: 500px; text-align: center;">
            <h2 style="color: #e74c3c;">You are not logged in!</h2>
            <p style="color: #666; margin: 20px 0;">
                Please login with your credentials to access the admission system.
            </p>
            <a href="login.jsp" class="btn btn-primary">Click here to Login</a>
        </div>
    </div>

    <div class="footer">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>
</body>
</html>
<%
    } else {
        // User is logged in - redirect to college selection page
        response.sendRedirect("collegeSelection.jsp");
    }
%>
