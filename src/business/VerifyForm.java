package business;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Properties;
import javax.mail.*;
import javax.mail.internet.*;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import databasefile.DBConnection;

/**
 * VerifyForm - Handles form verification and rejection with email notifications
 *
 * This class manages:
 * - Form verification by admin/user
 * - Form rejection with reason
 * - Email notifications to students
 * - Status updates in database
 */
public class VerifyForm {

    // Email configuration (should be externalized to properties file)
    private static final String SMTP_HOST = "smtp.gmail.com";
    private static final String SMTP_PORT = "587";
    private static final String EMAIL_FROM = "onlineadmission@college.edu";
    private static final String EMAIL_PASSWORD = "your_app_password"; // Use app-specific password

    /**
     * Verify a student's application form
     *
     * @param request  HttpServletRequest
     * @param response HttpServletResponse
     * @return 1 if successful, 0 if already verified, -1 if error
     */
    public static int verify(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();

        // Get the application form number from session
        String userId = (String) session.getAttribute("userId");
        String applicationFormNo = (String) session.getAttribute("applicationFormNo");

        if (applicationFormNo == null || applicationFormNo.isEmpty()) {
            session.setAttribute("errorMsg", "No form selected for verification");
            return -1;
        }

        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOnlineAdmConnection();

            // Check if form is already verified
            String checkQuery = "SELECT verified FROM app_frm WHERE form_no = ?";
            pstmt = con.prepareStatement(checkQuery);
            pstmt.setString(1, applicationFormNo);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                String currentStatus = rs.getString("verified");
                if ("Verified".equals(currentStatus)) {
                    // Already verified
                    rs.close();
                    pstmt.close();
                    return 0;
                }
            }
            rs.close();
            pstmt.close();

            // Update the form status to Verified
            String updateQuery = "UPDATE app_frm SET verified = 'Verified', " +
                                "verification_remarks = 'Form verified by admin', " +
                                "modified_date = CURRENT_TIMESTAMP WHERE form_no = ?";
            pstmt = con.prepareStatement(updateQuery);
            pstmt.setString(1, applicationFormNo);
            int result = pstmt.executeUpdate();
            pstmt.close();

            if (result > 0) {
                // Get student email for notification
                String studentEmail = getStudentEmail(con, applicationFormNo);

                // Send email notification
                if (studentEmail != null && !studentEmail.isEmpty()) {
                    sendVerificationEmail(studentEmail, applicationFormNo, true, null);
                }

                // Set session attributes
                session.setAttribute("verify", "verified");
                session.removeAttribute("reject");

                return 1;
            }

