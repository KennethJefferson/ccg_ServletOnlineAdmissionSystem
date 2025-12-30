package business;

import java.io.File;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletContext;
import org.apache.commons.fileupload.FileItem;
import org.apache.commons.fileupload.FileUploadException;
import org.apache.commons.fileupload.disk.DiskFileItemFactory;
import org.apache.commons.fileupload.servlet.ServletFileUpload;
import databasefile.DBConnection;

/**
 * UploadController - Handles file upload processing and storage
 *
 * This class manages:
 * - File validation (type, size)
 * - Physical file storage on server
 * - Database record updates for uploaded files
 * - File retrieval and viewing
 */
public class UploadController {

    // Maximum file sizes (in bytes)
    private static final int MAX_PHOTO_SIZE = 30 * 1024;  // 30KB for photos
    private static final int MAX_PDF_SIZE = 100 * 1024;   // 100KB for PDFs

    // Allowed file extensions
    private static final String[] PHOTO_EXTENSIONS = {"jpg", "jpeg", "png"};
    private static final String[] PDF_EXTENSIONS = {"pdf"};

    // Upload directory name
    private static final String UPLOAD_DIR = "uploads";

    /**
     * Process file upload from request
     *
     * @param request     HttpServletRequest
     * @param context     ServletContext for getting real path
     * @param userId      Student's marksheet number
     * @param instituteCode Institute code
     * @param fileType    Type of file (photo, ssc, hsc, caste, etc.)
     * @return Upload result message
     */
    public String processUpload(javax.servlet.http.HttpServletRequest request,
                                 ServletContext context,
                                 String userId,
                                 String instituteCode,
                                 String fileType) {

        // Check if the request is multipart
        if (!ServletFileUpload.isMultipartContent(request)) {
            return "ERROR: Request is not multipart";
        }

        // Configure upload settings
        DiskFileItemFactory factory = new DiskFileItemFactory();
        factory.setSizeThreshold(1024 * 1024); // 1MB threshold for memory storage
        factory.setRepository(new File(System.getProperty("java.io.tmpdir")));

        ServletFileUpload upload = new ServletFileUpload(factory);
        upload.setFileSizeMax(MAX_PDF_SIZE); // Set max file size

        // Determine upload directory path
        String uploadPath = context.getRealPath("") + File.separator + UPLOAD_DIR;
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        try {
            List<FileItem> items = upload.parseRequest(request);

            for (FileItem item : items) {
                if (!item.isFormField() && item.getSize() > 0) {
                    // Get original filename
                    String fileName = item.getName();
                    if (fileName.contains("\\")) {
                        fileName = fileName.substring(fileName.lastIndexOf("\\") + 1);
                    }
                    if (fileName.contains("/")) {
                        fileName = fileName.substring(fileName.lastIndexOf("/") + 1);
                    }

                    // Get file extension
                    String extension = "";
                    int dotIndex = fileName.lastIndexOf(".");
                    if (dotIndex > 0) {
                        extension = fileName.substring(dotIndex + 1).toLowerCase();
                    }

                    // Validate file
                    String validationResult = validateFile(item, fileType, extension);
                    if (!validationResult.equals("VALID")) {
                        return validationResult;
                    }

                    // Generate unique filename
                    String newFileName = generateFileName(userId, fileType, extension);

                    // Save file to disk
                    String filePath = uploadPath + File.separator + newFileName;
                    item.write(new File(filePath));

                    // Update database
                    boolean dbUpdated = updateDatabase(userId, instituteCode, fileType, newFileName);

                    if (dbUpdated) {
                        return "SUCCESS: File uploaded successfully";
                    } else {
                        // Delete the file if database update failed
                        new File(filePath).delete();
                        return "ERROR: Failed to save file information to database";
                    }
                }
            }

            return "ERROR: No file found in request";

        } catch (FileUploadException e) {
            System.err.println("File upload error: " + e.getMessage());
            e.printStackTrace();
            return "ERROR: Upload failed - " + e.getMessage();
        } catch (Exception e) {
            System.err.println("Error processing upload: " + e.getMessage());
            e.printStackTrace();
            return "ERROR: " + e.getMessage();
        }
    }

    /**
     * Validate the uploaded file
     */
    private String validateFile(FileItem item, String fileType, String extension) {
        long fileSize = item.getSize();

        if ("photo".equals(fileType)) {
            // Photo validation
            if (!isValidExtension(extension, PHOTO_EXTENSIONS)) {
                return "ERROR: Photo must be in JPG, JPEG, or PNG format";
            }
            if (fileSize > MAX_PHOTO_SIZE) {
                return "ERROR: Photo size must be less than 30KB";
            }
        } else {
            // PDF validation for certificates
            if (!isValidExtension(extension, PDF_EXTENSIONS)) {
                return "ERROR: Certificate must be in PDF format";
            }
            if (fileSize > MAX_PDF_SIZE) {
                return "ERROR: File size must be less than 100KB";
            }
        }

        return "VALID";
    }

    /**
     * Check if extension is in allowed list
     */
    private boolean isValidExtension(String extension, String[] allowedExtensions) {
        for (String allowed : allowedExtensions) {
            if (allowed.equalsIgnoreCase(extension)) {
                return true;
            }
        }
        return false;
    }

    /**
     * Generate unique filename for storage
     */
    private String generateFileName(String userId, String fileType, String extension) {
        // Format: userId_fileType_timestamp.extension
        return userId + "_" + fileType + "_" + System.currentTimeMillis() + "." + extension;
    }

