<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Check if user is logged in
    String userId = (String) session.getAttribute("userId");
    if (userId == null || userId.isEmpty()) {
        response.sendRedirect("../login.jsp");
        return;
    }
    String formNo = (String) session.getAttribute("formNo");
    // TODO: Chunk 2 - Full implementation with transaction details
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Payment Success - Online Admission System</title>
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Payment Confirmation</p>
    </div>

    <%@ include file="../menuHover.jsp" %>

    <div class="container">
        <div class="form-container" style="max-width: 600px; text-align: center;">
            <div style="color: #27ae60; font-size: 60px; margin-bottom: 20px;">&#10004;</div>

            <h2 style="color: #27ae60;">Payment Successful!</h2>

            <div class="alert alert-success">
                Your payment has been processed successfully.
            </div>

            <div style="background: #f9f9f9; padding: 20px; border-radius: 8px; margin: 20px 0; text-align: left;">
                <h3 style="margin-top: 0;">Transaction Details</h3>
                <table style="width: 100%;">
                    <tr>
                        <td>Form Number:</td>
                        <td><strong><%= formNo != null ? formNo : "N/A" %></strong></td>
                    </tr>
                    <tr>
                        <td>Amount Paid:</td>
                        <td><strong>Rs. 100.00</strong></td>
                    </tr>
                    <tr>
                        <td>Transaction ID:</td>
                        <td><strong>TXN_PLACEHOLDER</strong></td>
                    </tr>
                    <tr>
                        <td>Date:</td>
                        <td><%= new java.util.Date() %></td>
                    </tr>
                    <tr>
                        <td>Status:</td>
                        <td><span class="badge badge-verified">Completed</span></td>
                    </tr>
                </table>
            </div>

            <p style="color: #666;">
                Please save or print this confirmation for your records.
            </p>

            <div class="mt-20">
                <a href="print_dp.jsp" class="btn btn-primary">Print Application Form</a>
                <a href="formStatus.jsp" class="btn btn-secondary">View Status</a>
            </div>
        </div>
    </div>

    <div class="footer">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>
</body>
</html>
