<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="business.AdminController" %>
<%@ page import="databasefile.DBConnection" %>
<%!
    // Declarations for database operations
    Connection con = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
%>
<%
    // Get login credentials from form
    String username = request.getParameter("username");
    String password = request.getParameter("password");

    // Trim inputs
    username = (username != null) ? username.trim() : "";
    password = (password != null) ? password.trim() : "";

    // Validate that credentials are not empty
    if (username.isEmpty() || password.isEmpty()) {
        request.setAttribute("errorMessage", "Please enter both username and password.");
        request.getRequestDispatcher("login.jsp").forward(request, response);
        return;
    }

    // Get database connection
    con = DBConnection.getOnlineAdmConnection();

    try {
        // Query to validate login credentials
        String query = "SELECT * FROM std_registration WHERE marksheet_no = ? AND mobile_no = ?";
        pstmt = con.prepareStatement(query);
        pstmt.setString(1, username);
        pstmt.setString(2, password);

        rs = pstmt.executeQuery();

        if (rs.next()) {
            // Valid credentials - user exists

            // Set userId attribute in session for use throughout the application
            session.setAttribute("userId", username);

            // Get user details for display
            String firstName = rs.getString("first_name");
            String lastName = rs.getString("last_name");
            session.setAttribute("userName", firstName + " " + lastName);

            // Check if student has already completed educational details (update mode)
            String eduQuery = "SELECT COUNT(*) AS cnt FROM edu_detail WHERE marksheet_no = ?";
            PreparedStatement eduStmt = con.prepareStatement(eduQuery);
            eduStmt.setString(1, username);
            ResultSet eduRs = eduStmt.executeQuery();

            if (eduRs.next()) {
                int eduCount = eduRs.getInt("cnt");
                if (eduCount > 0) {
                    // Student has educational details - set update mode
                    session.setAttribute("update", "update");
                } else {
                    session.setAttribute("update", "new");
                }
            }
            eduRs.close();
            eduStmt.close();

            // Check if student has already completed general info
            String genQuery = "SELECT COUNT(*) AS cnt FROM std_general_info WHERE marksheet_no = ?";
            PreparedStatement genStmt = con.prepareStatement(genQuery);
            genStmt.setString(1, username);
            ResultSet genRs = genStmt.executeQuery();

            if (genRs.next()) {
                int genCount = genRs.getInt("cnt");
                if (genCount > 0) {
                    session.setAttribute("generalInfoExists", "true");
                } else {
                    session.setAttribute("generalInfoExists", "false");
                }
            }
            genRs.close();
            genStmt.close();

            // Check if form is already submitted and verified
            String appQuery = "SELECT verified FROM app_frm WHERE marksheet_no = ?";
            PreparedStatement appStmt = con.prepareStatement(appQuery);
            appStmt.setString(1, username);
            ResultSet appRs = appStmt.executeQuery();

            if (appRs.next()) {
                String verifiedStatus = appRs.getString("verified");
                if ("Verified".equalsIgnoreCase(verifiedStatus)) {
                    session.setAttribute("formStatus", "verified");
                } else if ("Rejected".equalsIgnoreCase(verifiedStatus)) {
                    session.setAttribute("formStatus", "rejected");
                } else {
                    session.setAttribute("formStatus", "pending");
                }
            } else {
                session.setAttribute("formStatus", "none");
            }
            appRs.close();
            appStmt.close();

            // Redirect to success page (which will further redirect to college selection)
            response.sendRedirect("success.jsp");

        } else {
            // Invalid credentials
            request.setAttribute("errorMessage", "Invalid username or password. Please try again.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }

    } catch (SQLException e) {
        // Database error
        request.setAttribute("errorMessage", "An error occurred. Please try again later.");
        request.getRequestDispatcher("login.jsp").forward(request, response);
        e.printStackTrace();
    } finally {
        // Close resources
        try {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            if (con != null) con.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
%>
