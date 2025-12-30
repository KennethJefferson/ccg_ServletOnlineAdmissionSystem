<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isErrorPage="true" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Error - Online Admission System</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Error</p>
    </div>

    <div class="container">
        <div class="form-container" style="max-width: 600px; text-align: center;">
            <div style="color: #e74c3c; font-size: 60px; margin-bottom: 20px;">&#9888;</div>

            <h2 style="color: #e74c3c;">Oops! Something went wrong</h2>

            <div class="alert alert-error">
                An unexpected error occurred while processing your request.
            </div>

            <p style="color: #666;">
                Please try again later or contact support if the problem persists.
            </p>

            <%
                if (exception != null) {
            %>
            <details style="text-align: left; margin: 20px 0; padding: 15px; background: #f5f5f5; border-radius: 4px;">
                <summary style="cursor: pointer; font-weight: bold;">Technical Details</summary>
                <pre style="font-size: 12px; overflow-x: auto;"><%= exception.getMessage() %></pre>
            </details>
            <% } %>

            <div class="mt-20">
                <a href="index.jsp" class="btn btn-primary">Go to Home</a>
                <button class="btn btn-secondary" onclick="history.back();">Go Back</button>
            </div>
        </div>
    </div>

    <div class="footer">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>
</body>
</html>
