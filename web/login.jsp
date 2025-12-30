<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Login - Online Admission System</title>
    <link rel="stylesheet" href="css/style.css">
    <script src="js/formcheck_online.js"></script>
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Student Login</p>
    </div>

    <div class="login-container">
        <div class="form-container">
            <h2>Student Login</h2>

            <%-- Display success message from registration --%>
            <%
                String message = request.getParameter("message");
                if (message != null && !message.isEmpty()) {
            %>
                <div class="alert alert-success">
                    <%= message %>
                </div>
            <% } %>

            <%-- Display error messages --%>
            <%
                String errorMessage = (String) request.getAttribute("errorMessage");
                if (errorMessage != null && !errorMessage.isEmpty()) {
            %>
                <div class="alert alert-error">
                    <%= errorMessage %>
                </div>
            <% } %>

            <form name="loginForm" action="vallogin.jsp" method="post"
                  onsubmit="return checkForm(this)">

                <div class="form-group">
                    <label class="required">Username</label>
                    <input type="text" name="username" id="username"
                           placeholder="Enter your marksheet number"
                           maxlength="50" required>
                </div>

                <div class="form-group">
                    <label class="required">Password</label>
                    <input type="password" name="password" id="password"
                           placeholder="Enter your mobile number"
                           maxlength="15" required>
                </div>

                <div class="form-group text-center">
                    <button type="submit" class="btn btn-primary" style="width: 100%;">Login</button>
                </div>
            </form>

            <div class="login-links">
                <a href="forgotPassword.jsp">Forgot Password?</a>
                <span>|</span>
                <a href="forgotUsername.jsp">Forgot Username?</a>
            </div>

            <hr style="margin: 20px 0; border: none; border-top: 1px solid #eee;">

            <div class="text-center">
                <p>New Student? <a href="registration.jsp" class="btn btn-success" style="display: inline-block; margin-top: 10px;">Register Here</a></p>
            </div>
        </div>
    </div>

    <div class="footer">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>
</body>
</html>
