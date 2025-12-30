package business;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import databasefile.DBConnection;

/**
 * GenerateFormNumber - Business logic for generating unique application form numbers
 *
 * Form Number Format: [COURSE_CODE]WEB[SEQUENTIAL_NUMBER]
 * Example: SCIENCEWEB001, ARTSWEB002
 *
 * This class handles:
 * - Validation that a form doesn't already exist for the same course
 * - Generation of sequential form numbers per course
 * - Insertion of form records into app_frm table
 * - Updating educational details with the generated form number
 */
public class GenerateFormNumber {

    /**
     * Main method to generate form number
     *
     * @param request  HttpServletRequest object
     * @param response HttpServletResponse object
     * @param userId   Student's marksheet number (username)
     * @param courseName Course/stream name selected
     * @param instituteCode Institute code
     * @return Generated form number or error message
     */
    public String generateFormNo(HttpServletRequest request, HttpServletResponse response,
                                  String userId, String courseName, String instituteCode) {

        String formNumber = "";
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOnlineAdmConnection();

            // Step 1: Check if form already exists for this user and course
            if (isFormAlreadyGenerated(con, userId, courseName)) {
                return "ERROR: Form for this course already exists";
            }

            // Step 2: Generate the form number
            formNumber = createFormNumber(con, courseName);

            // Step 3: Insert record into app_frm table
            boolean inserted = insertAppForm(con, formNumber, userId, courseName, instituteCode);

            if (!inserted) {
                return "ERROR: Failed to insert form record";
            }

            // Step 4: Update educational details with form number
            boolean updated = updateEduDetail(con, formNumber, userId, instituteCode);

            if (!updated) {
                // Log warning but don't fail - edu details update is secondary
                System.out.println("Warning: Could not update educational details with form number");
            }

            return formNumber;

        } catch (SQLException e) {
            System.err.println("Error generating form number: " + e.getMessage());
            e.printStackTrace();
            return "ERROR: " + e.getMessage();
        } finally {
            closeResources(rs, pstmt, con);
        }
    }

    /**
     * Check if form already exists for this user and course
     */
    private boolean isFormAlreadyGenerated(Connection con, String userId, String courseName)
            throws SQLException {

        String query = "SELECT COUNT(*) FROM app_frm WHERE marksheet_no = ? AND course_name = ?";
        PreparedStatement pstmt = con.prepareStatement(query);
        pstmt.setString(1, userId);
        pstmt.setString(2, courseName);
        ResultSet rs = pstmt.executeQuery();

        int count = 0;
        if (rs.next()) {
            count = rs.getInt(1);
        }

        rs.close();
        pstmt.close();

        return count > 0;
    }

    /**
     * Create unique form number for the course
     * Format: [COURSE_PREFIX]WEB[SEQUENTIAL_NUMBER]
     */
    private String createFormNumber(Connection con, String courseName) throws SQLException {

        // Get the next sequential number for this course
        int nextSerial = getNextSerialNumber(con, courseName);

        // Build form number
        // Remove spaces and special chars from course name for prefix
        String coursePrefix = courseName.replaceAll("[^a-zA-Z0-9]", "").toUpperCase();
        if (coursePrefix.length() > 10) {
            coursePrefix = coursePrefix.substring(0, 10);
        }

        // Format: COURSE_PREFIXWEB + 3-digit serial
        String formNumber = coursePrefix + "WEB" + String.format("%03d", nextSerial);

        return formNumber;
    }

    /**
     * Get the next sequential number for a course
     */
    private int getNextSerialNumber(Connection con, String courseName) throws SQLException {

        String query = "SELECT COALESCE(MAX(serial_no), 0) + 1 AS next_serial FROM app_frm WHERE course_name = ?";
        PreparedStatement pstmt = con.prepareStatement(query);
        pstmt.setString(1, courseName);
        ResultSet rs = pstmt.executeQuery();

        int nextSerial = 1;
        if (rs.next()) {
            nextSerial = rs.getInt("next_serial");
        }

        rs.close();
        pstmt.close();

        return nextSerial;
    }

    /**
     * Insert record into app_frm table
     */
    private boolean insertAppForm(Connection con, String formNumber, String userId,
                                   String courseName, String instituteCode) throws SQLException {

        // Get the serial number for this entry
        int serialNo = getNextSerialNumber(con, courseName);

        String query = "INSERT INTO app_frm (form_no, marksheet_no, institute_code, course_name, " +
                      "application_form_no, serial_no, verified, application_date) " +
                      "VALUES (?, ?, ?, ?, ?, ?, 'Pending', CURRENT_TIMESTAMP)";

        PreparedStatement pstmt = con.prepareStatement(query);
        pstmt.setString(1, formNumber);
        pstmt.setString(2, userId);
        pstmt.setString(3, instituteCode);
        pstmt.setString(4, courseName);
        pstmt.setString(5, formNumber); // application_form_no same as form_no
        pstmt.setInt(6, serialNo);

        int result = pstmt.executeUpdate();
        pstmt.close();

        return result > 0;
    }

    /**
     * Check if educational details exist for the user
     */
    private boolean checkEduDetail(Connection con, String userId, String instituteCode,
                                    String formNumber) throws SQLException {

        String query = "SELECT COUNT(*) FROM edu_detail WHERE marksheet_no = ? AND institute_code = ?";
        PreparedStatement pstmt = con.prepareStatement(query);
        pstmt.setString(1, userId);
        pstmt.setString(2, instituteCode);
        ResultSet rs = pstmt.executeQuery();

        int count = 0;
        if (rs.next()) {
            count = rs.getInt(1);
        }

        rs.close();
        pstmt.close();

        return count > 0;
    }

    /**
     * Update educational details with form number
     */
    private boolean updateEduDetail(Connection con, String formNumber, String userId,
                                     String instituteCode) throws SQLException {

        // First check if record exists
        if (!checkEduDetail(con, userId, instituteCode, formNumber)) {
            // Record doesn't exist, can't update
            return false;
        }

        // Update the form number where it's blank or null
        String query = "UPDATE edu_detail SET form_no = ?, modified_date = CURRENT_TIMESTAMP " +
                      "WHERE marksheet_no = ? AND institute_code = ? AND (form_no IS NULL OR form_no = '')";

        PreparedStatement pstmt = con.prepareStatement(query);
        pstmt.setString(1, formNumber);
        pstmt.setString(2, userId);
        pstmt.setString(3, instituteCode);

        int result = pstmt.executeUpdate();
        pstmt.close();

        return result > 0;
    }

    /**
     * Get form number for a specific user and course
     */
    public String getFormNumber(String userId, String courseName) {
        String formNumber = null;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOnlineAdmConnection();
            String query = "SELECT form_no FROM app_frm WHERE marksheet_no = ? AND course_name = ?";
            pstmt = con.prepareStatement(query);
            pstmt.setString(1, userId);
            pstmt.setString(2, courseName);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                formNumber = rs.getString("form_no");
            }

        } catch (SQLException e) {
            System.err.println("Error getting form number: " + e.getMessage());
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, con);
        }

        return formNumber;
    }

    /**
     * Get all forms for a specific user
     */
    public java.util.List<String[]> getAllForms(String userId) {
        java.util.List<String[]> forms = new java.util.ArrayList<>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOnlineAdmConnection();
            String query = "SELECT form_no, course_name, verified, application_date " +
                          "FROM app_frm WHERE marksheet_no = ? ORDER BY application_date DESC";
            pstmt = con.prepareStatement(query);
            pstmt.setString(1, userId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                String[] form = new String[4];
                form[0] = rs.getString("form_no");
                form[1] = rs.getString("course_name");
                form[2] = rs.getString("verified");
                form[3] = rs.getTimestamp("application_date") != null ?
                         rs.getTimestamp("application_date").toString() : "";
                forms.add(form);
            }

        } catch (SQLException e) {
            System.err.println("Error getting forms: " + e.getMessage());
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, con);
        }

        return forms;
    }

    /**
     * Close database resources safely
     */
    private void closeResources(ResultSet rs, PreparedStatement pstmt, Connection con) {
        try {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            if (con != null) con.close();
        } catch (SQLException e) {
            System.err.println("Error closing resources: " + e.getMessage());
        }
    }
}
