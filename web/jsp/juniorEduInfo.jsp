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

    String userName = (String) session.getAttribute("userName");
    String instituteCode = (String) session.getAttribute("instituteCode");

    // Fetch existing data
    Connection con = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    // Educational details fields - Junior college specific
    String preEnrollmentNo = "", sscMonthYear = "", sscCertNo = "";
    int sscMarksObtained = 0, sscMarksOutof = 0;
    String sscFirstAttempt = "Yes";
    String categoryGroup = "A", subCategory = "";

    // Upload file paths
    String photoPath = "", sscCertPath = "", leavingCertPath = "", casteCertPath = "";
    boolean photoUploaded = false, sscUploaded = false, lcUploaded = false, casteUploaded = false;

    try {
        con = DBConnection.getOnlineAdmConnection();

        // Get educational details if exists
        String eduQuery = "SELECT * FROM edu_detail WHERE marksheet_no = ?";
        pstmt = con.prepareStatement(eduQuery);
        pstmt.setString(1, userId);
        rs = pstmt.executeQuery();

        if (rs.next()) {
            preEnrollmentNo = rs.getString("pre_enrollment_no") != null ? rs.getString("pre_enrollment_no") : "";
            sscMonthYear = rs.getString("ssc_month_year") != null ? rs.getString("ssc_month_year") : "";
            sscCertNo = rs.getString("ssc_certificate_no") != null ? rs.getString("ssc_certificate_no") : "";
            sscMarksObtained = rs.getInt("ssc_marks_obtained");
            sscMarksOutof = rs.getInt("ssc_marks_outof");
            sscFirstAttempt = rs.getString("ssc_first_attempt") != null ? rs.getString("ssc_first_attempt") : "Yes";
            categoryGroup = rs.getString("category_group") != null ? rs.getString("category_group") : "A";
            subCategory = rs.getString("sub_category") != null ? rs.getString("sub_category") : "";
        }
        rs.close();
        pstmt.close();

        // Get upload file status
        String uploadQuery = "SELECT * FROM upload_file WHERE marksheet_no = ?";
        pstmt = con.prepareStatement(uploadQuery);
        pstmt.setString(1, userId);
        rs = pstmt.executeQuery();

        if (rs.next()) {
            photoPath = rs.getString("img_name") != null ? rs.getString("img_name") : "";
            sscCertPath = rs.getString("ssc_certificate") != null ? rs.getString("ssc_certificate") : "";
            leavingCertPath = rs.getString("leaving_certificate") != null ? rs.getString("leaving_certificate") : "";
            casteCertPath = rs.getString("caste_certificate") != null ? rs.getString("caste_certificate") : "";

            photoUploaded = !photoPath.isEmpty();
            sscUploaded = !sscCertPath.isEmpty();
            lcUploaded = !leavingCertPath.isEmpty();
            casteUploaded = !casteCertPath.isEmpty();
        }

    } catch (SQLException e) {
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
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Educational Details - Junior College</title>
    <link rel="stylesheet" href="../css/style.css">
    <script src="../js/formcheck_online.js"></script>
    <script>
        function openUploadPopup(fileType, title) {
            var url = 'upload.jsp?fileType=' + fileType + '&title=' + encodeURIComponent(title);
            window.open(url, 'uploadPopup', 'width=500,height=350,scrollbars=yes,resizable=yes');
        }

        function toggleCategory() {
            var category = document.querySelector('input[name="category_group"]:checked');
            var categoryUpload = document.getElementById('categoryUpload');
            if (category && (category.value === 'B' || category.value === 'C')) {
                categoryUpload.style.display = 'block';
            } else {
                categoryUpload.style.display = 'none';
            }
        }

        function viewFile(filePath) {
            if (filePath && filePath !== '') {
                window.open('../uploads/' + filePath, '_blank');
            } else {
                alert('No file uploaded yet.');
            }
        }

        function validateEduForm() {
            var photoStatus = document.getElementById('photoStatus').value;
            var sscStatus = document.getElementById('sscStatus').value;
            var lcStatus = document.getElementById('lcStatus').value;

            if (photoStatus !== 'uploaded') {
                alert('Please upload your passport size photo.');
                return false;
            }
            if (sscStatus !== 'uploaded') {
                alert('Please upload your SSC marksheet.');
                return false;
            }
            if (lcStatus !== 'uploaded') {
                alert('Please upload your Leaving Certificate.');
                return false;
            }

            var category = document.querySelector('input[name="category_group"]:checked');
            if (category && category.value === 'B') {
                var casteStatus = document.getElementById('casteStatus').value;
                if (casteStatus !== 'uploaded') {
                    alert('Please upload your caste certificate.');
                    return false;
                }
            }

            return confirmProceed();
        }

        function updateUploadStatus(fileType, status) {
            document.getElementById(fileType + 'Status').value = status;
            var msgSpan = document.getElementById(fileType + 'Msg');
            if (msgSpan) {
                if (status === 'uploaded') {
                    msgSpan.innerHTML = '<span style="color: green;">File Uploaded</span>';
                } else {
                    msgSpan.innerHTML = '<span style="color: red;">Not Uploaded</span>';
                }
            }
        }

        window.onload = function() {
            toggleCategory();
        };
    </script>
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Educational Details - Junior College</p>
    </div>

    <%@ include file="../menuHover.jsp" %>

    <div class="container">
        <div class="form-container" style="max-width: 900px;">
            <h2>Educational Details Form - Junior College</h2>

            <div class="alert alert-warning">
                <strong>Important Instructions:</strong>
                <ul style="margin: 10px 0 0 20px;">
                    <li>Upload files of size less than <strong>30KB</strong> for photos</li>
                    <li>Photo format: <strong>JPG or PNG</strong></li>
                    <li>Certificate files: <strong>PDF</strong> format</li>
                    <li><strong>Leaving Certificate is mandatory</strong> for Junior College admission</li>
                </ul>
            </div>

            <form name="eduDetailForm" action="insertEdu.jsp" method="post"
                  onsubmit="return validateEduForm()">

                <input type="hidden" name="marksheet_no" value="<%= userId %>">
                <input type="hidden" name="institute_code" value="<%= instituteCode %>">
                <input type="hidden" name="institute_type" value="junior">

                <input type="hidden" id="photoStatus" value="<%= photoUploaded ? "uploaded" : "" %>">
                <input type="hidden" id="sscStatus" value="<%= sscUploaded ? "uploaded" : "" %>">
                <input type="hidden" id="lcStatus" value="<%= lcUploaded ? "uploaded" : "" %>">
                <input type="hidden" id="casteStatus" value="<%= casteUploaded ? "uploaded" : "" %>">

                <div class="section-header">Document Upload</div>

                <table class="data-table">
                    <tr>
                        <th>Document</th>
                        <th>Status</th>
                        <th>Action</th>
                    </tr>
                    <tr>
                        <td>Passport Size Photo <span style="color: red;">*</span></td>
                        <td id="photoMsg">
                            <% if (photoUploaded) { %>
                                <span style="color: green;">File Uploaded</span>
                            <% } else { %>
                                <span style="color: red;">Not Uploaded</span>
                            <% } %>
                        </td>
                        <td>
                            <button type="button" class="btn btn-primary" style="padding: 5px 15px;"
                                    onclick="openUploadPopup('photo', 'Passport Size Photo')">Upload</button>
                            <% if (photoUploaded) { %>
                                <button type="button" class="btn btn-secondary" style="padding: 5px 15px;"
                                        onclick="viewFile('<%= photoPath %>')">View</button>
                            <% } %>
                        </td>
                    </tr>
                    <tr>
                        <td>SSC Marksheet <span style="color: red;">*</span></td>
                        <td id="sscMsg">
                            <% if (sscUploaded) { %>
                                <span style="color: green;">File Uploaded</span>
                            <% } else { %>
                                <span style="color: red;">Not Uploaded</span>
                            <% } %>
                        </td>
                        <td>
                            <button type="button" class="btn btn-primary" style="padding: 5px 15px;"
                                    onclick="openUploadPopup('ssc', 'SSC Marksheet')">Upload</button>
                            <% if (sscUploaded) { %>
                                <button type="button" class="btn btn-secondary" style="padding: 5px 15px;"
                                        onclick="viewFile('<%= sscCertPath %>')">View</button>
                            <% } %>
                        </td>
                    </tr>
                    <tr>
                        <td>Leaving Certificate <span style="color: red;">*</span></td>
                        <td id="lcMsg">
                            <% if (lcUploaded) { %>
                                <span style="color: green;">File Uploaded</span>
                            <% } else { %>
                                <span style="color: red;">Not Uploaded</span>
                            <% } %>
                        </td>
                        <td>
                            <button type="button" class="btn btn-primary" style="padding: 5px 15px;"
                                    onclick="openUploadPopup('lc', 'Leaving Certificate')">Upload</button>
                            <% if (lcUploaded) { %>
                                <button type="button" class="btn btn-secondary" style="padding: 5px 15px;"
                                        onclick="viewFile('<%= leavingCertPath %>')">View</button>
                            <% } %>
                        </td>
                    </tr>
                </table>

                <div class="section-header">SSC (10th Standard) Details</div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="required">Month & Year of Passing</label>
                        <input type="text" name="ssc_month_year" id="ssc_month_year"
                               value="<%= sscMonthYear %>" maxlength="7"
                               placeholder="MM-YYYY" pattern="\d{2}-\d{4}" required>
                    </div>
                    <div class="form-group">
                        <label>Certificate Number</label>
                        <input type="text" name="ssc_certificate_no" id="ssc_certificate_no"
                               value="<%= sscCertNo %>" maxlength="50">
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="required">Marks Obtained</label>
                        <input type="number" name="ssc_marks_obtained" id="ssc_marks_obtained"
                               value="<%= sscMarksObtained > 0 ? sscMarksObtained : "" %>"
                               min="0" max="1000" required>
                    </div>
                    <div class="form-group">
                        <label class="required">Out Of</label>
                        <input type="number" name="ssc_marks_outof" id="ssc_marks_outof"
                               value="<%= sscMarksOutof > 0 ? sscMarksOutof : "" %>"
                               min="0" max="1000" required>
                    </div>
                </div>

                <div class="form-group">
                    <label>Passed in First Attempt?</label>
                    <div class="radio-group">
                        <label>
                            <input type="radio" name="ssc_first_attempt" value="Yes"
                                   <%= "Yes".equals(sscFirstAttempt) ? "checked" : "" %>> Yes
                        </label>
                        <label>
                            <input type="radio" name="ssc_first_attempt" value="No"
                                   <%= "No".equals(sscFirstAttempt) ? "checked" : "" %>> No
                        </label>
                    </div>
                </div>

                <div class="section-header">Category Selection</div>

                <div class="form-group">
                    <label class="required">Category Group</label>
                    <div class="radio-group">
                        <label>
                            <input type="radio" name="category_group" value="A"
                                   onchange="toggleCategory()"
                                   <%= "A".equals(categoryGroup) ? "checked" : "" %>>
                            <strong>Group A</strong> - Open Category
                        </label>
                        <label>
                            <input type="radio" name="category_group" value="B"
                                   onchange="toggleCategory()"
                                   <%= "B".equals(categoryGroup) ? "checked" : "" %>>
                            <strong>Group B</strong> - Reserved Category
                        </label>
                        <label>
                            <input type="radio" name="category_group" value="C"
                                   onchange="toggleCategory()"
                                   <%= "C".equals(categoryGroup) ? "checked" : "" %>>
                            <strong>Group C</strong> - Special Category
                        </label>
                    </div>
                </div>

                <div id="categoryUpload" style="display: none;">
                    <div class="section-header">Category Certificate Upload</div>

                    <div class="form-group">
                        <label>Sub-Category</label>
                        <select name="sub_category" id="sub_category">
                            <option value="">-- Select Sub-Category --</option>
                            <option value="SC" <%= "SC".equals(subCategory) ? "selected" : "" %>>SC</option>
                            <option value="ST" <%= "ST".equals(subCategory) ? "selected" : "" %>>ST</option>
                            <option value="OBC" <%= "OBC".equals(subCategory) ? "selected" : "" %>>OBC</option>
                            <option value="VJ" <%= "VJ".equals(subCategory) ? "selected" : "" %>>VJ</option>
                            <option value="NT" <%= "NT".equals(subCategory) ? "selected" : "" %>>NT</option>
                        </select>
                    </div>

                    <table class="data-table">
                        <tr>
                            <th>Document</th>
                            <th>Status</th>
                            <th>Action</th>
                        </tr>
                        <tr>
                            <td>Caste Certificate</td>
                            <td id="casteMsg">
                                <% if (casteUploaded) { %>
                                    <span style="color: green;">File Uploaded</span>
                                <% } else { %>
                                    <span style="color: red;">Not Uploaded</span>
                                <% } %>
                            </td>
                            <td>
                                <button type="button" class="btn btn-primary" style="padding: 5px 15px;"
                                        onclick="openUploadPopup('caste', 'Caste Certificate')">Upload</button>
                            </td>
                        </tr>
                    </table>
                </div>

                <div class="form-group text-center mt-20">
                    <button type="submit" class="btn btn-success">Next &raquo;</button>
                    <button type="reset" class="btn btn-secondary">Clear</button>
                </div>
            </form>
        </div>
    </div>

    <div class="footer">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>
</body>
</html>
