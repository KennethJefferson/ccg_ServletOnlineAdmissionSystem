<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="databasefile.DBConnection" %>
<%
    String message = "";
    String messageType = "";
    String retrievedUsername = "";

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String email = request.getParameter("email");
        String firstName = request.getParameter("first_name");
        String lastName = request.getParameter("last_name");
        String mobile = request.getParameter("mobile");

        if ((email != null && !email.trim().isEmpty()) ||
            (mobile != null && !mobile.trim().isEmpty())) {

            Connection con = null;
            PreparedStatement pstmt = null;
            ResultSet rs = null;

            try {
                con = DBConnection.getOnlineAdmConnection();

                StringBuilder query = new StringBuilder("SELECT marksheet_no FROM std_registration WHERE ");
                java.util.List<String> params = new java.util.ArrayList<>();

                if (email != null && !email.trim().isEmpty()) {
                    query.append("email_id = ?");
                    params.add(email.trim());
                } else if (mobile != null && !mobile.trim().isEmpty()) {
                    query.append("mobile_no = ?");
                    params.add(mobile.trim());
                }

                if (firstName != null && !firstName.trim().isEmpty()) {
                    query.append(" AND first_name = ?");
                    params.add(firstName.trim());
                }
                if (lastName != null && !lastName.trim().isEmpty()) {
                    query.append(" AND last_name = ?");
                    params.add(lastName.trim());
                }

                pstmt = con.prepareStatement(query.toString());
                for (int i = 0; i < params.size(); i++) {
                    pstmt.setString(i + 1, params.get(i));
                }

                rs = pstmt.executeQuery();

                if (rs.next()) {
                    retrievedUsername = rs.getString("marksheet_no");
                    message = "Your username (marksheet number) is: " + retrievedUsername;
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
            message = "Please enter either email or mobile number.";
            messageType = "error";
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Forgot Username - Online Admission System</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Username Recovery</p>
    </div>

    <div class="login-container" style="max-width: 500px;">
        <div class="form-container">
            <h2>Forgot Username</h2>

            <% if (!message.isEmpty()) { %>
                <div class="alert alert-<%= messageType %>">
                    <%= message %>
                </div>
            <% } %>

            <p style="color: #666; margin-bottom: 20px;">
                Enter your registered email or mobile number along with your name
                to retrieve your username (marksheet number).
            </p>

            <form action="forgotUsername.jsp" method="post">
                <div class="form-group">
                    <label>Email ID</label>
                    <input type="email" name="email" id="email"
                           placeholder="Enter your registered email">
                </div>

                <div style="text-align: center; margin: 15px 0; color: #666;">
                    - OR -
                </div>

                <div class="form-group">
                    <label>Mobile Number</label>
                    <input type="tel" name="mobile" id="mobile"
                           placeholder="Enter your registered mobile number"
                           pattern="\d{10}" maxlength="10">
                </div>

                <hr style="margin: 20px 0; border: none; border-top: 1px solid #eee;">

                <div class="form-row">
                    <div class="form-group">
                        <label>First Name (for verification)</label>
                        <input type="text" name="first_name" id="first_name"
                               placeholder="Your first name">
                    </div>
                    <div class="form-group">
                        <label>Last Name (for verification)</label>
                        <input type="text" name="last_name" id="last_name"
                               placeholder="Your last name">
                    </div>
                </div>

                <div class="form-group text-center">
                    <button type="submit" class="btn btn-primary" style="width: 100%;">
                        Retrieve Username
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
