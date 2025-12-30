<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="databasefile.DBConnection" %>
<%
    // Web Form List - Admin/User form search and verification interface
    // This page allows users to search for application forms and verify/reject them

    String userId = (String) session.getAttribute("userId");
    String userRole = (String) session.getAttribute("userRole");

    // Set the user attribute to indicate a user (admin) is logged in
    // This controls visibility of verify/reject buttons on educational detail pages
    session.setAttribute("user", "user");

    // Check verification/rejection messages from session
    String verifyMsg = (String) session.getAttribute("verify");
    String rejectMsg = (String) session.getAttribute("reject");

    // Clear the messages after reading
    session.removeAttribute("verify");
    session.removeAttribute("reject");

    // Get search criteria from request
    String criteria = request.getParameter("criteria");
    String searchType = request.getParameter("searchType");
    if (searchType == null) searchType = "form_no";

    // Variables for search result
    String studentName = null;
    String studentFormNo = null;
    String eduUrl = null;
    String instituteCode = null;
    String marksheetNo = null;
    boolean searchPerformed = criteria != null && !criteria.trim().isEmpty();
    boolean found = false;
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Web Form List - Online Admission System</title>
    <link rel="stylesheet" href="../css/style.css">
    <style>
        .search-container {
            background: #f8f9fa;
            padding: 25px;
            border-radius: 8px;
            margin-bottom: 20px;
        }
        .search-container h3 {
            margin-top: 0;
            color: #2c3e50;
        }
        .search-form {
            display: flex;
            gap: 15px;
            flex-wrap: wrap;
            align-items: flex-end;
        }
        .search-form .form-group {
            margin-bottom: 0;
        }
        .search-form input[type="text"] {
            width: 300px;
        }
        .result-card {
            background: white;
            border: 1px solid #ddd;
            border-radius: 8px;
            padding: 20px;
            margin: 20px 0;
        }
        .result-card.found {
            border-left: 4px solid #27ae60;
        }
        .result-card.not-found {
            border-left: 4px solid #e74c3c;
        }
        .result-card h4 {
            margin-top: 0;
            color: #2c3e50;
        }
        .result-card a.student-link {
            display: inline-block;
            padding: 10px 20px;
            background: #3498db;
            color: white;
            text-decoration: none;
            border-radius: 4px;
            margin-top: 15px;
        }
        .result-card a.student-link:hover {
            background: #2980b9;
        }
        .status-badges {
            margin: 10px 0;
        }
        .recent-forms {
            margin-top: 30px;
        }
        .recent-forms table {
            width: 100%;
            border-collapse: collapse;
        }
        .recent-forms th, .recent-forms td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #ddd;
        }
        .recent-forms th {
            background: #34495e;
            color: white;
        }
        .recent-forms tr:hover {
            background: #f5f5f5;
        }
        .action-link {
            color: #3498db;
            text-decoration: none;
        }
        .action-link:hover {
            text-decoration: underline;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Web Form Search & Verification</p>
    </div>

    <%@ include file="../menuHover.jsp" %>

    <div class="container">
        <div class="form-container" style="max-width: 900px;">
            <h2>Search Application Forms</h2>

            <%-- Display verification/rejection messages --%>
            <% if (verifyMsg != null && "verified".equals(verifyMsg)) { %>
                <div class="alert alert-success">
                    Form has been verified successfully and email notification has been sent to the student.
                </div>
            <% } %>

            <% if (rejectMsg != null && "rejected".equals(rejectMsg)) { %>
                <div class="alert alert-warning">
                    Form has been rejected. Email notification with reason has been sent to the student.
                </div>
            <% } %>

            <div class="search-container">
                <h3>Search Student Form</h3>
                <form action="webFormList.jsp" method="get" class="search-form">
                    <div class="form-group">
                        <label>Search By:</label>
                        <select name="searchType">
                            <option value="form_no" <%= "form_no".equals(searchType) ? "selected" : "" %>>Form Number</option>
                            <option value="marksheet" <%= "marksheet".equals(searchType) ? "selected" : "" %>>Marksheet Number</option>
                            <option value="name" <%= "name".equals(searchType) ? "selected" : "" %>>Student Name</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Search Value:</label>
                        <input type="text" name="criteria" value="<%= criteria != null ? criteria : "" %>"
                               placeholder="Enter search value..." required>
                    </div>
                    <div class="form-group">
                        <button type="submit" class="btn btn-primary">Search</button>
                    </div>
                </form>
            </div>

            <%-- Search Results --%>
            <%
                if (searchPerformed) {
                    Connection con = null;
                    PreparedStatement pstmt = null;
                    ResultSet rs = null;

                    try {
                        con = DBConnection.getOnlineAdmConnection();
                        String query = "";

                        if ("form_no".equals(searchType)) {
                            query = "SELECT af.form_no, af.marksheet_no, af.institute_code, af.verified, " +
                                   "sr.first_name, sr.last_name, sr.middle_name " +
                                   "FROM app_frm af " +
                                   "JOIN std_registration sr ON af.marksheet_no = sr.marksheet_no " +
                                   "WHERE af.form_no = ?";
                        } else if ("marksheet".equals(searchType)) {
                            query = "SELECT af.form_no, af.marksheet_no, af.institute_code, af.verified, " +
                                   "sr.first_name, sr.last_name, sr.middle_name " +
                                   "FROM app_frm af " +
                                   "JOIN std_registration sr ON af.marksheet_no = sr.marksheet_no " +
                                   "WHERE af.marksheet_no = ?";
                        } else {
                            // Search by name
                            query = "SELECT af.form_no, af.marksheet_no, af.institute_code, af.verified, " +
                                   "sr.first_name, sr.last_name, sr.middle_name " +
                                   "FROM app_frm af " +
                                   "JOIN std_registration sr ON af.marksheet_no = sr.marksheet_no " +
                                   "WHERE LOWER(sr.first_name) LIKE LOWER(?) OR LOWER(sr.last_name) LIKE LOWER(?)";
                        }

                        pstmt = con.prepareStatement(query);

                        if ("name".equals(searchType)) {
                            pstmt.setString(1, "%" + criteria + "%");
                            pstmt.setString(2, "%" + criteria + "%");
                        } else {
                            pstmt.setString(1, criteria);
                        }

                        rs = pstmt.executeQuery();

                        if (rs.next()) {
                            found = true;
                            studentFormNo = rs.getString("form_no");
                            marksheetNo = rs.getString("marksheet_no");
                            instituteCode = rs.getString("institute_code");
                            String status = rs.getString("verified");
                            String firstName = rs.getString("first_name");
                            String lastName = rs.getString("last_name");
                            String middleName = rs.getString("middle_name");

                            studentName = firstName + " " +
                                         (middleName != null ? middleName + " " : "") +
                                         lastName;

                            // Set form number as session attribute for verify/reject
                            session.setAttribute("applicationFormNo", studentFormNo);

                            // Get URL for educational details page based on institute
                            Connection adminCon = DBConnection.getAdminConnection();
                            PreparedStatement urlPstmt = adminCon.prepareStatement(
                                "SELECT url_name FROM get_url WHERE institute_code = ?");
                            urlPstmt.setString(1, instituteCode);
                            ResultSet urlRs = urlPstmt.executeQuery();
                            if (urlRs.next()) {
                                eduUrl = urlRs.getString("url_name");
                            }
                            urlRs.close();
                            urlPstmt.close();
                            adminCon.close();
            %>
                            <div class="result-card found">
                                <h4>Student Found</h4>
                                <table>
                                    <tr>
                                        <td style="width: 150px;"><strong>Form Number:</strong></td>
                                        <td><%= studentFormNo %></td>
                                    </tr>
                                    <tr>
                                        <td><strong>Student Name:</strong></td>
                                        <td><%= studentName %></td>
                                    </tr>
                                    <tr>
                                        <td><strong>Marksheet No:</strong></td>
                                        <td><%= marksheetNo %></td>
                                    </tr>
                                    <tr>
                                        <td><strong>Status:</strong></td>
                                        <td>
                                            <span class="badge badge-<%= "Verified".equals(status) ? "verified" : ("Rejected".equals(status) ? "rejected" : "pending") %>">
                                                <%= status != null ? status : "Pending" %>
                                            </span>
                                        </td>
                                    </tr>
                                </table>
                                <a href="<%= eduUrl != null ? eduUrl : "degEduInfo.jsp" %>?marksheet=<%= marksheetNo %>&viewMode=admin"
                                   class="student-link">View & Verify Form</a>
                            </div>
            <%
                        } else {
            %>
                            <div class="result-card not-found">
                                <h4>No Results Found</h4>
                                <p>No student application form found matching "<strong><%= criteria %></strong>"</p>
                                <p style="color: #666; margin-top: 10px;">
                                    Please check the search criteria and try again.
                                </p>
                            </div>
            <%
                        }
                    } catch (SQLException e) {
            %>
                        <div class="alert alert-error">
                            Error searching forms: <%= e.getMessage() %>
                        </div>
            <%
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
                }
            %>

            <%-- Recent Forms Table --%>
            <div class="recent-forms">
                <h3>Recent Application Forms</h3>
                <table>
                    <thead>
                        <tr>
                            <th>Form No</th>
                            <th>Student Name</th>
                            <th>Marksheet No</th>
                            <th>Course</th>
                            <th>Date</th>
                            <th>Status</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        Connection con = null;
                        PreparedStatement pstmt = null;
                        ResultSet rs = null;

                        try {
                            con = DBConnection.getOnlineAdmConnection();
                            String query = "SELECT af.form_no, af.marksheet_no, af.course_name, " +
                                          "af.application_date, af.verified, " +
                                          "sr.first_name, sr.last_name " +
                                          "FROM app_frm af " +
                                          "JOIN std_registration sr ON af.marksheet_no = sr.marksheet_no " +
                                          "ORDER BY af.application_date DESC LIMIT 20";
                            pstmt = con.prepareStatement(query);
                            rs = pstmt.executeQuery();

                            while (rs.next()) {
                                String formNo = rs.getString("form_no");
                                String msNo = rs.getString("marksheet_no");
                                String course = rs.getString("course_name");
                                Timestamp appDate = rs.getTimestamp("application_date");
                                String status = rs.getString("verified");
                                String fName = rs.getString("first_name");
                                String lName = rs.getString("last_name");
                    %>
                        <tr>
                            <td><%= formNo %></td>
                            <td><%= fName + " " + lName %></td>
                            <td><%= msNo %></td>
                            <td><%= course != null ? course : "-" %></td>
                            <td><%= appDate != null ? new java.text.SimpleDateFormat("dd-MMM-yyyy").format(appDate) : "-" %></td>
                            <td>
                                <span class="badge badge-<%= "Verified".equals(status) ? "verified" : ("Rejected".equals(status) ? "rejected" : "pending") %>">
                                    <%= status != null ? status : "Pending" %>
                                </span>
                            </td>
                            <td>
                                <a href="webFormList.jsp?criteria=<%= formNo %>&searchType=form_no" class="action-link">View</a>
                            </td>
                        </tr>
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
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <div class="footer">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>
</body>
</html>
