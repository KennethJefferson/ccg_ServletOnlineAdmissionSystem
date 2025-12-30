<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Server Error - Online Admission System</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Server Error</p>
    </div>

    <div class="container">
        <div class="form-container" style="max-width: 600px; text-align: center;">
            <div style="font-size: 80px; color: #e74c3c; margin-bottom: 20px;">500</div>

            <h2 style="color: #e74c3c;">Internal Server Error</h2>

            <p style="color: #666; margin: 20px 0;">
                We're sorry, but something went wrong on our end.
                Our team has been notified and is working to fix the issue.
            </p>

            <div class="alert alert-warning">
                Please try again in a few minutes. If the problem persists,
                please contact the administrator.
            </div>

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