            return -1;

        } catch (SQLException e) {
            System.err.println("Error verifying form: " + e.getMessage());
            e.printStackTrace();
            session.setAttribute("errorMsg", "Database error during verification");
            return -1;
        } finally {
            closeResources(rs, pstmt, con);
        }
    }

    /**
     * Reject a student's application form with reason
     *
     * @param request  HttpServletRequest
     * @param response HttpServletResponse
     * @return 1 if successful, -1 if error
     */
    public static int reject(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();

        // Get the application form number and reason from request/session
        String userId = (String) session.getAttribute("userId");
        String applicationFormNo = (String) session.getAttribute("applicationFormNo");
        String reason = request.getParameter("reason");

        if (applicationFormNo == null || applicationFormNo.isEmpty()) {
            session.setAttribute("errorMsg", "No form selected for rejection");
            return -1;
        }

        if (reason == null || reason.trim().isEmpty()) {
            reason = "Form rejected by admin";
        }

        Connection con = null;
        PreparedStatement pstmt = null;

        try {
            con = DBConnection.getOnlineAdmConnection();

            // Update the form status to Rejected
            String updateQuery = "UPDATE app_frm SET verified = 'Rejected', " +
                                "verification_remarks = ?, " +
                                "modified_date = CURRENT_TIMESTAMP WHERE form_no = ?";
            pstmt = con.prepareStatement(updateQuery);
            pstmt.setString(1, reason);
            pstmt.setString(2, applicationFormNo);
            int result = pstmt.executeUpdate();
            pstmt.close();

            if (result > 0) {
                // Get student email for notification
                String studentEmail = getStudentEmail(con, applicationFormNo);

                // Send email notification
                if (studentEmail != null && !studentEmail.isEmpty()) {
                    sendVerificationEmail(studentEmail, applicationFormNo, false, reason);
                }

                // Set session attributes
                session.setAttribute("reject", "rejected");
                session.removeAttribute("verify");

                return 1;
            }

            return -1;

        } catch (SQLException e) {
            System.err.println("Error rejecting form: " + e.getMessage());
            e.printStackTrace();
            session.setAttribute("errorMsg", "Database error during rejection");
            return -1;
        } finally {
            try {
                if (pstmt != null) pstmt.close();
                if (con != null) con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    /**
     * Get student email from registration table
     */
    private static String getStudentEmail(Connection con, String formNo) throws SQLException {
        String email = null;

        String query = "SELECT sr.email_id FROM std_registration sr " +
                      "JOIN app_frm af ON sr.marksheet_no = af.marksheet_no " +
                      "WHERE af.form_no = ?";

        PreparedStatement pstmt = con.prepareStatement(query);
        pstmt.setString(1, formNo);
        ResultSet rs = pstmt.executeQuery();

        if (rs.next()) {
            email = rs.getString("email_id");
        }

        rs.close();
        pstmt.close();

        return email;
    }

    /**
     * Send verification/rejection email to student
     */
    private static void sendVerificationEmail(String toEmail, String formNo,
                                               boolean isVerified, String reason) {
        try {
            // Setup mail server properties
            Properties props = new Properties();
            props.put("mail.smtp.auth", "true");
            props.put("mail.smtp.starttls.enable", "true");
            props.put("mail.smtp.host", SMTP_HOST);
            props.put("mail.smtp.port", SMTP_PORT);

            // Create authenticator
            Authenticator auth = new Authenticator() {
                @Override
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(EMAIL_FROM, EMAIL_PASSWORD);
                }
            };

            // Create session
            Session mailSession = Session.getInstance(props, auth);

            // Create message
            Message message = new MimeMessage(mailSession);
            message.setFrom(new InternetAddress(EMAIL_FROM));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));

            if (isVerified) {
                message.setSubject("Application Form Verified - " + formNo);
                message.setText(buildVerificationEmailBody(formNo));
            } else {
                message.setSubject("Application Form Rejected - " + formNo);
                message.setText(buildRejectionEmailBody(formNo, reason));
            }

            // Send email
            Transport.send(message);

            System.out.println("Email sent successfully to: " + toEmail);

        } catch (MessagingException e) {
            System.err.println("Failed to send email: " + e.getMessage());
            e.printStackTrace();
            // Don't throw - email failure shouldn't stop the verification process
        }
    }

    /**
     * Build verification email body
     */
    private static String buildVerificationEmailBody(String formNo) {
        StringBuilder body = new StringBuilder();
        body.append("Dear Student,\n\n");
        body.append("Your application form has been VERIFIED successfully.\n\n");
        body.append("Form Number: ").append(formNo).append("\n\n");
        body.append("Your form is now eligible for the merit list. ");
        body.append("Please bring the printed copy of your application form ");
        body.append("along with original documents for admission confirmation.\n\n");
        body.append("Next Steps:\n");
        body.append("1. Print your application form from the portal\n");
        body.append("2. Collect all original documents\n");
        body.append("3. Visit the college on the admission day\n\n");
        body.append("Important: Keep your form number safe for future reference.\n\n");
        body.append("Thank you for using Online Admission System.\n\n");
        body.append("--\n");
        body.append("Online Admission System\n");
        body.append("This is an automated message. Please do not reply to this email.");
        return body.toString();
    }

    /**
     * Build rejection email body
     */
    private static String buildRejectionEmailBody(String formNo, String reason) {
        StringBuilder body = new StringBuilder();
        body.append("Dear Student,\n\n");
        body.append("We regret to inform you that your application form has been REJECTED.\n\n");
        body.append("Form Number: ").append(formNo).append("\n");
        body.append("Reason for Rejection: ").append(reason).append("\n\n");
        body.append("What to do next:\n");
        body.append("1. Review the rejection reason carefully\n");
        body.append("2. Make necessary corrections to your application\n");
        body.append("3. Re-upload required documents if needed\n");
        body.append("4. Contact the admission office if you have questions\n\n");
        body.append("You can log in to the portal and update your application.\n\n");
        body.append("If you believe this is an error, please contact the admission office ");
        body.append("with your form number.\n\n");
        body.append("Thank you for using Online Admission System.\n\n");
        body.append("--\n");
        body.append("Online Admission System\n");
        body.append("This is an automated message. Please do not reply to this email.");
        return body.toString();
    }

    /**
     * Get form verification status
     */
    public static String getFormStatus(String formNo) {
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOnlineAdmConnection();

            String query = "SELECT verified, verification_remarks FROM app_frm WHERE form_no = ?";
            pstmt = con.prepareStatement(query);
            pstmt.setString(1, formNo);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getString("verified");
            }

        } catch (SQLException e) {
            System.err.println("Error getting form status: " + e.getMessage());
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, con);
        }

        return null;
    }

    /**
     * Close database resources safely
     */
    private static void closeResources(ResultSet rs, PreparedStatement pstmt, Connection con) {
        try {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            if (con != null) con.close();
        } catch (SQLException e) {
            System.err.println("Error closing resources: " + e.getMessage());
        }
    }
}