    /**
     * Update database with file information
     */
    private boolean updateDatabase(String userId, String instituteCode,
                                    String fileType, String fileName) {
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOnlineAdmConnection();

            // Determine column name based on file type
            String columnName = getColumnName(fileType);
            if (columnName == null) {
                return false;
            }

            // Check if record exists
            String checkQuery = "SELECT COUNT(*) FROM upload_file WHERE marksheet_no = ?";
            pstmt = con.prepareStatement(checkQuery);
            pstmt.setString(1, userId);
            rs = pstmt.executeQuery();
            rs.next();
            int count = rs.getInt(1);
            rs.close();
            pstmt.close();

            String query;
            if (count > 0) {
                // Update existing record
                query = "UPDATE upload_file SET " + columnName + " = ?, " +
                       "upload_date = CURRENT_TIMESTAMP WHERE marksheet_no = ?";
                pstmt = con.prepareStatement(query);
                pstmt.setString(1, fileName);
                pstmt.setString(2, userId);
            } else {
                // Insert new record
                query = "INSERT INTO upload_file (marksheet_no, institute_code, " +
                       columnName + ", upload_date) VALUES (?, ?, ?, CURRENT_TIMESTAMP)";
                pstmt = con.prepareStatement(query);
                pstmt.setString(1, userId);
                pstmt.setString(2, instituteCode);
                pstmt.setString(3, fileName);
            }

            int result = pstmt.executeUpdate();
            return result > 0;

        } catch (SQLException e) {
            System.err.println("Database error during upload: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            closeResources(rs, pstmt, con);
        }
    }

    /**
     * Map file type to database column name
     */
    private String getColumnName(String fileType) {
        switch (fileType) {
            case "photo":
                return "img_name";
            case "ssc":
                return "ssc_certificate";
            case "hsc":
                return "hsc_certificate";
            case "caste":
                return "caste_certificate";
            case "lc":
                return "leaving_certificate";
            case "sports":
                return "sports_certificate";
            case "domicile":
                return "domicile_certificate";
            case "income":
                return "income_certificate";
            case "grad":
                return "hsc_certificate"; // Reuse for PG graduation cert
            default:
                return null;
        }
    }

    /**
     * Get uploaded file name from database
     */
    public String getUploadedFileName(String userId, String fileType) {
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOnlineAdmConnection();

            String columnName = getColumnName(fileType);
            if (columnName == null) {
                return null;
            }

            String query = "SELECT " + columnName + " FROM upload_file WHERE marksheet_no = ?";
            pstmt = con.prepareStatement(query);
            pstmt.setString(1, userId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getString(1);
            }

        } catch (SQLException e) {
            System.err.println("Error getting uploaded file name: " + e.getMessage());
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, con);
        }

        return null;
    }

    /**
     * Check if all required files are uploaded
     */
    public boolean areAllFilesUploaded(String userId, String[] requiredFileTypes) {
        for (String fileType : requiredFileTypes) {
            String fileName = getUploadedFileName(userId, fileType);
            if (fileName == null || fileName.trim().isEmpty()) {
                return false;
            }
        }
        return true;
    }

    /**
     * Get all uploaded files for a user
     */
    public java.util.Map<String, String> getAllUploadedFiles(String userId) {
        java.util.Map<String, String> files = new java.util.HashMap<>();
        Connection con = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            con = DBConnection.getOnlineAdmConnection();

            String query = "SELECT img_name, ssc_certificate, hsc_certificate, " +
                          "caste_certificate, sports_certificate, domicile_certificate, " +
                          "income_certificate, leaving_certificate " +
                          "FROM upload_file WHERE marksheet_no = ?";
            pstmt = con.prepareStatement(query);
            pstmt.setString(1, userId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                files.put("photo", rs.getString("img_name"));
                files.put("ssc", rs.getString("ssc_certificate"));
                files.put("hsc", rs.getString("hsc_certificate"));
                files.put("caste", rs.getString("caste_certificate"));
                files.put("sports", rs.getString("sports_certificate"));
                files.put("domicile", rs.getString("domicile_certificate"));
                files.put("income", rs.getString("income_certificate"));
                files.put("lc", rs.getString("leaving_certificate"));
            }

        } catch (SQLException e) {
            System.err.println("Error getting all uploaded files: " + e.getMessage());
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, con);
        }

        return files;
    }

    /**
     * Delete uploaded file
     */
    public boolean deleteUploadedFile(String userId, String fileType, ServletContext context) {
        Connection con = null;
        PreparedStatement pstmt = null;

        try {
            // Get the filename first
            String fileName = getUploadedFileName(userId, fileType);
            if (fileName == null || fileName.trim().isEmpty()) {
                return false;
            }

            // Delete from database
            con = DBConnection.getOnlineAdmConnection();
            String columnName = getColumnName(fileType);

            String query = "UPDATE upload_file SET " + columnName + " = NULL WHERE marksheet_no = ?";
            pstmt = con.prepareStatement(query);
            pstmt.setString(1, userId);
            int result = pstmt.executeUpdate();

            if (result > 0) {
                // Delete physical file
                String filePath = context.getRealPath("") + File.separator +
                                 UPLOAD_DIR + File.separator + fileName;
                File file = new File(filePath);
                if (file.exists()) {
                    file.delete();
                }
                return true;
            }

        } catch (SQLException e) {
            System.err.println("Error deleting file: " + e.getMessage());
            e.printStackTrace();
        } finally {
            try {
                if (pstmt != null) pstmt.close();
                if (con != null) con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }

        return false;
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
