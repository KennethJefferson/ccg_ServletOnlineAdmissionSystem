<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.*" %>
<%@ page import="databasefile.DBConnection" %>
<%
    // Check if user is logged in
    String userId = (String) session.getAttribute("userId");
    if (userId == null || userId.isEmpty()) {
        response.sendRedirect("../login.jsp");
        return;
    }

    String instituteCode = (String) session.getAttribute("instituteCode");
    String generalInfoExists = (String) session.getAttribute("generalInfoExists");

    // Get all form parameters
    String marksheetNo = request.getParameter("marksheet_no");
    String aadharNo = request.getParameter("aadhar_no");
    String grnNo = request.getParameter("grn_no");
    String studentId = request.getParameter("student_id");

    String permAddress = request.getParameter("permanent_address");
    String permCity = request.getParameter("permanent_city");
    String permState = request.getParameter("permanent_state");
    String permPincode = request.getParameter("permanent_pincode");

    String localAddress = request.getParameter("local_address");
    String localCity = request.getParameter("local_city");
    String localState = request.getParameter("local_state");
    String localPincode = request.getParameter("local_pincode");

    String nativeAddress = request.getParameter("native_address");
    String nativeCity = request.getParameter("native_city");
    String nativeState = request.getParameter("native_state");
    String nativePincode = request.getParameter("native_pincode");

    String birthDateStr = request.getParameter("birth_date");
    String birthPlace = request.getParameter("birth_place");
    String gender = request.getParameter("gender");
    String noOfChildrenStr = request.getParameter("no_of_children");
    int noOfChildren = 0;
    try {
        if (noOfChildrenStr != null && !noOfChildrenStr.isEmpty()) {
            noOfChildren = Integer.parseInt(noOfChildrenStr);
        }
    } catch (NumberFormatException e) {
        noOfChildren = 0;
    }

    String caste = request.getParameter("caste");
    String subCaste = request.getParameter("sub_caste");
    String religion = request.getParameter("religion");
    String nationality = request.getParameter("nationality");
    String motherTongue = request.getParameter("mother_tongue");
    String parentMobile = request.getParameter("parent_mobile");
    String parentEmail = request.getParameter("parent_email");
    String lastCollege = request.getParameter("last_college");
    String isMaharashtra = request.getParameter("is_maharashtra");
    String isVoter = request.getParameter("is_voter");
    String voterState = request.getParameter("voter_state");
    String voterDistrict = request.getParameter("voter_district");

    // Parse birth date
    java.sql.Date birthDate = null;
    if (birthDateStr != null && !birthDateStr.isEmpty()) {
        try {
            birthDate = java.sql.Date.valueOf(birthDateStr);
        } catch (IllegalArgumentException e) {
            // Try alternative format
            try {
                SimpleDateFormat sdf = new SimpleDateFormat("dd-MM-yyyy");
                java.util.Date parsed = sdf.parse(birthDateStr);
                birthDate = new java.sql.Date(parsed.getTime());
            } catch (ParseException pe) {
                // Leave as null
            }
        }
    }

    Connection con = null;
    PreparedStatement pstmt = null;

    try {
        con = DBConnection.getOnlineAdmConnection();

        // Check if record exists
        String checkQuery = "SELECT COUNT(*) FROM std_general_info WHERE marksheet_no = ?";
        pstmt = con.prepareStatement(checkQuery);
        pstmt.setString(1, marksheetNo);
        ResultSet rs = pstmt.executeQuery();
        rs.next();
        int count = rs.getInt(1);
        rs.close();
        pstmt.close();

        String query;
        if (count > 0) {
            // Update existing record
            query = "UPDATE std_general_info SET " +
                    "aadhar_no = ?, grn_no = ?, student_id = ?, " +
                    "permanent_address = ?, permanent_city = ?, permanent_state = ?, permanent_pincode = ?, " +
                    "local_address = ?, local_city = ?, local_state = ?, local_pincode = ?, " +
                    "native_address = ?, native_city = ?, native_state = ?, native_pincode = ?, " +
                    "birth_date = ?, birth_place = ?, gender = ?, no_of_children = ?, " +
                    "caste = ?, sub_caste = ?, religion = ?, nationality = ?, mother_tongue = ?, " +
                    "parent_mobile = ?, parent_email = ?, last_college_attended = ?, " +
                    "is_maharashtra_student = ?, is_voter = ?, voter_state = ?, voter_district = ?, " +
                    "modified_date = CURRENT_TIMESTAMP " +
                    "WHERE marksheet_no = ?";

            pstmt = con.prepareStatement(query);
            int i = 1;
            pstmt.setString(i++, aadharNo);
            pstmt.setString(i++, grnNo);
            pstmt.setString(i++, studentId);
            pstmt.setString(i++, permAddress);
            pstmt.setString(i++, permCity);
            pstmt.setString(i++, permState);
            pstmt.setString(i++, permPincode);
            pstmt.setString(i++, localAddress);
            pstmt.setString(i++, localCity);
            pstmt.setString(i++, localState);
            pstmt.setString(i++, localPincode);
            pstmt.setString(i++, nativeAddress);
            pstmt.setString(i++, nativeCity);
            pstmt.setString(i++, nativeState);
            pstmt.setString(i++, nativePincode);
            pstmt.setDate(i++, birthDate);
            pstmt.setString(i++, birthPlace);
            pstmt.setString(i++, gender);
            pstmt.setInt(i++, noOfChildren);
            pstmt.setString(i++, caste);
            pstmt.setString(i++, subCaste);
            pstmt.setString(i++, religion);
            pstmt.setString(i++, nationality);
            pstmt.setString(i++, motherTongue);
            pstmt.setString(i++, parentMobile);
            pstmt.setString(i++, parentEmail);
            pstmt.setString(i++, lastCollege);
            pstmt.setString(i++, isMaharashtra);
            pstmt.setString(i++, isVoter);
            pstmt.setString(i++, voterState);
            pstmt.setString(i++, voterDistrict);
            pstmt.setString(i++, marksheetNo);

        } else {
            // Insert new record
            query = "INSERT INTO std_general_info " +
                    "(marksheet_no, aadhar_no, grn_no, student_id, " +
                    "permanent_address, permanent_city, permanent_state, permanent_pincode, " +
                    "local_address, local_city, local_state, local_pincode, " +
                    "native_address, native_city, native_state, native_pincode, " +
                    "birth_date, birth_place, gender, no_of_children, " +
                    "caste, sub_caste, religion, nationality, mother_tongue, " +
                    "parent_mobile, parent_email, last_college_attended, " +
                    "is_maharashtra_student, is_voter, voter_state, voter_district, " +
                    "created_date) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, CURRENT_TIMESTAMP)";

            pstmt = con.prepareStatement(query);
            int i = 1;
            pstmt.setString(i++, marksheetNo);
            pstmt.setString(i++, aadharNo);
            pstmt.setString(i++, grnNo);
            pstmt.setString(i++, studentId);
            pstmt.setString(i++, permAddress);
            pstmt.setString(i++, permCity);
            pstmt.setString(i++, permState);
            pstmt.setString(i++, permPincode);
            pstmt.setString(i++, localAddress);
            pstmt.setString(i++, localCity);
            pstmt.setString(i++, localState);
            pstmt.setString(i++, localPincode);
            pstmt.setString(i++, nativeAddress);
            pstmt.setString(i++, nativeCity);
            pstmt.setString(i++, nativeState);
            pstmt.setString(i++, nativePincode);
            pstmt.setDate(i++, birthDate);
            pstmt.setString(i++, birthPlace);
            pstmt.setString(i++, gender);
            pstmt.setInt(i++, noOfChildren);
            pstmt.setString(i++, caste);
            pstmt.setString(i++, subCaste);
            pstmt.setString(i++, religion);
            pstmt.setString(i++, nationality);
            pstmt.setString(i++, motherTongue);
            pstmt.setString(i++, parentMobile);
            pstmt.setString(i++, parentEmail);
            pstmt.setString(i++, lastCollege);
            pstmt.setString(i++, isMaharashtra);
            pstmt.setString(i++, isVoter);
            pstmt.setString(i++, voterState);
            pstmt.setString(i++, voterDistrict);
        }

        int result = pstmt.executeUpdate();

        if (result > 0) {
            // Update session
            session.setAttribute("generalInfoExists", "true");

            // Get the educational details URL for this institute
            Connection adminCon = DBConnection.getAdminConnection();
            String urlQuery = "SELECT url_name FROM get_url WHERE institute_code = ?";
            PreparedStatement urlStmt = adminCon.prepareStatement(urlQuery);
            urlStmt.setString(1, instituteCode);
            ResultSet urlRs = urlStmt.executeQuery();

            String eduUrl = "degEduInfo.jsp"; // Default
            if (urlRs.next()) {
                eduUrl = urlRs.getString("url_name");
                // Extract just the filename if it includes path
                if (eduUrl.contains("/")) {
                    eduUrl = eduUrl.substring(eduUrl.lastIndexOf("/") + 1);
                }
            }
            urlRs.close();
            urlStmt.close();
            adminCon.close();

            // Redirect to educational details page
            response.sendRedirect(eduUrl);
        } else {
            request.setAttribute("errorMessage", "Failed to save general information. Please try again.");
            request.getRequestDispatcher("stdBasicInfo.jsp").forward(request, response);
        }

    } catch (SQLException e) {
        request.setAttribute("errorMessage", "Database error: " + e.getMessage());
        request.getRequestDispatcher("stdBasicInfo.jsp").forward(request, response);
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
