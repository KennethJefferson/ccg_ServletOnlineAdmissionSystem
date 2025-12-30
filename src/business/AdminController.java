package business;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import databasefile.DBConnection;

/**
 * Admin Controller class for Online Admission System
 * Handles business logic for validation and data operations
 */
public class AdminController {

    /**
     * Check if a user already exists in the registration table
     * @param username The marksheet number to check
     * @return true if user does NOT exist (can register), false if exists
     */
    public boolean displayUsers(String username) {
        boolean flag = false;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOnlineAdmConnection();

            String query = "SELECT COUNT(*) FROM std_registration WHERE marksheet_no = ?";
            pstmt = con.prepareStatement(query);
            pstmt.setString(1, username);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                int numRows = rs.getInt(1);
                // If numRows is 0, user doesn't exist, can register (flag = true)
                // If numRows > 0, user exists, cannot register (flag = false)
                flag = (numRows == 0);
            }

        } catch (SQLException e) {
            System.err.println("Error checking user existence: " + e.getMessage());
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, con);
        }

        return flag;
    }

    /**
     * Validate basic information to check for duplicate entries
     * Checks if another student with same name details exists
     * @param firstName First name
     * @param lastName Last name
     * @param fatherName Father's name
     * @param motherName Mother's name
     * @return true if info does NOT exist (can register), false if duplicate
     */
    public boolean validateBasicInformation(String firstName, String lastName,
                                            String fatherName, String motherName) {
        boolean flag = false;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOnlineAdmConnection();

            String query = "SELECT COUNT(*) FROM std_registration " +
                          "WHERE first_name = ? AND last_name = ? " +
                          "AND father_name = ? AND mother_name = ?";

            pstmt = con.prepareStatement(query);
            pstmt.setString(1, firstName);
            pstmt.setString(2, lastName);
            pstmt.setString(3, fatherName);
            pstmt.setString(4, motherName);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                int numRows = rs.getInt(1);
                // If numRows is 0, info doesn't exist, can register (flag = true)
                flag = (numRows == 0);
            }

        } catch (SQLException e) {
            System.err.println("Error validating basic information: " + e.getMessage());
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, con);
        }

        return flag;
    }

    /**
     * Validate login credentials
     * @param username Marksheet number
     * @param password Mobile number (used as password)
     * @return true if credentials are valid
     */
    public boolean validateLogin(String username, String password) {
        boolean valid = false;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOnlineAdmConnection();

            String query = "SELECT COUNT(*) FROM std_registration " +
                          "WHERE marksheet_no = ? AND mobile_no = ?";

            pstmt = con.prepareStatement(query);
            pstmt.setString(1, username);
            pstmt.setString(2, password);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                int count = rs.getInt(1);
                valid = (count > 0);
            }

        } catch (SQLException e) {
            System.err.println("Error validating login: " + e.getMessage());
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, con);
        }

        return valid;
    }

    /**
     * Check if student has completed educational details
     * @param username Marksheet number
     * @return true if educational details exist
     */
    public boolean hasEducationalDetails(String username) {
        boolean exists = false;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOnlineAdmConnection();

            String query = "SELECT COUNT(*) FROM edu_detail WHERE marksheet_no = ?";
            pstmt = con.prepareStatement(query);
            pstmt.setString(1, username);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                exists = (rs.getInt(1) > 0);
            }

        } catch (SQLException e) {
            System.err.println("Error checking educational details: " + e.getMessage());
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, con);
        }

        return exists;
    }

    /**
     * Check if student has completed general information
     * @param username Marksheet number
     * @return true if general info exists
     */
    public boolean hasGeneralInfo(String username) {
        boolean exists = false;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOnlineAdmConnection();

            String query = "SELECT COUNT(*) FROM std_general_info WHERE marksheet_no = ?";
            pstmt = con.prepareStatement(query);
            pstmt.setString(1, username);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                exists = (rs.getInt(1) > 0);
            }

        } catch (SQLException e) {
            System.err.println("Error checking general info: " + e.getMessage());
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, con);
        }

        return exists;
    }

    /**
     * Check form verification status
     * @param username Marksheet number
     * @return verification status or null if not found
     */
    public String getFormStatus(String username) {
        String status = null;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOnlineAdmConnection();

            String query = "SELECT verified FROM app_frm WHERE marksheet_no = ?";
            pstmt = con.prepareStatement(query);
            pstmt.setString(1, username);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                status = rs.getString("verified");
            }

        } catch (SQLException e) {
            System.err.println("Error getting form status: " + e.getMessage());
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, con);
        }

        return status;
    }

    /**
     * Get password (mobile number) by username for forgot password
     * @param username Marksheet number
     * @return mobile number or null if not found
     */
    public String getPasswordByUsername(String username) {
        String password = null;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOnlineAdmConnection();

            String query = "SELECT mobile_no FROM std_registration WHERE marksheet_no = ?";
            pstmt = con.prepareStatement(query);
            pstmt.setString(1, username);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                password = rs.getString("mobile_no");
            }

        } catch (SQLException e) {
            System.err.println("Error retrieving password: " + e.getMessage());
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, con);
        }

        return password;
    }

    /**
     * Get username by email and name for forgot username
     * @param email Email address
     * @param firstName First name
     * @param lastName Last name
     * @return marksheet number or null if not found
     */
    public String getUsernameByEmail(String email, String firstName, String lastName) {
        String username = null;
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOnlineAdmConnection();

            String query = "SELECT marksheet_no FROM std_registration " +
                          "WHERE email_id = ? AND first_name = ? AND last_name = ?";
            pstmt = con.prepareStatement(query);
            pstmt.setString(1, email);
            pstmt.setString(2, firstName);
            pstmt.setString(3, lastName);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                username = rs.getString("marksheet_no");
            }

        } catch (SQLException e) {
            System.err.println("Error retrieving username: " + e.getMessage());
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, con);
        }

        return username;
    }

    /**
     * Helper method to close database resources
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
