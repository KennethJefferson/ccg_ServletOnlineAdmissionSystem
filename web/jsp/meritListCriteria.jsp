<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="databasefile.DBConnection" %>
<%
    // Merit List Criteria Selection Page
    // Allows user to select filters for generating merit list

    String userId = (String) session.getAttribute("userId");
    String userRole = (String) session.getAttribute("userRole");

    // Check if user has permission (admin or user role)
    if (!"admin".equals(userRole) && !"user".equals(userRole)) {
        response.sendRedirect("../login.jsp?error=unauthorized");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Merit List Criteria - Online Admission System</title>
    <link rel="stylesheet" href="../css/style.css">
    <script src="../js/ajax.js"></script>
    <style>
        .criteria-container {
            max-width: 800px;
        }
        .criteria-form {
            background: white;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .criteria-form h2 {
            color: #2c3e50;
            margin-bottom: 25px;
            padding-bottom: 10px;
            border-bottom: 2px solid #3498db;
        }
        .form-section {
            margin-bottom: 25px;
            padding-bottom: 25px;
            border-bottom: 1px solid #eee;
        }
        .form-section:last-child {
            border-bottom: none;
            margin-bottom: 0;
            padding-bottom: 0;
        }
        .form-section h4 {
            margin-top: 0;
            color: #34495e;
            margin-bottom: 15px;
        }
        .form-row {
            display: flex;
            gap: 20px;
            flex-wrap: wrap;
        }
        .form-row .form-group {
            flex: 1;
            min-width: 200px;
        }
        .btn-container {
            text-align: center;
            margin-top: 30px;
        }
        .btn-container .btn {
            margin: 0 10px;
            min-width: 150px;
        }
        .info-box {
            background: #e8f4fc;
            border: 1px solid #bee5eb;
            border-radius: 8px;
            padding: 15px;
            margin-bottom: 20px;
        }
        .info-box h5 {
            margin: 0 0 10px 0;
            color: #0c5460;
        }
        .info-box p {
            margin: 0;
            color: #0c5460;
            font-size: 14px;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Merit List Generation</p>
    </div>

    <%@ include file="../menuHover.jsp" %>

    <div class="container criteria-container">
        <div class="criteria-form">
            <h2>Merit List Selection Criteria</h2>

            <div class="info-box">
                <h5>Information</h5>
                <p>Select the criteria below to generate the merit list. Only verified forms will be included in the merit list.</p>
            </div>

            <form action="meritList.jsp" method="post" id="meritForm">
                <div class="form-section">
                    <h4>Institute Selection</h4>
                    <div class="form-row">
                        <div class="form-group">
                            <label class="required">College / Institute Type</label>
                            <select name="instituteType" id="instituteType" required onchange="loadInstitutes(this.value)">
                                <option value="">-- Select College --</option>
                                <%
                                    Connection con = null;
                                    PreparedStatement pstmt = null;
                                    ResultSet rs = null;

                                    try {
                                        con = DBConnection.getAdminConnection();
                                        String query = "SELECT institute_type, institute_name FROM institute_type WHERE is_active = 'Yes'";
                                        pstmt = con.prepareStatement(query);
                                        rs = pstmt.executeQuery();

                                        while (rs.next()) {
                                            String type = rs.getString("institute_type");
                                            String name = rs.getString("institute_name");
                                %>
                                            <option value="<%= type %>"><%= name %></option>
                                <%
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
                            </select>
                        </div>
                        <div class="form-group">
                            <label class="required">Institute</label>
                            <select name="instituteCode" id="instituteCode" required onchange="loadStreams(this.value)">
                                <option value="">-- Select Institute --</option>
                            </select>
                        </div>
                    </div>
                </div>

                <div class="form-section">
                    <h4>Course Selection</h4>
                    <div class="form-row">
                        <div class="form-group">
                            <label class="required">Course / Stream</label>
                            <select name="course" id="course" required>
                                <option value="">-- Select Course --</option>
                                <option value="ALL">All Courses</option>
                            </select>
                        </div>
                    </div>
                </div>

                <div class="form-section">
                    <h4>Category Selection</h4>
                    <div class="form-row">
                        <div class="form-group">
                            <label class="required">Category</label>
                            <select name="category" id="category" required>
                                <option value="">-- Select Category --</option>
                                <option value="ALL">All Categories</option>
                                <option value="OPEN">Open / General</option>
                                <option value="SC">SC (Scheduled Caste)</option>
                                <option value="ST">ST (Scheduled Tribe)</option>
                                <option value="OBC">OBC (Other Backward Class)</option>
                                <option value="NT">NT (Nomadic Tribe)</option>
                                <option value="VJ">VJ (Vimukta Jati)</option>
                                <option value="SBC">SBC (Special Backward Class)</option>
                                <option value="EWS">EWS (Economically Weaker Section)</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label>Group C Category</label>
                            <select name="groupC" id="groupC">
                                <option value="">-- Select Group C --</option>
                                <option value="NONE">None</option>
                                <option value="PH">Physically Handicapped</option>
                                <option value="EX">Ex-Serviceman</option>
                                <option value="FF">Freedom Fighter</option>
                                <option value="SPORTS">Sports Quota</option>
                                <option value="CULTURAL">Cultural Quota</option>
                            </select>
                        </div>
                    </div>
                </div>

                <div class="form-section">
                    <h4>Student Type</h4>
                    <div class="form-row">
                        <div class="form-group">
                            <label class="required">Student Type</label>
                            <select name="studentType" id="studentType" required>
                                <option value="ALL">All Students</option>
                                <option value="REGULAR">Regular (First Attempt)</option>
                                <option value="REPEATER">Repeater</option>
                                <option value="CAP">CAP (Centralized Admission Process)</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label>Previous Stream</label>
                            <select name="prevStream" id="prevStream">
                                <option value="ALL">All Streams</option>
                                <option value="ARTS">Arts</option>
                                <option value="COMMERCE">Commerce</option>
                                <option value="SCIENCE">Science</option>
                            </select>
                        </div>
                    </div>
                </div>

                <div class="form-section">
                    <h4>Sort Order</h4>
                    <div class="form-row">
                        <div class="form-group">
                            <label>Sort By</label>
                            <select name="sortBy" id="sortBy">
                                <option value="marks">Marks (Highest First)</option>
                                <option value="name">Name (A-Z)</option>
                                <option value="formno">Form Number</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label>Limit Results</label>
                            <select name="limitResults" id="limitResults">
                                <option value="0">All Results</option>
                                <option value="50">Top 50</option>
                                <option value="100">Top 100</option>
                                <option value="200">Top 200</option>
                                <option value="500">Top 500</option>
                            </select>
                        </div>
                    </div>
                </div>

                <div class="btn-container">
                    <button type="submit" class="btn btn-success">Generate Merit List</button>
                    <button type="reset" class="btn btn-secondary">Reset</button>
                </div>
            </form>
        </div>
    </div>

    <div class="footer">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>

    <script>
        // Load institutes based on institute type selection
        function loadInstitutes(instituteType) {
            var instituteSelect = document.getElementById('instituteCode');
            var courseSelect = document.getElementById('course');

            // Reset dependent dropdowns
            instituteSelect.innerHTML = '<option value="">-- Select Institute --</option>';
            courseSelect.innerHTML = '<option value="">-- Select Course --</option><option value="ALL">All Courses</option>';

            if (!instituteType) return;

            // AJAX call to get institutes
            var xhr = new XMLHttpRequest();
            xhr.open('GET', '../getInstitutes.jsp?instituteType=' + instituteType, true);
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4 && xhr.status === 200) {
                    try {
                        var data = JSON.parse(xhr.responseText);
                        for (var i = 0; i < data.length; i++) {
                            var option = document.createElement('option');
                            option.value = data[i].code;
                            option.text = data[i].name;
                            instituteSelect.appendChild(option);
                        }
                    } catch (e) {
                        console.error('Error parsing institutes:', e);
                    }
                }
            };
            xhr.send();
        }

        // Load streams based on institute selection
        function loadStreams(instituteCode) {
            var courseSelect = document.getElementById('course');
            courseSelect.innerHTML = '<option value="">-- Select Course --</option><option value="ALL">All Courses</option>';

            if (!instituteCode) return;

            // AJAX call to get streams
            var xhr = new XMLHttpRequest();
            xhr.open('GET', '../getStreams.jsp?instituteCode=' + instituteCode, true);
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4 && xhr.status === 200) {
                    try {
                        var data = JSON.parse(xhr.responseText);
                        for (var i = 0; i < data.length; i++) {
                            var option = document.createElement('option');
                            option.value = data[i].code;
                            option.text = data[i].name;
                            courseSelect.appendChild(option);
                        }
                    } catch (e) {
                        console.error('Error parsing streams:', e);
                    }
                }
            };
            xhr.send();
        }

        // Form validation
        document.getElementById('meritForm').onsubmit = function(e) {
            var instituteType = document.getElementById('instituteType').value;
            var instituteCode = document.getElementById('instituteCode').value;
            var course = document.getElementById('course').value;
            var category = document.getElementById('category').value;

            if (!instituteType || !instituteCode || !course || !category) {
                alert('Please fill in all required fields.');
                e.preventDefault();
                return false;
            }
            return true;
        };
    </script>
</body>
</html>
