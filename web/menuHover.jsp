<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="databasefile.DBConnection" %>
<%
    // Menu navigation include file
    // This file is included in all pages to provide consistent navigation

    String userId = (String) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    String instituteCode = (String) session.getAttribute("instituteCode");
    String formStatus = (String) session.getAttribute("formStatus");

    // Get the educational details URL dynamically based on institute
    String eduUrl = "jsp/degEduInfo.jsp"; // Default

    if (instituteCode != null && !instituteCode.isEmpty()) {
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getAdminConnection();
            String query = "SELECT url_name FROM get_url WHERE institute_code = ?";
            pstmt = con.prepareStatement(query);
            pstmt.setString(1, instituteCode);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                eduUrl = rs.getString("url_name");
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
    }

    // Determine current page for active tab highlighting
    String currentPage = request.getRequestURI();
%>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
<style>
    .nav-menu {
        background-color: #34495e;
        padding: 0;
        margin: 0;
        position: sticky;
        top: 0;
        z-index: 100;
    }
    .nav-menu ul {
        list-style: none;
        display: flex;
        justify-content: center;
        flex-wrap: wrap;
        margin: 0;
        padding: 0;
    }
    .nav-menu ul li a {
        display: block;
        padding: 15px 25px;
        color: white;
        text-decoration: none;
        transition: background-color 0.3s ease;
    }
    .nav-menu ul li a:hover {
        background-color: #2c3e50;
    }
    .nav-menu ul li.active a {
        background-color: #2980b9;
    }
    .nav-menu ul li a.disabled {
        color: #888;
        cursor: not-allowed;
    }
    .user-info {
        background-color: #2c3e50;
        color: #ecf0f1;
        padding: 8px 20px;
        text-align: right;
        font-size: 0.9em;
    }
</style>

<% if (userId != null && !userId.isEmpty()) { %>
<div class="user-info">
    Welcome: <strong><%= userName != null ? userName : userId %></strong>
    | User ID: <%= userId %>
    <% if (formStatus != null && !"none".equals(formStatus)) { %>
        | Status: <span class="badge badge-<%= "verified".equals(formStatus) ? "verified" : ("rejected".equals(formStatus) ? "rejected" : "pending") %>">
            <%= formStatus.substring(0, 1).toUpperCase() + formStatus.substring(1) %>
        </span>
    <% } %>
</div>
<% } %>

<nav class="nav-menu">
    <ul>
        <li class="<%= currentPage.contains("stdBasicInfo") ? "active" : "" %>">
            <a href="<%= request.getContextPath() %>/jsp/stdBasicInfo.jsp">General Information</a>
        </li>
        <li class="<%= currentPage.contains("EduInfo") ? "active" : "" %>">
            <a href="<%= request.getContextPath() %>/<%= eduUrl %>">Educational Details</a>
        </li>
        <li class="<%= currentPage.contains("course") ? "active" : "" %>">
            <a href="<%= request.getContextPath() %>/jsp/course.jsp">Course Selection</a>
        </li>
        <li class="<%= currentPage.contains("print") ? "active" : "" %>">
            <a href="<%= request.getContextPath() %>/jsp/print_dp.jsp">Print Form</a>
        </li>
        <li class="<%= currentPage.contains("formStatus") ? "active" : "" %>">
            <a href="<%= request.getContextPath() %>/jsp/formStatus.jsp">Form Status</a>
        </li>
        <%-- Form Status List - Only visible to admin/user role --%>
        <%
            String userRole = (String) session.getAttribute("userRole");
            if ("admin".equals(userRole) || "user".equals(userRole)) {
        %>
        <li class="<%= currentPage.contains("formStatusList") ? "active" : "" %>">
            <a href="<%= request.getContextPath() %>/jsp/formStatusList.jsp">Form Status List</a>
        </li>
        <% } %>
        <li>
            <a href="<%= request.getContextPath() %>/logout.jsp" style="background-color: #c0392b;">Logout</a>
        </li>
    </ul>
</nav>
