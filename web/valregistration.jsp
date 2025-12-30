<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="business.AdminController" %>
<%@ page import="databasefile.DBConnection" %>
<%!
    // Declarations for database operations
    Connection con = null;
    PreparedStatement pstmt = null;
%>
<%
    // Get form parameters from registration form
    String user = request.getParameter("marksheet_no");
    String password = request.getParameter("mobile_no"); // Mobile number as password
    String lastName = request.getParameter("last_name");
    String firstName = request.getParameter("first_name");
    String middleName = request.getParameter("middle_name");
    String fatherName = request.getParameter("father_name");
    String motherName = request.getParameter("mother_name");
    String emailId = request.getParameter("email_id");

    // Trim all inputs
    user = (user != null) ? user.trim() : "";
    password = (password != null) ? password.trim() : "";
    lastName = (lastName != null) ? lastName.trim() : "";
    firstName = (firstName != null) ? firstName.trim() : "";
    middleName = (middleName != null) ? middleName.trim() : "";
    fatherName = (fatherName != null) ? fatherName.trim() : "";
    motherName = (motherName != null) ? motherName.trim() : "";
    emailId = (emailId != null) ? emailId.trim() : "";

    // Get database connection
    con = DBConnection.getOnlineAdmConnection();

    // SQL Insert query for registration
    String query = "INSERT INTO std_registration " +
                   "(marksheet_no, last_name, first_name, middle_name, father_name, mother_name, mobile_no, email_id, registration_date) " +
                   "VALUES (?, ?, ?, ?, ?, ?, ?, ?, CURRENT_TIMESTAMP)";

    // Create AdminController object for validation
    AdminController admin = new AdminController();

    // Check if user already exists (by marksheet number)
    boolean canRegister = admin.displayUsers(user);

    // Also check if same basic information exists (duplicate check)
    boolean infoNotDuplicate = admin.validateBasicInformation(firstName, lastName, fatherName, motherName);

    try {
        if (canRegister && infoNotDuplicate) {
            // User doesn't exist, proceed with registration
            pstmt = con.prepareStatement(query);
            pstmt.setString(1, user);
            pstmt.setString(2, lastName);
            pstmt.setString(3, firstName);
            pstmt.setString(4, middleName);
            pstmt.setString(5, fatherName);
            pstmt.setString(6, motherName);
            pstmt.setString(7, password);
            pstmt.setString(8, emailId);

            int rowsInserted = pstmt.executeUpdate();

            if (rowsInserted > 0) {
                // Successfully inserted, redirect to login page
                response.sendRedirect("login.jsp?message=Registration successful! Please login with your credentials.");
            } else {
                // Insert failed
                request.setAttribute("errorMessage1", "Registration failed. Please try again.");
                request.getRequestDispatcher("registration.jsp").forward(request, response);
            }
        } else if (!canRegister) {
            // Marksheet number already exists
            request.setAttribute("errorMessage1", "This marksheet number is already registered. Please check properly or login if you have already registered.");
            request.getRequestDispatcher("registration.jsp").forward(request, response);
        } else if (!infoNotDuplicate) {
            // Same student information already exists
            request.setAttribute("errorMessage1", "A student with the same name and parent details already exists. Please verify your information.");
            request.getRequestDispatcher("registration.jsp").forward(request, response);
        }
    } catch (SQLException e) {
        // Database error
        request.setAttribute("errorMessage1", "Database error occurred: " + e.getMessage());
        request.getRequestDispatcher("registration.jsp").forward(request, response);
        e.printStackTrace();
    } finally {
        // Close resources
        try {
            if (pstmt != null) pstmt.close();
            if (con != null) con.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
%>
