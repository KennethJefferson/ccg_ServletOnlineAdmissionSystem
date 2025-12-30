<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.io.*" %>
<%@ page import="java.util.*" %>
<%@ page import="org.apache.commons.fileupload.*" %>
<%@ page import="org.apache.commons.fileupload.disk.*" %>
<%@ page import="org.apache.commons.fileupload.servlet.*" %>
<%@ page import="databasefile.DBConnection" %>
<%
    // File upload popup page
    String userId = (String) session.getAttribute("userId");
    if (userId == null || userId.isEmpty()) {
        out.println("<script>alert('Session expired. Please login again.'); window.close();</script>");
        return;
    }

    String fileType = request.getParameter("fileType");
    String title = request.getParameter("title");
    if (title == null) title = "Upload File";

    String message = "";
    String messageType = "";
    boolean uploadSuccess = false;

    // Handle file upload if this is a POST request
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        // Check if the request is multipart
        boolean isMultipart = ServletFileUpload.isMultipartContent(request);

        if (isMultipart) {
            // Configure upload settings
            DiskFileItemFactory factory = new DiskFileItemFactory();
            factory.setSizeThreshold(1024 * 1024); // 1MB threshold
            factory.setRepository(new File(System.getProperty("java.io.tmpdir")));

            ServletFileUpload upload = new ServletFileUpload(factory);
            upload.setFileSizeMax(100 * 1024); // Max 100KB per file
            upload.setSizeMax(200 * 1024); // Max 200KB total

            String uploadPath = application.getRealPath("/") + "uploads";
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }

            try {
                List<FileItem> items = upload.parseRequest(request);

                String uploadedFileType = "";
                FileItem fileItem = null;

                for (FileItem item : items) {
                    if (item.isFormField()) {
                        if ("fileType".equals(item.getFieldName())) {
                            uploadedFileType = item.getString();
                        }
                    } else {
                        fileItem = item;
                    }
                }

                if (fileItem != null && fileItem.getSize() > 0) {
                    String fileName = fileItem.getName();
                    // Get only the filename (not full path)
                    if (fileName.contains("\\")) {
                        fileName = fileName.substring(fileName.lastIndexOf("\\") + 1);
                    }
                    if (fileName.contains("/")) {
                        fileName = fileName.substring(fileName.lastIndexOf("/") + 1);
                    }

                    String extension = fileName.substring(fileName.lastIndexOf(".") + 1).toLowerCase();

                    // Validate file type based on upload type
                    boolean validFile = false;
                    if ("photo".equals(uploadedFileType)) {
                        // Photo must be JPG or PNG and max 30KB
                        if (("jpg".equals(extension) || "jpeg".equals(extension) || "png".equals(extension))
                            && fileItem.getSize() <= 30 * 1024) {
                            validFile = true;
                        } else if (fileItem.getSize() > 30 * 1024) {
                            message = "Photo file size must be less than 30KB";
                            messageType = "error";
                        } else {
                            message = "Photo must be in JPG or PNG format";
                            messageType = "error";
                        }
                    } else {
                        // Certificates must be PDF
                        if ("pdf".equals(extension)) {
                            validFile = true;
                        } else {
                            message = "Only PDF files are allowed for certificates";
                            messageType = "error";
                        }
                    }

                    if (validFile) {
                        // Generate unique filename
                        String newFileName = userId + "_" + uploadedFileType + "_" +
                                           System.currentTimeMillis() + "." + extension;
                        String filePath = uploadPath + File.separator + newFileName;

                        // Save the file
                        fileItem.write(new File(filePath));

                        // Update database
                        Connection con = null;
                        PreparedStatement pstmt = null;

                        try {
                            con = DBConnection.getOnlineAdmConnection();

                            // Check if record exists
                            String checkQuery = "SELECT COUNT(*) FROM upload_file WHERE marksheet_no = ?";
                            pstmt = con.prepareStatement(checkQuery);
                            pstmt.setString(1, userId);
                            ResultSet rs = pstmt.executeQuery();
                            rs.next();
                            int count = rs.getInt(1);
                            rs.close();
                            pstmt.close();

                            String columnName = "";
                            switch (uploadedFileType) {
                                case "photo": columnName = "img_name"; break;
                                case "ssc": columnName = "ssc_certificate"; break;
                                case "hsc": columnName = "hsc_certificate"; break;
                                case "caste": columnName = "caste_certificate"; break;
                                case "lc": columnName = "leaving_certificate"; break;
                                case "sports": columnName = "sports_certificate"; break;
                                case "domicile": columnName = "domicile_certificate"; break;
                                case "income": columnName = "income_certificate"; break;
                                case "grad": columnName = "hsc_certificate"; break; // Reuse for PG
                                default: columnName = "img_name";
                            }

                            String query;
                            if (count > 0) {
                                query = "UPDATE upload_file SET " + columnName + " = ?, upload_date = CURRENT_TIMESTAMP WHERE marksheet_no = ?";
                                pstmt = con.prepareStatement(query);
                                pstmt.setString(1, newFileName);
                                pstmt.setString(2, userId);
                            } else {
                                String instituteCode = (String) session.getAttribute("instituteCode");
                                query = "INSERT INTO upload_file (marksheet_no, institute_code, " + columnName + ", upload_date) VALUES (?, ?, ?, CURRENT_TIMESTAMP)";
                                pstmt = con.prepareStatement(query);
                                pstmt.setString(1, userId);
                                pstmt.setString(2, instituteCode);
                                pstmt.setString(3, newFileName);
                            }

                            int result = pstmt.executeUpdate();

                            if (result > 0) {
                                message = "File uploaded successfully!";
                                messageType = "success";
                                uploadSuccess = true;
                            } else {
                                message = "Failed to save file information.";
                                messageType = "error";
                            }

                        } catch (SQLException e) {
                            message = "Database error: " + e.getMessage();
                            messageType = "error";
                            e.printStackTrace();
                        } finally {
                            try {
                                if (pstmt != null) pstmt.close();
                                if (con != null) con.close();
                            } catch (SQLException e) {
                                e.printStackTrace();
                            }
                        }
                    }
                } else {
                    message = "Please select a file to upload.";
                    messageType = "error";
                }

            } catch (FileUploadException e) {
                message = "Upload error: " + e.getMessage();
                messageType = "error";
                e.printStackTrace();
            } catch (Exception e) {
                message = "Error: " + e.getMessage();
                messageType = "error";
                e.printStackTrace();
            }
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Upload <%= title %></title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f5f5f5;
            margin: 0;
            padding: 20px;
        }
        .upload-container {
            background: white;
            padding: 25px;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            max-width: 400px;
            margin: 0 auto;
        }
        h3 {
            color: #2c3e50;
            margin-top: 0;
            text-align: center;
        }
        .form-group {
            margin-bottom: 20px;
        }
        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
            color: #555;
        }
        .form-group input[type="file"] {
            width: 100%;
            padding: 10px;
            border: 2px dashed #ddd;
            border-radius: 4px;
            background: #fafafa;
        }
        .form-group input[type="file"]:hover {
            border-color: #3498db;
        }
        .btn {
            padding: 10px 25px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 14px;
            font-weight: 600;
        }
        .btn-primary {
            background-color: #3498db;
            color: white;
        }
        .btn-primary:hover {
            background-color: #2980b9;
        }
        .btn-secondary {
            background-color: #95a5a6;
            color: white;
        }
        .alert {
            padding: 12px 15px;
            border-radius: 4px;
            margin-bottom: 20px;
            text-align: center;
        }
        .alert-success {
            background-color: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }
        .alert-error {
            background-color: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }
        .instructions {
            font-size: 12px;
            color: #666;
            margin-top: 5px;
        }
        .button-group {
            text-align: center;
            margin-top: 20px;
        }
        .button-group button {
            margin: 0 5px;
        }
    </style>
