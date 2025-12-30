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

    // Educational details fields - PG specific (includes graduation details)
    String preEnrollmentNo = "";
    String sscMonthYear = "", sscCertNo = "";
    int sscMarksObtained = 0, sscMarksOutof = 0;
    String sscFirstAttempt = "Yes";
    String hscMonthYear = "", hscCertNo = "";
    int hscMarksObtained = 0, hscMarksOutof = 0;
    String hscFirstAttempt = "Yes", hscStream = "";
    // Graduation details
    String gradMonthYear = "", gradCertNo = "", gradUniversity = "";
    int gradMarksObtained = 0, gradMarksOutof = 0;
    String gradDegree = "", gradStream = "";
    String categoryGroup = "A", subCategory = "";

    // Upload file paths
    String photoPath = "", sscCertPath = "", hscCertPath = "", gradCertPath = "", casteCertPath = "";
    boolean photoUploaded = false, sscUploaded = false, hscUploaded = false, gradUploaded = false, casteUploaded = false;

    try {
        con = DBConnection.getOnlineAdmConnection();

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
            hscMonthYear = rs.getString("hsc_month_year") != null ? rs.getString("hsc_month_year") : "";
            hscCertNo = rs.getString("hsc_certificate_no") != null ? rs.getString("hsc_certificate_no") : "";
            hscMarksObtained = rs.getInt("hsc_marks_obtained");
            hscMarksOutof = rs.getInt("hsc_marks_outof");
            hscFirstAttempt = rs.getString("hsc_first_attempt") != null ? rs.getString("hsc_first_attempt") : "Yes";
            hscStream = rs.getString("hsc_stream") != null ? rs.getString("hsc_stream") : "";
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
            hscCertPath = rs.getString("hsc_certificate") != null ? rs.getString("hsc_certificate") : "";
            casteCertPath = rs.getString("caste_certificate") != null ? rs.getString("caste_certificate") : "";
            // Note: grad certificate would need additional column in upload_file table

            photoUploaded = !photoPath.isEmpty();
            sscUploaded = !sscCertPath.isEmpty();
            hscUploaded = !hscCertPath.isEmpty();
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
    <title>Educational Details - Post Graduation</title>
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
            var gradStatus = document.getElementById('gradStatus').value;

            if (photoStatus !== 'uploaded') {
                alert('Please upload your passport size photo.');
                return false;
            }
            if (gradStatus !== 'uploaded') {
                alert('Please upload your Graduation marksheet/certificate.');
                return false;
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
        <p>Educational Details - Post Graduation</p>
    </div>

    <%@ include file="../menuHover.jsp" %>

    <div class="container">
        <div class="form-container" style="max-width: 900px;">
            <h2>Educational Details Form - Post Graduation</h2>

            <div class="alert alert-warning">
                <strong>Important:</strong> Post Graduate applicants must provide graduation details.
                Upload all required certificates in PDF format.
            </div>

            <form name="eduDetailForm" action="insertEdu.jsp" method="post"
                  onsubmit="return validateEduForm()">

                <input type="hidden" name="marksheet_no" value="<%= userId %>">
                <input type="hidden" name="institute_code" value="<%= instituteCode %>">
                <input type="hidden" name="institute_type" value="pg">

                <input type="hidden" id="photoStatus" value="<%= photoUploaded ? "uploaded" : "" %>">
                <input type="hidden" id="gradStatus" value="<%= gradUploaded ? "uploaded" : "" %>">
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
                        </td>
                    </tr>
                    <tr>
                        <td>Graduation Marksheet/Certificate <span style="color: red;">*</span></td>
                        <td id="gradMsg">
                            <% if (gradUploaded) { %>
                                <span style="color: green;">File Uploaded</span>
                            <% } else { %>
                                <span style="color: red;">Not Uploaded</span>
                            <% } %>
                        </td>
                        <td>
                            <button type="button" class="btn btn-primary" style="padding: 5px 15px;"
                                    onclick="openUploadPopup('grad', 'Graduation Certificate')">Upload</button>
                        </td>
                    </tr>
                </table>

                <div class="section-header">Graduation Details</div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="required">Degree</label>
                        <select name="grad_degree" id="grad_degree" required>
                            <option value="">-- Select Degree --</option>
                            <option value="B.A.">B.A. (Bachelor of Arts)</option>
                            <option value="B.Com.">B.Com. (Bachelor of Commerce)</option>
                            <option value="B.Sc.">B.Sc. (Bachelor of Science)</option>
                            <option value="B.E.">B.E. (Bachelor of Engineering)</option>
                            <option value="B.Tech.">B.Tech. (Bachelor of Technology)</option>
                            <option value="BBA">BBA (Bachelor of Business Administration)</option>
                            <option value="BCA">BCA (Bachelor of Computer Applications)</option>
                            <option value="Other">Other</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label class="required">University</label>
                        <input type="text" name="grad_university" id="grad_university"
                               value="<%= gradUniversity %>" required
                               placeholder="University name">
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="required">Month & Year of Passing</label>
                        <input type="text" name="grad_month_year" id="grad_month_year"
                               value="<%= gradMonthYear %>" maxlength="7"
                               placeholder="MM-YYYY" pattern="\d{2}-\d{4}" required>
                    </div>
                    <div class="form-group">
                        <label>Specialization/Stream</label>
                        <input type="text" name="grad_stream" id="grad_stream"
                               value="<%= gradStream %>" placeholder="e.g., Computer Science">
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="required">Marks/CGPA Obtained</label>
                        <input type="number" name="grad_marks_obtained" id="grad_marks_obtained"
                               value="<%= gradMarksObtained > 0 ? gradMarksObtained : "" %>"
                               min="0" step="0.01" required>
                    </div>
                    <div class="form-group">
                        <label class="required">Out Of</label>
                        <input type="number" name="grad_marks_outof" id="grad_marks_outof"
                               value="<%= gradMarksOutof > 0 ? gradMarksOutof : "" %>"
                               min="0" step="0.01" required>
                    </div>
                </div>

                <div class="section-header">HSC (12th Standard) Details</div>

                <div class="form-row">
                    <div class="form-group">
                        <label>Month & Year of Passing</label>
                        <input type="text" name="hsc_month_year" id="hsc_month_year"
                               value="<%= hscMonthYear %>" maxlength="7"
                               placeholder="MM-YYYY" pattern="\d{2}-\d{4}">
                    </div>
                    <div class="form-group">
                        <label>Marks Obtained</label>
                        <input type="number" name="hsc_marks_obtained" id="hsc_marks_obtained"
                               value="<%= hscMarksObtained > 0 ? hscMarksObtained : "" %>"
                               min="0" max="1000">
                    </div>
                    <div class="form-group">
                        <label>Out Of</label>
                        <input type="number" name="hsc_marks_outof" id="hsc_marks_outof"
                               value="<%= hscMarksOutof > 0 ? hscMarksOutof : "" %>"
                               min="0" max="1000">
                    </div>
                </div>

                <div class="section-header">SSC (10th Standard) Details</div>

                <div class="form-row">
                    <div class="form-group">
                        <label>Month & Year of Passing</label>
                        <input type="text" name="ssc_month_year" id="ssc_month_year"
                               value="<%= sscMonthYear %>" maxlength="7"
                               placeholder="MM-YYYY" pattern="\d{2}-\d{4}">
                    </div>
                    <div class="form-group">
                        <label>Marks Obtained</label>
                        <input type="number" name="ssc_marks_obtained" id="ssc_marks_obtained"
                               value="<%= sscMarksObtained > 0 ? sscMarksObtained : "" %>"
                               min="0" max="1000">
                    </div>
                    <div class="form-group">
                        <label>Out Of</label>
                        <input type="number" name="ssc_marks_outof" id="ssc_marks_outof"
                               value="<%= sscMarksOutof > 0 ? sscMarksOutof : "" %>"
                               min="0" max="1000">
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
                            <strong>Group A</strong> - Open
                        </label>
                        <label>
                            <input type="radio" name="category_group" value="B"
                                   onchange="toggleCategory()"
                                   <%= "B".equals(categoryGroup) ? "checked" : "" %>>
                            <strong>Group B</strong> - Reserved
                        </label>
                        <label>
                            <input type="radio" name="category_group" value="C"
                                   onchange="toggleCategory()"
                                   <%= "C".equals(categoryGroup) ? "checked" : "" %>>
                            <strong>Group C</strong> - Special
                        </label>
                    </div>
                </div>

                <div id="categoryUpload" style="display: none;">
                    <div class="section-header">Category Certificate</div>
                    <table class="data-table">
                        <tr>
                            <th>Document</th>
                            <th>Status</th>
                            <th>Action</th>
                        </tr>
                        <tr>
                            <td>Caste/Category Certificate</td>
                            <td id="casteMsg">
                                <% if (casteUploaded) { %>
                                    <span style="color: green;">Uploaded</span>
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
