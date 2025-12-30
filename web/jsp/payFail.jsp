<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="databasefile.DBConnection" %>
<%
    // Payment failure handler page
    // Displayed when payment gateway returns failure status

    String userId = (String) session.getAttribute("userId");
    if (userId == null || userId.isEmpty()) {
        response.sendRedirect("../login.jsp");
        return;
    }

    String formNo = (String) session.getAttribute("formNo");
    String userName = (String) session.getAttribute("userName");

    // Get payment failure details from request parameters
    String errorCode = request.getParameter("error_code");
    String errorMessage = request.getParameter("error_message");
    String orderId = request.getParameter("order_id");
    String transactionId = request.getParameter("txn_id");

    if (errorMessage == null || errorMessage.isEmpty()) {
        errorMessage = "Payment transaction failed. Please try again.";
    }

    // Log the failed transaction for tracking
    Connection con = null;
    PreparedStatement pstmt = null;

    try {
        con = DBConnection.getOnlineAdmConnection();

        // Update payment status in app_frm table
        String updateQuery = "UPDATE app_frm SET payment_status = 'Failed', " +
                            "verification_remarks = ?, modified_date = CURRENT_TIMESTAMP " +
                            "WHERE form_no = ?";
        pstmt = con.prepareStatement(updateQuery);
        pstmt.setString(1, "Payment failed: " + errorMessage + " (Order: " + orderId + ")");
        pstmt.setString(2, formNo);
        pstmt.executeUpdate();

    } catch (SQLException e) {
        e.printStackTrace();
    } finally {
        try {
            if (pstmt != null) pstmt.close();
            if (con != null) con.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Payment Failed - Online Admission System</title>
    <link rel="stylesheet" href="../css/style.css">
    <style>
        .failure-icon {
            width: 80px;
            height: 80px;
            background-color: #e74c3c;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 20px;
        }
        .failure-icon::before {
            content: "\00D7";
            font-size: 50px;
            color: white;
            font-weight: bold;
        }
        .failure-container {
            text-align: center;
            max-width: 600px;
            margin: 0 auto;
        }
        .failure-container h2 {
            color: #e74c3c;
            border-bottom: none;
        }
        .error-details {
            background: #fff3f3;
            border: 1px solid #f5c6cb;
            border-radius: 8px;
            padding: 20px;
            margin: 20px 0;
            text-align: left;
        }
        .error-details table {
            width: 100%;
        }
        .error-details td {
            padding: 8px 0;
            vertical-align: top;
        }
        .error-details td:first-child {
            font-weight: 600;
            width: 40%;
            color: #666;
        }
        .help-section {
            background: #f8f9fa;
            border-radius: 8px;
            padding: 20px;
            margin: 20px 0;
            text-align: left;
        }
        .help-section h4 {
            margin-top: 0;
            color: #2c3e50;
        }
        .help-section ul {
            margin-left: 20px;
        }
        .help-section li {
            margin-bottom: 8px;
        }
        .button-group {
            margin-top: 30px;
        }
        .button-group .btn {
            margin: 0 10px;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Payment Status</p>
    </div>

    <%@ include file="../menuHover.jsp" %>

    <div class="container">
        <div class="form-container failure-container">
            <div class="failure-icon"></div>

            <h2>Payment Failed</h2>

            <p style="font-size: 18px; color: #666; margin-bottom: 20px;">
                Unfortunately, your payment could not be processed.
            </p>

            <div class="error-details">
                <h4 style="margin-top: 0; color: #c0392b;">Transaction Details</h4>
                <table>
                    <tr>
                        <td>Form Number:</td>
                        <td><strong><%= formNo != null ? formNo : "N/A" %></strong></td>
                    </tr>
                    <tr>
                        <td>Student Name:</td>
                        <td><%= userName != null ? userName : "N/A" %></td>
                    </tr>
                    <% if (orderId != null && !orderId.isEmpty()) { %>
                    <tr>
                        <td>Order ID:</td>
                        <td><%= orderId %></td>
                    </tr>
                    <% } %>
                    <% if (transactionId != null && !transactionId.isEmpty()) { %>
                    <tr>
                        <td>Transaction ID:</td>
                        <td><%= transactionId %></td>
                    </tr>
                    <% } %>
                    <% if (errorCode != null && !errorCode.isEmpty()) { %>
                    <tr>
                        <td>Error Code:</td>
                        <td><%= errorCode %></td>
                    </tr>
                    <% } %>
                    <tr>
                        <td>Error Message:</td>
                        <td style="color: #c0392b;"><%= errorMessage %></td>
                    </tr>
                    <tr>
                        <td>Timestamp:</td>
                        <td><%= new java.text.SimpleDateFormat("dd-MMM-yyyy HH:mm:ss").format(new java.util.Date()) %></td>
                    </tr>
                </table>
            </div>

            <div class="help-section">
                <h4>Common Reasons for Payment Failure</h4>
                <ul>
                    <li>Insufficient balance in your account</li>
                    <li>Incorrect card details or CVV</li>
                    <li>Card expired or blocked for online transactions</li>
                    <li>Bank server issues or network timeout</li>
                    <li>Transaction limit exceeded</li>
                    <li>OTP entered incorrectly or expired</li>
                </ul>
            </div>

            <div class="help-section">
                <h4>What You Can Do</h4>
                <ul>
                    <li>Check your bank account - if amount was debited, it will be refunded within 5-7 business days</li>
                    <li>Verify your card/account has sufficient balance</li>
                    <li>Ensure your card is enabled for online transactions</li>
                    <li>Try using a different payment method</li>
                    <li>If the problem persists, contact your bank</li>
                </ul>
            </div>

            <div class="alert alert-warning">
                <strong>Important:</strong> If the amount was deducted from your account despite this failure message,
                please save this page and contact our support team with the transaction details.
                The amount will be refunded within 5-7 business days.
            </div>

            <div class="button-group">
                <a href="pay.jsp" class="btn btn-primary">Try Again</a>
                <a href="course.jsp" class="btn btn-secondary">Back to Course Selection</a>
                <a href="formStatus.jsp" class="btn btn-secondary">Check Form Status</a>
            </div>

            <p style="margin-top: 30px; color: #888; font-size: 14px;">
                Support Email: support@onlineadmission.edu | Helpline: 1800-XXX-XXXX
            </p>
        </div>
    </div>

    <div class="footer">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>
</body>
</html>
