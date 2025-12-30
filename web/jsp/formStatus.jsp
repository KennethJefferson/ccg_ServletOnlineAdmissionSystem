<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="databasefile.DBConnection" %>
<%
    // Check if user is logged in
    String userId = (String) session.getAttribute("userId");
    if (userId == null || userId.isEmpty()) {
        response.sendRedirect("../login.jsp");
        return;
    }
    String userName = (String) session.getAttribute("userName");
    // TODO: Chunk 2 - Full implementation
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Form Status - Online Admission System</title>
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Application Status</p>
    </div>

    <%@ include file="../menuHover.jsp" %>

    <div class="container">
        <div class="form-container" style="max-width: 800px;">
            <h2>Your Application Status</h2>

            <table class="data-table">
                <tr>
                    <th>Form Number</th>
                    <th>Course</th>
                    <th>Application Date</th>
                    <th>Payment Status</th>
                    <th>Verification Status</th>
                </tr>
                <%
                    Connection con = null;
                    PreparedStatement pstmt = null;
                    ResultSet rs = null;

                    try {
                        con = DBConnection.getOnlineAdmConnection();
                        String query = "SELECT form_no, course_name, application_date, payment_status, verified " +
                                      "FROM app_frm WHERE marksheet_no = ? ORDER BY application_date DESC";
                        pstmt = con.prepareStatement(query);
                        pstmt.setString(1, userId);
                        rs = pstmt.executeQuery();

                        boolean hasRecords = false;
                        while (rs.next()) {
                            hasRecords = true;
                            String formNo = rs.getString("form_no");
                            String course = rs.getString("course_name");
                            String appDate = rs.getString("application_date");
                            String paymentStatus = rs.getString("payment_status");
                            String verified = rs.getString("verified");
                %>
                    <tr>
                        <td><%= formNo != null ? formNo : "-" %></td>
                        <td><%= course != null ? course : "-" %></td>
                        <td><%= appDate != null ? appDate.substring(0, 10) : "-" %></td>
                        <td>
                            <span class="badge badge-<%= "Completed".equals(paymentStatus) ? "verified" : "pending" %>">
                                <%= paymentStatus != null ? paymentStatus : "Pending" %>
                            </span>
                        </td>
                        <td>
                            <span class="badge badge-<%= "Verified".equals(verified) ? "verified" : ("Rejected".equals(verified) ? "rejected" : "pending") %>">
                                <%= verified != null ? verified : "Pending" %>
                            </span>
                        </td>
                    </tr>
                <%
                        }
                        if (!hasRecords) {
                %>
                    <tr>
                        <td colspan="5" style="text-align: center; color: #666;">
                            No applications found. Please complete the admission form first.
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
            </table>

            <div class="alert alert-info mt-20">
                <strong>Status Guide:</strong>
                <ul style="margin: 10px 0 0 20px;">
                    <li><span class="badge badge-pending">Pending</span> - Awaiting processing</li>
                    <li><span class="badge badge-verified">Verified/Completed</span> - Successfully processed</li>
                    <li><span class="badge badge-rejected">Rejected</span> - Application rejected</li>
                </ul>
            </div>
        </div>
    </div>

    <div class="footer">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>
</body>
</html>
