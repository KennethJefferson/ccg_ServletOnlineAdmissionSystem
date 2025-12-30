<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="databasefile.DBConnection" %>
<%
    String message = "";
    String messageType = "";
    String retrievedPassword = "";

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String marksheetNo = request.getParameter("marksheet_no");
        String email = request.getParameter("email");

        if (marksheetNo != null && !marksheetNo.trim().isEmpty()) {
            Connection con = null;
            PreparedStatement pstmt = null;
            ResultSet rs = null;

            try {
                con = DBConnection.getOnlineAdmConnection();
                String query = "SELECT mobile_no, email_id FROM std_registration WHERE marksheet_no = ?";

                if (email != null && !email.trim().isEmpty()) {
                    query += " AND email_id = ?";
                }

                pstmt = con.prepareStatement(query);
                pstmt.setString(1, marksheetNo.trim());
                if (email != null && !email.trim().isEmpty()) {
                    pstmt.setString(2, email.trim());
                }

                rs = pstmt.executeQuery();

                if (rs.next()) {
                    retrievedPassword = rs.getString("mobile_no");
                    message = "Your password (mobile number) is: " + retrievedPassword;
                    messageType = "success";
                } else {
                    message = "No account found with the provided details. Please check and try again.";
                    messageType = "error";
                }

            } catch (SQLException e) {
                message = "An error occurred. Please try again later.";
                messageType = "error";
                e.printStackTrace();
            } finally {
                try {
                    if (rs != null) rs.close();
                    if (pstmt != null) pstmt.close();
                    if (con != null) con.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        } else {
            message = "Please enter your marksheet number.";
            messageType = "error";
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Forgot Password - Online Admission System</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Password Recovery</p>
    </div>

    <div class="login-container">
        <div class="form-container">
            <h2>Forgot Password</h2>

            <% if (!message.isEmpty()) { %>
                <div class="alert alert-<%= messageType %>">
                    <%= message %>
                </div>
            <% } %>

            <p style="color: #666; margin-bottom: 20px;">
                Enter your marksheet number and email (optional) to retrieve your password.
                Your password is your registered mobile number.
            </p>

            <form action="forgotPassword.jsp" method="post">
                <div class="form-group">
                    <label class="required">Marksheet Number</label>
                    <input type="text" name="marksheet_no" id="marksheet_no"
                           placeholder="Enter your marksheet number" required>
                </div>

                <div class="form-group">
                    <label>Email ID (for verification)</label>
                    <input type="email" name="email" id="email"
                           placeholder="Enter your registered email">
                </div>

                <div class="form-group text-center">
                    <button type="submit" class="btn btn-primary" style="width: 100%;">
                        Retrieve Password
                    </button>
                </div>
            </form>

            <div class="login-links">
                <a href="login.jsp">&laquo; Back to Login</a>
            </div>
        </div>
    </div>

    <div class="footer">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>
</body>
</html>
