<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Check if user is logged in
    String userId = (String) session.getAttribute("userId");
    if (userId == null || userId.isEmpty()) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Get institute code from form and store in session
    String instituteCode = request.getParameter("instituteCode");
    if (instituteCode != null && !instituteCode.isEmpty()) {
        session.setAttribute("instituteCode", instituteCode);
    } else {
        instituteCode = (String) session.getAttribute("instituteCode");
    }

    String userName = (String) session.getAttribute("userName");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Instructions - Online Admission System</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Instructions and Agreement</p>
    </div>

    <%@ include file="menuHover.jsp" %>

    <div class="container">
        <div class="agreement-container">
            <div class="agreement-content">
                <h2 style="color: #c0392b; text-align: center; margin-bottom: 20px;">
                    Important Instructions
                </h2>

                <div class="alert alert-warning">
                    <strong>Please Note:</strong> Kindly read the following instructions carefully before
                    filling in the online admission form and click "I Agree" button at the bottom of the
                    page to proceed to the next form.
                </div>

                <h3>1. Document Requirements</h3>
                <ul>
                    <li>Keep scanned copies of all relevant documents ready before filling the form.</li>
                    <li>Documents should be clear and readable.</li>
                    <li><strong>Passport Size Photo:</strong> Must be in JPG/PNG format, file size less than 30KB.</li>
                    <li><strong>Mark Sheets & Certificates:</strong> Must be in PDF format, file size less than 100KB each.</li>
                </ul>

                <h3>2. Required Documents</h3>
                <ul>
                    <li>Passport size photograph (recent, color)</li>
                    <li>SSC (10th) Mark Sheet</li>
                    <li>HSC (12th) Mark Sheet</li>
                    <li>Leaving Certificate / Transfer Certificate</li>
                    <li>Caste Certificate (for reserved category students only)</li>
                    <li>Sports Certificate (if applicable)</li>
                    <li>Income Certificate (if applicable)</li>
                    <li>Domicile Certificate (if applicable)</li>
                </ul>

                <h3>3. Form Filling Guidelines</h3>
                <ul>
                    <li>Fill in all mandatory fields marked with asterisk (*).</li>
                    <li>Enter your name exactly as it appears on your documents.</li>
                    <li>Double-check all information before submitting.</li>
                    <li>Use valid email ID and mobile number for communication.</li>
                    <li>Ensure date format is correct (DD-MM-YYYY or YYYY-MM-DD).</li>
                </ul>

                <h3>4. Application Process</h3>
                <ul>
                    <li><strong>Step 1:</strong> Fill General Information form with personal details.</li>
                    <li><strong>Step 2:</strong> Fill Educational Details form with academic information.</li>
                    <li><strong>Step 3:</strong> Upload all required documents.</li>
                    <li><strong>Step 4:</strong> Select course for admission.</li>
                    <li><strong>Step 5:</strong> Pay the prospectus fee (Rs. 100/-).</li>
                    <li><strong>Step 6:</strong> Print the application form.</li>
                </ul>

                <h3>5. After Online Application</h3>
                <ul>
                    <li>Take a printout of the completed application form.</li>
                    <li>Visit the college with all original documents for verification.</li>
                    <li>The form will be verified by the college authorities.</li>
                    <li>Merit list will be generated based on marks and category.</li>
                </ul>

                <h3>6. Important Notes</h3>
                <ul>
                    <li>Any incorrect information may lead to rejection of the application.</li>
                    <li>Original documents must be produced during admission.</li>
                    <li>The prospectus fee is non-refundable.</li>
                    <li>Keep your marksheet number and mobile number safe for future login.</li>
                </ul>

                <div style="background: #f9f9f9; padding: 20px; border-radius: 8px; margin-top: 30px;">
                    <h3 style="color: #2c3e50;">Declaration</h3>
                    <p>
                        I hereby declare that all the information provided by me in this application form
                        is true and correct to the best of my knowledge. I understand that any false
                        information or suppression of facts may result in cancellation of my admission.
                    </p>
                </div>

                <div class="agreement-btn">
                    <form action="jsp/stdBasicInfo.jsp" method="post">
                        <input type="hidden" name="instituteCode" value="<%= instituteCode %>">
                        <button type="submit" class="btn btn-success btn-lg">
                            I Agree - Proceed to Application Form
                        </button>
                    </form>
                    <br>
                    <a href="collegeSelection.jsp" class="btn btn-secondary">Go Back</a>
                </div>
            </div>
        </div>
    </div>

    <div class="footer">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>
</body>
</html>
