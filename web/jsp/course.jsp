<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="databasefile.DBConnection" %>
<%@ page import="business.GenerateFormNumber" %>
<%
    // Course Selection and Form Generation Page
    String userId = (String) session.getAttribute("userId");
    if (userId == null || userId.isEmpty()) {
        response.sendRedirect("../login.jsp");
        return;
    }

    String userName = (String) session.getAttribute("userName");
    String instituteCode = (String) session.getAttribute("instituteCode");
    String formNo = (String) session.getAttribute("formNo");

    String message = "";
    String messageType = "";
    boolean formGenerated = false;
    String generatedFormNo = "";

    // Check if educational details are complete
    boolean eduDetailsComplete = false;
    Connection checkCon = null;
    PreparedStatement checkPstmt = null;
    ResultSet checkRs = null;

    try {
        checkCon = DBConnection.getOnlineAdmConnection();
        String checkQuery = "SELECT COUNT(*) FROM edu_detail WHERE marksheet_no = ?";
        checkPstmt = checkCon.prepareStatement(checkQuery);
        checkPstmt.setString(1, userId);
        checkRs = checkPstmt.executeQuery();
        if (checkRs.next() && checkRs.getInt(1) > 0) {
            eduDetailsComplete = true;
        }
    } catch (SQLException e) {
        e.printStackTrace();
    } finally {
        try { if (checkRs != null) checkRs.close(); if (checkPstmt != null) checkPstmt.close(); if (checkCon != null) checkCon.close(); } catch (SQLException e) {}
    }

    // Handle form submission
    String selectedCourse = request.getParameter("course_code");

    if (selectedCourse != null && !selectedCourse.isEmpty() && !"0".equals(selectedCourse)) {
        // Generate form number using business class
        GenerateFormNumber gfn = new GenerateFormNumber();
        String result = gfn.generateFormNo(request, response, userId, selectedCourse, instituteCode);

        if (result.startsWith("ERROR:")) {
            message = result.replace("ERROR: ", "");
            messageType = "error";
        } else {
            generatedFormNo = result;
            formGenerated = true;
            message = "Form generated successfully! Your form number is: " + generatedFormNo;
            messageType = "success";
            session.setAttribute("formNo", generatedFormNo);
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Course Selection - Online Admission System</title>
    <link rel="stylesheet" href="../css/style.css">
    <style>
        .course-card { background: white; border-radius: 12px; box-shadow: 0 4px 20px rgba(0,0,0,0.1); overflow: hidden; max-width: 700px; margin: 0 auto; }
        .course-header { background: linear-gradient(135deg, #3498db 0%, #2980b9 100%); color: white; padding: 25px; text-align: center; }
        .course-header h2 { margin: 0; font-size: 1.8em; }
        .course-body { padding: 30px; }
        .form-generated-box { background: #d4edda; border: 1px solid #c3e6cb; border-radius: 12px; padding: 30px; text-align: center; margin-bottom: 25px; }
        .form-generated-box h3 { color: #155724; margin: 0 0 15px; font-size: 1.5em; }
        .form-number { font-size: 2em; font-weight: bold; color: #27ae60; background: white; padding: 15px 30px; border-radius: 8px; display: inline-block; margin: 15px 0; border: 2px dashed #27ae60; }
        .action-buttons { display: flex; gap: 15px; justify-content: center; margin-top: 25px; flex-wrap: wrap; }
        .action-buttons .btn { min-width: 150px; padding: 15px 25px; font-size: 1.1em; }
        .existing-forms { margin-top: 30px; padding-top: 20px; border-top: 1px solid #eee; }
        .existing-forms h4 { color: #2c3e50; margin-bottom: 15px; }
        .existing-forms table { width: 100%; border-collapse: collapse; }
        .existing-forms th, .existing-forms td { padding: 12px; text-align: left; border-bottom: 1px solid #eee; }
        .existing-forms th { background: #f8f9fa; color: #666; }
    </style>
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Course Selection</p>
    </div>

    <%@ include file="../menuHover.jsp" %>

    <div class="container">
        <div class="course-card">
            <div class="course-header">
                <h2>Select Course for Admission</h2>
                <p style="margin:10px 0 0;opacity:0.9;">Choose your desired course and generate application form</p>
            </div>

            <div class="course-body">
                <% if (!eduDetailsComplete) { %>
                    <div class="alert alert-warning">
                        <strong>Incomplete Details!</strong> Please complete your educational details before selecting a course.
                        <br><a href="degEduInfo.jsp" style="color:#856404;">Click here to fill educational details</a>
                    </div>
                <% } else if (formGenerated) { %>
                    <div class="form-generated-box">
                        <h3>Application Form Generated Successfully!</h3>
                        <div class="form-number"><%= generatedFormNo %></div>
                        <p style="color:#155724;margin:0;">Please save this form number for future reference.</p>
                    </div>

                    <div class="action-buttons">
                        <a href="pay.jsp" class="btn btn-success">Pay Prospectus Fee</a>
                        <a href="print_dp.jsp" class="btn btn-primary">Print Form</a>
                        <a href="formStatus.jsp" class="btn btn-secondary">Check Status</a>
                    </div>
                <% } else { %>
                    <% if (!message.isEmpty()) { %>
                        <div class="alert alert-<%= messageType %>">
                            <%= message %>
                        </div>
                    <% } %>

                    <div class="alert alert-info">
                        <strong>Congratulations!</strong> You have successfully completed your educational details.
                        Now please select the course for which you want to apply.
                    </div>

                    <form action="course.jsp" method="post" id="courseForm">
                        <input type="hidden" name="marksheet_no" value="<%= userId %>">
                        <input type="hidden" name="institute_code" value="<%= instituteCode %>">

                        <div class="form-group">
                            <label class="required">Select Course</label>
                            <select name="course_code" id="course_code" required style="font-size:1.1em;padding:15px;">
                                <option value="">-- Select Course --</option>
                                <%
                                    Connection con = null;
                                    PreparedStatement pstmt = null;
                                    ResultSet rs = null;

                                    try {
                                        con = DBConnection.getAdminConnection();
                                        String query = "SELECT stream_code, stream_name, year_name FROM streams " +
                                                      "WHERE institute_code = ? AND is_active = 'Yes' ORDER BY stream_name";
                                        pstmt = con.prepareStatement(query);
                                        pstmt.setString(1, instituteCode);
                                        rs = pstmt.executeQuery();

                                        while (rs.next()) {
                                            String code = rs.getString("stream_code");
                                            String name = rs.getString("stream_name");
                                            String year = rs.getString("year_name");
                                %>
                                            <option value="<%= code %>"><%= name %> - <%= year %></option>
                                <%
                                        }
                                    } catch (SQLException e) {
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
                                %>
                            </select>
                        </div>

                        <div class="form-group text-center mt-20">
                            <button type="submit" class="btn btn-success" style="font-size:1.2em;padding:15px 40px;">
                                Submit &amp; Generate Form
                            </button>
                        </div>
                    </form>

                    <div class="alert alert-warning mt-20">
                        <strong>Note:</strong> Once you submit and the form number is generated,
                        you will be redirected to the payment page to pay the prospectus fee of Rs. 100/-.
                    </div>
                <% } %>

                <%-- Show existing forms if any --%>
                <%
                    Connection formCon = null;
                    PreparedStatement formPstmt = null;
                    ResultSet formRs = null;
                    boolean hasExistingForms = false;

                    try {
                        formCon = DBConnection.getOnlineAdmConnection();
                        String formQuery = "SELECT form_no, course_name, verified, application_date FROM app_frm " +
                                          "WHERE marksheet_no = ? ORDER BY application_date DESC";
                        formPstmt = formCon.prepareStatement(formQuery);
                        formPstmt.setString(1, userId);
                        formRs = formPstmt.executeQuery();

                        if (formRs.isBeforeFirst()) {
                            hasExistingForms = true;
                %>
                            <div class="existing-forms">
                                <h4>Your Application Forms</h4>
                                <table>
                                    <thead>
                                        <tr>
                                            <th>Form No</th>
                                            <th>Course</th>
                                            <th>Status</th>
                                            <th>Date</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                    <%
                                        while (formRs.next()) {
                                            String fNo = formRs.getString("form_no");
                                            String cName = formRs.getString("course_name");
                                            String status = formRs.getString("verified");
                                            java.sql.Timestamp appDate = formRs.getTimestamp("application_date");
                                    %>
                                        <tr>
                                            <td><strong><%= fNo %></strong></td>
                                            <td><%= cName != null ? cName : "-" %></td>
                                            <td>
                                                <span class="badge badge-<%= "Verified".equals(status) ? "verified" : ("Rejected".equals(status) ? "rejected" : "pending") %>">
                                                    <%= status != null ? status : "Pending" %>
                                                </span>
                                            </td>
                                            <td><%= appDate != null ? new java.text.SimpleDateFormat("dd-MMM-yyyy").format(appDate) : "-" %></td>
                                        </tr>
                                    <%
                                        }
                                    %>
                                    </tbody>
                                </table>
                            </div>
                <%
                        }
                    } catch (SQLException e) {
                        e.printStackTrace();
                    } finally {
                        try { if (formRs != null) formRs.close(); if (formPstmt != null) formPstmt.close(); if (formCon != null) formCon.close(); } catch (SQLException e) {}
                    }
                %>
            </div>
        </div>
    </div>

    <div class="footer">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>

    <script>
        document.getElementById('courseForm') && (document.getElementById('courseForm').onsubmit = function() {
            var select = document.getElementById('course_code');
            if (!select.value) {
                alert('Please select a course');
                return false;
            }
            return confirm('Are you sure you want to generate an application form for this course?');
        });
    </script>
</body>
</html>
