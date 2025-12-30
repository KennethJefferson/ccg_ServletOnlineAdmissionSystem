<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="databasefile.DBConnection" %>
<%
    // AJAX endpoint for populating institute dropdown based on college type selection
    // This page returns HTML options for the institute dropdown

    // Get the college type from request parameter
    String collegeType = request.getParameter("collegeType");

    if (collegeType == null || collegeType.isEmpty()) {
        out.println("<option value=''>-- Select Institute --</option>");
        return;
    }

    Connection con = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        // Get connection to admin database
        con = DBConnection.getAdminConnection();

        // Query to get institutes belonging to the selected college type
        String query = "SELECT institute_code, institute_name FROM institute_master " +
                      "WHERE institute_type = ? AND is_active = 'Yes' ORDER BY institute_name";

        pstmt = con.prepareStatement(query);
        pstmt.setString(1, collegeType);

        rs = pstmt.executeQuery();

        // Generate HTML options
        StringBuilder options = new StringBuilder();
        options.append("<option value=''>-- Select Institute --</option>");

        boolean hasInstitutes = false;

        while (rs.next()) {
            hasInstitutes = true;
            String instCode = rs.getString("institute_code");
            String instName = rs.getString("institute_name");
            options.append("<option value='").append(instCode).append("'>");
            options.append(instName).append("</option>");
        }

        if (!hasInstitutes) {
            options.append("<option value=''>-- No Institutes Available --</option>");
        }

        // Output the options
        out.print(options.toString());

    } catch (SQLException e) {
        out.println("<option value=''>-- Error Loading Institutes --</option>");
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
