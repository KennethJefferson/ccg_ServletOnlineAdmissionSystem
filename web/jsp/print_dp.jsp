<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Check if user is logged in
    String userId = (String) session.getAttribute("userId");
    if (userId == null || userId.isEmpty()) {
        response.sendRedirect("../login.jsp");
        return;
    }
    // TODO: Chunk 2 - Full implementation of print form
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Print Form - Online Admission System</title>
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Print Application Form</p>
    </div>

    <%@ include file="../menuHover.jsp" %>

    <div class="container">
        <div class="form-container" style="max-width: 800px;">
            <h2>Print Application Form</h2>

            <div class="alert alert-info">
                <strong>Note:</strong> This feature will be available after completing payment.
                Please complete all steps including payment to generate the printable form.
            </div>

            <!-- TODO: Chunk 2 - Display completed form with all details for printing -->
            <p>Form preview and print functionality will be implemented in Chunk 2.</p>

            <div class="text-center mt-20">
                <button class="btn btn-secondary" onclick="history.back();">&laquo; Go Back</button>
            </div>
        </div>
    </div>

    <div class="footer">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>
</body>
</html>
