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

    String instituteCode = (String) session.getAttribute("instituteCode");

    // Get form parameters
    String marksheetNo = request.getParameter("marksheet_no");
    String instCode = request.getParameter("institute_code");
    String instituteType = request.getParameter("institute_type"); // junior, degree, pg

    String preEnrollmentNo = request.getParameter("pre_enrollment_no");
    String sscMonthYear = request.getParameter("ssc_month_year");
    String sscCertNo = request.getParameter("ssc_certificate_no");
    String sscMarksObtainedStr = request.getParameter("ssc_marks_obtained");
    String sscMarksOutofStr = request.getParameter("ssc_marks_outof");
    String sscFirstAttempt = request.getParameter("ssc_first_attempt");

    String hscMonthYear = request.getParameter("hsc_month_year");
    String hscCertNo = request.getParameter("hsc_certificate_no");
    String hscMarksObtainedStr = request.getParameter("hsc_marks_obtained");
    String hscMarksOutofStr = request.getParameter("hsc_marks_outof");
    String hscFirstAttempt = request.getParameter("hsc_first_attempt");
    String hscStream = request.getParameter("hsc_stream");

    String categoryGroup = request.getParameter("category_group");
    String subCategory = request.getParameter("sub_category");

    // Parse numeric values
    int sscMarksObtained = 0, sscMarksOutof = 0;
    int hscMarksObtained = 0, hscMarksOutof = 0;

    try {
        if (sscMarksObtainedStr != null && !sscMarksObtainedStr.isEmpty()) {
            sscMarksObtained = Integer.parseInt(sscMarksObtainedStr);
        }
        if (sscMarksOutofStr != null && !sscMarksOutofStr.isEmpty()) {
            sscMarksOutof = Integer.parseInt(sscMarksOutofStr);
        }
        if (hscMarksObtainedStr != null && !hscMarksObtainedStr.isEmpty()) {
            hscMarksObtained = Integer.parseInt(hscMarksObtainedStr);
        }
        if (hscMarksOutofStr != null && !hscMarksOutofStr.isEmpty()) {
            hscMarksOutof = Integer.parseInt(hscMarksOutofStr);
        }
    } catch (NumberFormatException e) {
        // Use defaults
    }

    // Calculate percentages
    double sscPercentage = 0.0, hscPercentage = 0.0;
    if (sscMarksOutof > 0) {
        sscPercentage = (double) sscMarksObtained / sscMarksOutof * 100;
    }
    if (hscMarksOutof > 0) {
        hscPercentage = (double) hscMarksObtained / hscMarksOutof * 100;
    }

    Connection con = null;
    PreparedStatement pstmt = null;

    try {
        con = DBConnection.getOnlineAdmConnection();

        // Check if record exists
        String checkQuery = "SELECT COUNT(*), form_no FROM edu_detail WHERE marksheet_no = ? GROUP BY form_no";
        pstmt = con.prepareStatement(checkQuery);
        pstmt.setString(1, marksheetNo);
        ResultSet rs = pstmt.executeQuery();

        String formNo = null;
        int count = 0;
        if (rs.next()) {
            count = rs.getInt(1);
            formNo = rs.getString("form_no");
        }
        rs.close();
        pstmt.close();

        String query;
        if (count > 0 && formNo != null) {
            // Update existing record
            query = "UPDATE edu_detail SET " +
                    "institute_code = ?, pre_enrollment_no = ?, " +
                    "ssc_month_year = ?, ssc_certificate_no = ?, " +
                    "ssc_marks_obtained = ?, ssc_marks_outof = ?, ssc_percentage = ?, ssc_first_attempt = ?, " +
                    "hsc_month_year = ?, hsc_certificate_no = ?, " +
                    "hsc_marks_obtained = ?, hsc_marks_outof = ?, hsc_percentage = ?, hsc_first_attempt = ?, " +
                    "hsc_stream = ?, category_group = ?, sub_category = ?, " +
                    "modified_date = CURRENT_TIMESTAMP " +
                    "WHERE marksheet_no = ? AND form_no = ?";

            pstmt = con.prepareStatement(query);
            int i = 1;
            pstmt.setString(i++, instCode);
            pstmt.setString(i++, preEnrollmentNo);
            pstmt.setString(i++, sscMonthYear);
            pstmt.setString(i++, sscCertNo);
            pstmt.setInt(i++, sscMarksObtained);
            pstmt.setInt(i++, sscMarksOutof);
            pstmt.setDouble(i++, sscPercentage);
            pstmt.setString(i++, sscFirstAttempt);
            pstmt.setString(i++, hscMonthYear);
            pstmt.setString(i++, hscCertNo);
            pstmt.setInt(i++, hscMarksObtained);
            pstmt.setInt(i++, hscMarksOutof);
            pstmt.setDouble(i++, hscPercentage);
            pstmt.setString(i++, hscFirstAttempt);
            pstmt.setString(i++, hscStream);
            pstmt.setString(i++, categoryGroup);
            pstmt.setString(i++, subCategory);
            pstmt.setString(i++, marksheetNo);
            pstmt.setString(i++, formNo);

        } else {
            // Generate new form number
            // Format: INST_CODE + Year + Sequential number
            String yearPart = String.valueOf(java.util.Calendar.getInstance().get(java.util.Calendar.YEAR));
            String seqQuery = "SELECT COALESCE(MAX(serial_no), 0) + 1 FROM app_frm WHERE institute_code = ?";
            PreparedStatement seqStmt = con.prepareStatement(seqQuery);
            seqStmt.setString(1, instCode);
            ResultSet seqRs = seqStmt.executeQuery();
            int seqNo = 1;
            if (seqRs.next()) {
                seqNo = seqRs.getInt(1);
            }
            seqRs.close();
            seqStmt.close();

            formNo = instCode + yearPart + String.format("%05d", seqNo);

            // Insert new record
            query = "INSERT INTO edu_detail " +
                    "(marksheet_no, form_no, institute_code, pre_enrollment_no, " +
                    "ssc_month_year, ssc_certificate_no, ssc_marks_obtained, ssc_marks_outof, ssc_percentage, ssc_first_attempt, " +
                    "hsc_month_year, hsc_certificate_no, hsc_marks_obtained, hsc_marks_outof, hsc_percentage, hsc_first_attempt, " +
                    "hsc_stream, category_group, sub_category, created_date) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, CURRENT_TIMESTAMP)";

            pstmt = con.prepareStatement(query);
            int i = 1;
            pstmt.setString(i++, marksheetNo);
            pstmt.setString(i++, formNo);
            pstmt.setString(i++, instCode);
            pstmt.setString(i++, preEnrollmentNo);
            pstmt.setString(i++, sscMonthYear);
            pstmt.setString(i++, sscCertNo);
            pstmt.setInt(i++, sscMarksObtained);
            pstmt.setInt(i++, sscMarksOutof);
            pstmt.setDouble(i++, sscPercentage);
            pstmt.setString(i++, sscFirstAttempt);
            pstmt.setString(i++, hscMonthYear);
            pstmt.setString(i++, hscCertNo);
            pstmt.setInt(i++, hscMarksObtained);
            pstmt.setInt(i++, hscMarksOutof);
            pstmt.setDouble(i++, hscPercentage);
            pstmt.setString(i++, hscFirstAttempt);
            pstmt.setString(i++, hscStream);
            pstmt.setString(i++, categoryGroup);
            pstmt.setString(i++, subCategory);
        }

        int result = pstmt.executeUpdate();

        if (result > 0) {
            // Store form number in session
            session.setAttribute("formNo", formNo);
            session.setAttribute("update", "update");

            // Redirect to course selection page
            response.sendRedirect("course.jsp");
        } else {
            request.setAttribute("errorMessage", "Failed to save educational details. Please try again.");
            // Redirect back based on institute type
            String redirectPage = "degEduInfo.jsp";
            if ("junior".equals(instituteType)) {
                redirectPage = "juniorEduInfo.jsp";
            } else if ("pg".equals(instituteType)) {
                redirectPage = "pgEduInfo.jsp";
            }
            request.getRequestDispatcher(redirectPage).forward(request, response);
        }

    } catch (SQLException e) {
        request.setAttribute("errorMessage", "Database error: " + e.getMessage());
        request.getRequestDispatcher("degEduInfo.jsp").forward(request, response);
        e.printStackTrace();
    } finally {
        try {
            if (pstmt != null) pstmt.close();
            if (con != null) con.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
%>