</head>
<body>
    <div class="upload-container">
        <h3>Upload <%= title %></h3>

        <% if (!message.isEmpty()) { %>
            <div class="alert alert-<%= messageType %>">
                <%= message %>
            </div>
        <% } %>

        <% if (uploadSuccess) { %>
            <script>
                // Update parent window
                if (window.opener && !window.opener.closed) {
                    window.opener.updateUploadStatus('<%= fileType %>', 'uploaded');
                }
            </script>
            <div class="button-group">
                <button class="btn btn-secondary" onclick="window.close();">Close Window</button>
            </div>
        <% } else { %>
            <form action="upload.jsp" method="post" enctype="multipart/form-data">
                <input type="hidden" name="fileType" value="<%= fileType %>">

                <div class="form-group">
                    <label>Select File:</label>
                    <input type="file" name="uploadFile" required
                           accept="<%= "photo".equals(fileType) ? ".jpg,.jpeg,.png" : ".pdf" %>">
                    <div class="instructions">
                        <% if ("photo".equals(fileType)) { %>
                            Photo must be JPG or PNG format, max 30KB
                        <% } else { %>
                            File must be in PDF format, max 100KB
                        <% } %>
                    </div>
                </div>

                <div class="button-group">
                    <button type="submit" class="btn btn-primary">Upload</button>
                    <button type="button" class="btn btn-secondary" onclick="window.close();">Cancel</button>
                </div>
            </form>
        <% } %>
    </div>
</body>
</html>
