<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Online Admission System - Welcome</title>
    <link rel="stylesheet" href="css/style.css">
    <style>
        .welcome-container {
            max-width: 600px;
            margin: 50px auto;
            text-align: center;
        }
        .welcome-box {
            background: white;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.1);
        }
        .welcome-box h2 {
            color: #2c3e50;
            margin-bottom: 20px;
        }
        .welcome-box p {
            color: #666;
            margin-bottom: 30px;
            line-height: 1.8;
        }
        .action-buttons {
            display: flex;
            gap: 20px;
            justify-content: center;
            flex-wrap: wrap;
        }
        .action-buttons a {
            text-decoration: none;
        }
        .features-list {
            text-align: left;
            margin: 30px 0;
            padding: 20px;
            background: #f8f9fa;
            border-radius: 8px;
        }
        .features-list h4 {
            color: #2c3e50;
            margin-bottom: 15px;
        }
        .features-list ul {
            list-style: none;
            padding: 0;
        }
        .features-list li {
            padding: 8px 0;
            border-bottom: 1px solid #eee;
        }
        .features-list li:before {
            content: "✓ ";
            color: #27ae60;
            font-weight: bold;
        }
        .features-list li:last-child {
            border-bottom: none;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Degree College Admission Portal</p>
    </div>

    <div class="welcome-container">
        <div class="welcome-box">
            <h2>Welcome to Online Admission</h2>
            <p>
                This portal allows students who have passed HSC (12th Standard) to apply
                for admission to various degree colleges online. Complete your admission
                form, upload required documents, and pay prospectus fees - all from the
                comfort of your home.
            </p>

            <div class="features-list">
                <h4>Features:</h4>
                <ul>
                    <li>Online registration and login</li>
                    <li>Fill general information and educational details</li>
                    <li>Upload required documents (Photo, Marksheets, Certificates)</li>
                    <li>Select your preferred course</li>
                    <li>Online payment of prospectus fees</li>
                    <li>Print application form for college submission</li>
                    <li>Track your application status</li>
                </ul>
            </div>

            <div class="action-buttons">
                <a href="login.jsp" class="btn btn-primary">Login</a>
                <a href="registration.jsp" class="btn btn-success">New Registration</a>
            </div>

            <%-- Display any messages --%>
            <%
                String message = (String) request.getAttribute("message");
                String errorMessage = (String) request.getAttribute("errorMessage");
                if (message != null && !message.isEmpty()) {
            %>
                <div class="alert alert-success mt-20">
                    <%= message %>
                </div>
            <% } %>
            <% if (errorMessage != null && !errorMessage.isEmpty()) { %>
                <div class="alert alert-error mt-20">
                    <%= errorMessage %>
                </div>
            <% } %>
        </div>
    </div>

    <div class="footer">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>
</body>
</html>
