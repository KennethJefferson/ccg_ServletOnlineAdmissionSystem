<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Registration - Online Admission System</title>
    <link rel="stylesheet" href="css/style.css">
    <script src="js/formcheck_online.js"></script>
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Student Registration</p>
    </div>

    <div class="container">
        <div class="form-container registration-container" style="max-width: 700px;">
            <h2>Student Registration Form</h2>

            <%-- Display error messages if any --%>
            <%
                String errorMessage = (String) request.getAttribute("errorMessage1");
                if (errorMessage != null && !errorMessage.isEmpty()) {
            %>
                <div class="alert alert-error">
                    <%= errorMessage %>
                </div>
            <% } %>

            <form name="ADMRegistrationForm" action="valregistration.jsp" method="post"
                  onsubmit="return checkForm(this)">

                <div class="section-header">Personal Details</div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="required">Marksheet Number / Seat Number</label>
                        <input type="text" name="marksheet_no" id="marksheet_no"
                               placeholder="Enter your HSC marksheet number"
                               maxlength="50" required>
                        <small style="color: #666;">This will be your username for login</small>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="required">Last Name</label>
                        <input type="text" name="last_name" id="last_name"
                               placeholder="Enter last name" maxlength="100" required>
                    </div>
                    <div class="form-group">
                        <label class="required">First Name</label>
                        <input type="text" name="first_name" id="first_name"
                               placeholder="Enter first name" maxlength="100" required>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label>Middle Name</label>
                        <input type="text" name="middle_name" id="middle_name"
                               placeholder="Enter middle name" maxlength="100">
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="required">Father's Name</label>
                        <input type="text" name="father_name" id="father_name"
                               placeholder="Enter father's name" maxlength="100" required>
                    </div>
                    <div class="form-group">
                        <label class="required">Mother's Name</label>
                        <input type="text" name="mother_name" id="mother_name"
                               placeholder="Enter mother's name" maxlength="100" required>
                    </div>
                </div>

                <div class="section-header">Contact Details</div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="required">Mobile Number</label>
                        <input type="tel" name="mobile_no" id="mobile_no"
                               placeholder="Enter 10 digit mobile number"
                               pattern="\d{10}" maxlength="10" required>
                        <small style="color: #666;">This will be your password for login</small>
                    </div>
                    <div class="form-group">
                        <label>Email ID</label>
                        <input type="email" name="email_id" id="email_id"
                               placeholder="Enter email address" maxlength="100">
                    </div>
                </div>

                <div class="form-group text-center mt-20">
                    <button type="submit" class="btn btn-success">Register</button>
                    <button type="reset" class="btn btn-secondary">Clear</button>
                </div>

                <div class="login-links">
                    <p>Already registered? <a href="login.jsp">Login here</a></p>
                </div>
            </form>
        </div>
    </div>

    <div class="footer">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>
</body>
</html>
