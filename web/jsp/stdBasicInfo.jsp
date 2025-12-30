<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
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
    String updateMode = (String) session.getAttribute("update");

    // Fetch existing data if in update mode
    Connection con = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    // Student details from registration
    String lastName = "", firstName = "", middleName = "", fatherName = "", motherName = "";
    String mobileNo = "", emailId = "";

    // General information fields
    String aadharNo = "", grnNo = "", studentId = "";
    String permAddress = "", permCity = "", permState = "", permPincode = "";
    String localAddress = "", localCity = "", localState = "", localPincode = "";
    String nativeAddress = "", nativeCity = "", nativeState = "", nativePincode = "";
    String birthDate = "", birthPlace = "", gender = "";
    int noOfChildren = 0;
    String caste = "", subCaste = "", religion = "", nationality = "Indian";
    String motherTongue = "", parentMobile = "", parentEmail = "";
    String lastCollege = "", isMaharashtra = "Yes", isVoter = "No";
    String voterState = "", voterDistrict = "";

    try {
        con = DBConnection.getOnlineAdmConnection();

        // Get registration details
        String regQuery = "SELECT * FROM std_registration WHERE marksheet_no = ?";
        pstmt = con.prepareStatement(regQuery);
        pstmt.setString(1, userId);
        rs = pstmt.executeQuery();

        if (rs.next()) {
            lastName = rs.getString("last_name") != null ? rs.getString("last_name") : "";
            firstName = rs.getString("first_name") != null ? rs.getString("first_name") : "";
            middleName = rs.getString("middle_name") != null ? rs.getString("middle_name") : "";
            fatherName = rs.getString("father_name") != null ? rs.getString("father_name") : "";
            motherName = rs.getString("mother_name") != null ? rs.getString("mother_name") : "";
            mobileNo = rs.getString("mobile_no") != null ? rs.getString("mobile_no") : "";
            emailId = rs.getString("email_id") != null ? rs.getString("email_id") : "";
        }
        rs.close();
        pstmt.close();

        // Get general information if exists
        String genQuery = "SELECT * FROM std_general_info WHERE marksheet_no = ?";
        pstmt = con.prepareStatement(genQuery);
        pstmt.setString(1, userId);
        rs = pstmt.executeQuery();

        if (rs.next()) {
            aadharNo = rs.getString("aadhar_no") != null ? rs.getString("aadhar_no") : "";
            grnNo = rs.getString("grn_no") != null ? rs.getString("grn_no") : "";
            studentId = rs.getString("student_id") != null ? rs.getString("student_id") : "";
            permAddress = rs.getString("permanent_address") != null ? rs.getString("permanent_address") : "";
            permCity = rs.getString("permanent_city") != null ? rs.getString("permanent_city") : "";
            permState = rs.getString("permanent_state") != null ? rs.getString("permanent_state") : "";
            permPincode = rs.getString("permanent_pincode") != null ? rs.getString("permanent_pincode") : "";
            localAddress = rs.getString("local_address") != null ? rs.getString("local_address") : "";
            localCity = rs.getString("local_city") != null ? rs.getString("local_city") : "";
            localState = rs.getString("local_state") != null ? rs.getString("local_state") : "";
            localPincode = rs.getString("local_pincode") != null ? rs.getString("local_pincode") : "";
            nativeAddress = rs.getString("native_address") != null ? rs.getString("native_address") : "";
            nativeCity = rs.getString("native_city") != null ? rs.getString("native_city") : "";
            nativeState = rs.getString("native_state") != null ? rs.getString("native_state") : "";
            nativePincode = rs.getString("native_pincode") != null ? rs.getString("native_pincode") : "";

            Date bDate = rs.getDate("birth_date");
            if (bDate != null) {
                birthDate = bDate.toString();
            }
            birthPlace = rs.getString("birth_place") != null ? rs.getString("birth_place") : "";
            gender = rs.getString("gender") != null ? rs.getString("gender") : "";
            noOfChildren = rs.getInt("no_of_children");
            caste = rs.getString("caste") != null ? rs.getString("caste") : "";
            subCaste = rs.getString("sub_caste") != null ? rs.getString("sub_caste") : "";
            religion = rs.getString("religion") != null ? rs.getString("religion") : "";
            nationality = rs.getString("nationality") != null ? rs.getString("nationality") : "Indian";
            motherTongue = rs.getString("mother_tongue") != null ? rs.getString("mother_tongue") : "";
            parentMobile = rs.getString("parent_mobile") != null ? rs.getString("parent_mobile") : "";
            parentEmail = rs.getString("parent_email") != null ? rs.getString("parent_email") : "";
            lastCollege = rs.getString("last_college_attended") != null ? rs.getString("last_college_attended") : "";
            isMaharashtra = rs.getString("is_maharashtra_student") != null ? rs.getString("is_maharashtra_student") : "Yes";
            isVoter = rs.getString("is_voter") != null ? rs.getString("is_voter") : "No";
            voterState = rs.getString("voter_state") != null ? rs.getString("voter_state") : "";
            voterDistrict = rs.getString("voter_district") != null ? rs.getString("voter_district") : "";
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
    <title>General Information - Online Admission System</title>
    <link rel="stylesheet" href="../css/style.css">
    <script src="../js/formcheck_online.js"></script>
    <script>
        // Copy permanent address to local address
        function copyToLocal() {
            document.getElementById('local_address').value = document.getElementById('permanent_address').value;
            document.getElementById('local_city').value = document.getElementById('permanent_city').value;
            document.getElementById('local_state').value = document.getElementById('permanent_state').value;
            document.getElementById('local_pincode').value = document.getElementById('permanent_pincode').value;
        }

        // Copy permanent address to native address
        function copyToNative() {
            document.getElementById('native_address').value = document.getElementById('permanent_address').value;
            document.getElementById('native_city').value = document.getElementById('permanent_city').value;
            document.getElementById('native_state').value = document.getElementById('permanent_state').value;
            document.getElementById('native_pincode').value = document.getElementById('permanent_pincode').value;
        }

        // Toggle voter details section
        function toggleVoter() {
            var isVoter = document.querySelector('input[name="is_voter"]:checked');
            var voterDiv = document.getElementById('voterDetails');
            if (isVoter && isVoter.value === 'Yes') {
                voterDiv.style.display = 'block';
            } else {
                voterDiv.style.display = 'none';
            }
        }

        // Toggle children count for female
        function toggleChildren() {
            var gender = document.querySelector('input[name="gender"]:checked');
            var childDiv = document.getElementById('childrenCount');
            if (gender && gender.value === 'Female') {
                childDiv.style.display = 'block';
            } else {
                childDiv.style.display = 'none';
            }
        }

        // Initialize on page load
        window.onload = function() {
            toggleVoter();
            toggleChildren();
        };
    </script>
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Student General Information</p>
    </div>

    <%@ include file="../menuHover.jsp" %>

    <div class="container">
        <div class="form-container" style="max-width: 900px;">
            <h2>Student General Information Form</h2>

            <%-- Display messages --%>
            <%
                String message = (String) request.getAttribute("message");
                String errorMessage = (String) request.getAttribute("errorMessage");
                if (message != null) {
            %>
                <div class="alert alert-success"><%= message %></div>
            <% } %>
            <% if (errorMessage != null) { %>
                <div class="alert alert-error"><%= errorMessage %></div>
            <% } %>

            <div class="alert alert-info">
                <strong>Note:</strong> Fields marked with <span style="color: red;">*</span> are mandatory.
                Please verify the correctness of the data before clicking Submit.
            </div>

            <form name="stdBasicInfoForm" action="insertBasic.jsp" method="post"
                  onsubmit="return confirmProceed()">

                <input type="hidden" name="marksheet_no" value="<%= userId %>">
                <input type="hidden" name="institute_code" value="<%= instituteCode %>">

                <div class="section-header">Personal Details</div>

                <div class="form-row">
                    <div class="form-group">
                        <label>Marksheet Number</label>
                        <input type="text" value="<%= userId %>" readonly
                               style="background-color: #f5f5f5;">
                    </div>
                    <div class="form-group">
                        <label class="required">Aadhar Card Number</label>
                        <input type="text" name="aadhar_no" id="aadhar_no"
                               value="<%= aadharNo %>" maxlength="12"
                               pattern="\d{12}" placeholder="12 digit Aadhar number">
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label>GRN Number</label>
                        <input type="text" name="grn_no" id="grn_no"
                               value="<%= grnNo %>" maxlength="50"
                               placeholder="General Registration Number">
                    </div>
                    <div class="form-group">
                        <label>Student ID</label>
                        <input type="text" name="student_id" id="student_id"
                               value="<%= studentId %>" maxlength="50"
                               placeholder="Student ID (for Junior College)">
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label>Last Name</label>
                        <input type="text" value="<%= lastName %>" readonly
                               style="background-color: #f5f5f5;">
                    </div>
                    <div class="form-group">
                        <label>First Name</label>
                        <input type="text" value="<%= firstName %>" readonly
                               style="background-color: #f5f5f5;">
                    </div>
                    <div class="form-group">
                        <label>Middle Name</label>
                        <input type="text" value="<%= middleName %>" readonly
                               style="background-color: #f5f5f5;">
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label>Father's Name</label>
                        <input type="text" value="<%= fatherName %>" readonly
                               style="background-color: #f5f5f5;">
                    </div>
                    <div class="form-group">
                        <label>Mother's Name</label>
                        <input type="text" value="<%= motherName %>" readonly
                               style="background-color: #f5f5f5;">
                    </div>
                </div>

                <div class="section-header">Permanent Address</div>

                <div class="form-group">
                    <label class="required">Address</label>
                    <textarea name="permanent_address" id="permanent_address"
                              rows="3" required><%= permAddress %></textarea>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="required">City</label>
                        <input type="text" name="permanent_city" id="permanent_city"
                               value="<%= permCity %>" required>
                    </div>
                    <div class="form-group">
                        <label class="required">State</label>
                        <input type="text" name="permanent_state" id="permanent_state"
                               value="<%= permState %>" required>
                    </div>
                    <div class="form-group">
                        <label class="required">Pincode</label>
                        <input type="text" name="permanent_pincode" id="permanent_pincode"
                               value="<%= permPincode %>" maxlength="6" pattern="\d{6}" required>
                    </div>
                </div>

                <div class="section-header">
                    Local Address
                    <button type="button" class="btn btn-secondary" onclick="copyToLocal()"
                            style="float: right; padding: 5px 15px; font-size: 12px;">
                        Same as Permanent Address
                    </button>
                </div>

                <div class="form-group">
                    <label>Address</label>
                    <textarea name="local_address" id="local_address" rows="3"><%= localAddress %></textarea>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label>City</label>
                        <input type="text" name="local_city" id="local_city" value="<%= localCity %>">
                    </div>
                    <div class="form-group">
                        <label>State</label>
                        <input type="text" name="local_state" id="local_state" value="<%= localState %>">
                    </div>
                    <div class="form-group">
                        <label>Pincode</label>
                        <input type="text" name="local_pincode" id="local_pincode"
                               value="<%= localPincode %>" maxlength="6">
                    </div>
                </div>

                <div class="section-header">
                    Native Address
                    <button type="button" class="btn btn-secondary" onclick="copyToNative()"
                            style="float: right; padding: 5px 15px; font-size: 12px;">
                        Same as Permanent Address
                    </button>
                </div>

                <div class="form-group">
                    <label>Address</label>
                    <textarea name="native_address" id="native_address" rows="3"><%= nativeAddress %></textarea>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label>City</label>
                        <input type="text" name="native_city" id="native_city" value="<%= nativeCity %>">
                    </div>
                    <div class="form-group">
                        <label>State</label>
                        <input type="text" name="native_state" id="native_state" value="<%= nativeState %>">
                    </div>
                    <div class="form-group">
                        <label>Pincode</label>
                        <input type="text" name="native_pincode" id="native_pincode"
                               value="<%= nativePincode %>" maxlength="6">
                    </div>
                </div>

                <div class="section-header">Personal Information</div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="required">Date of Birth</label>
                        <input type="date" name="birth_date" id="birth_date"
                               value="<%= birthDate %>" required>
                    </div>
                    <div class="form-group">
                        <label>Birth Place</label>
                        <input type="text" name="birth_place" id="birth_place"
                               value="<%= birthPlace %>">
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="required">Gender</label>
                        <div class="radio-group">
                            <label>
                                <input type="radio" name="gender" value="Male"
                                       onchange="toggleChildren()"
                                       <%= "Male".equals(gender) ? "checked" : "" %>> Male
                            </label>
                            <label>
                                <input type="radio" name="gender" value="Female"
                                       onchange="toggleChildren()"
                                       <%= "Female".equals(gender) ? "checked" : "" %>> Female
                            </label>
                            <label>
                                <input type="radio" name="gender" value="Other"
                                       onchange="toggleChildren()"
                                       <%= "Other".equals(gender) ? "checked" : "" %>> Other
                            </label>
                        </div>
                    </div>
                </div>

                <div class="form-group" id="childrenCount"
                     style="display: <%= "Female".equals(gender) ? "block" : "none" %>;">
                    <label>Number of Children (for female students)</label>
                    <input type="number" name="no_of_children" id="no_of_children"
                           value="<%= noOfChildren %>" min="0" max="10" style="width: 100px;">
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="required">Caste</label>
                        <input type="text" name="caste" id="caste"
                               value="<%= caste %>" required>
                    </div>
                    <div class="form-group">
                        <label>Sub-Caste</label>
                        <input type="text" name="sub_caste" id="sub_caste"
                               value="<%= subCaste %>">
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="required">Religion</label>
                        <select name="religion" id="religion" required>
                            <option value="">-- Select Religion --</option>
                            <option value="Hindu" <%= "Hindu".equals(religion) ? "selected" : "" %>>Hindu</option>
                            <option value="Muslim" <%= "Muslim".equals(religion) ? "selected" : "" %>>Muslim</option>
                            <option value="Christian" <%= "Christian".equals(religion) ? "selected" : "" %>>Christian</option>
                            <option value="Sikh" <%= "Sikh".equals(religion) ? "selected" : "" %>>Sikh</option>
                            <option value="Buddhist" <%= "Buddhist".equals(religion) ? "selected" : "" %>>Buddhist</option>
                            <option value="Jain" <%= "Jain".equals(religion) ? "selected" : "" %>>Jain</option>
                            <option value="Other" <%= "Other".equals(religion) ? "selected" : "" %>>Other</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label class="required">Nationality</label>
                        <input type="text" name="nationality" id="nationality"
                               value="<%= nationality %>" required>
                    </div>
                    <div class="form-group">
                        <label>Mother Tongue</label>
                        <input type="text" name="mother_tongue" id="mother_tongue"
                               value="<%= motherTongue %>">
                    </div>
                </div>

                <div class="section-header">Parent Contact Details</div>

                <div class="form-row">
                    <div class="form-group">
                        <label>Parent's Mobile Number</label>
                        <input type="tel" name="parent_mobile" id="parent_mobile"
                               value="<%= parentMobile %>" maxlength="10" pattern="\d{10}">
                    </div>
                    <div class="form-group">
                        <label>Parent's Email ID</label>
                        <input type="email" name="parent_email" id="parent_email"
                               value="<%= parentEmail %>">
                    </div>
                </div>

                <div class="section-header">Education & Other Details</div>

                <div class="form-group">
                    <label class="required">Last College Attended</label>
                    <input type="text" name="last_college" id="last_college"
                           value="<%= lastCollege %>" required
                           placeholder="Name of last college/school attended">
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="required">Are you from Maharashtra State?</label>
                        <div class="radio-group">
                            <label>
                                <input type="radio" name="is_maharashtra" value="Yes"
                                       <%= "Yes".equals(isMaharashtra) ? "checked" : "" %>> Yes
                            </label>
                            <label>
                                <input type="radio" name="is_maharashtra" value="No"
                                       <%= "No".equals(isMaharashtra) ? "checked" : "" %>> No
                            </label>
                        </div>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label>Is your name enrolled in the voters list?</label>
                        <div class="radio-group">
                            <label>
                                <input type="radio" name="is_voter" value="Yes"
                                       onchange="toggleVoter()"
                                       <%= "Yes".equals(isVoter) ? "checked" : "" %>> Yes
                            </label>
                            <label>
                                <input type="radio" name="is_voter" value="No"
                                       onchange="toggleVoter()"
                                       <%= "No".equals(isVoter) ? "checked" : "" %>> No
                            </label>
                        </div>
                    </div>
                </div>

                <div id="voterDetails" style="display: <%= "Yes".equals(isVoter) ? "block" : "none" %>;">
                    <div class="form-row">
                        <div class="form-group">
                            <label>Voter State</label>
                            <input type="text" name="voter_state" id="voter_state"
                                   value="<%= voterState %>">
                        </div>
                        <div class="form-group">
                            <label>Voter District</label>
                            <input type="text" name="voter_district" id="voter_district"
                                   value="<%= voterDistrict %>">
                        </div>
                    </div>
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
