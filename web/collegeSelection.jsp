<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="databasefile.DBConnection" %>
<%
    // Check if user is logged in
    String userId = (String) session.getAttribute("userId");
    if (userId == null || userId.isEmpty()) {
        response.sendRedirect("login.jsp");
        return;
    }

    String userName = (String) session.getAttribute("userName");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Select College - Online Admission System</title>
    <link rel="stylesheet" href="css/style.css">
    <script>
        // AJAX function for cascading dropdown
        function chg() {
            var r1 = 1;
            var collegeDropdown = document.getElementById("collegeType");
            var value = collegeDropdown.value;

            if (value === "" || value === "0") {
                document.getElementById("instituteDropdown").innerHTML =
                    '<option value="">-- First Select College --</option>';
                return;
            }

            // Create XMLHttpRequest object
            var xhttp = new XMLHttpRequest();

            // Define callback function for when response is ready
            xhttp.onreadystatechange = function() {
                // readyState 4 = Request finished and response is ready
                // status 200 = OK
                if (this.readyState == 4 && this.status == 200) {
                    document.getElementById("instituteDropdown").innerHTML = this.responseText;
                }
            };

            // Open connection and send request
            // POST method, getInstitutes.jsp endpoint, async = true
            xhttp.open("POST", "getInstitutes.jsp?collegeType=" + value + "&r1=" + r1, true);
            xhttp.setRequestHeader("Content-type", "application/x-www-form-urlencoded");
            xhttp.send();
        }

        // Validate selection before proceeding
        function validateSelection() {
            var institute = document.getElementById("instituteDropdown").value;
            if (institute === "" || institute === "0") {
                alert("Please select an institute to proceed.");
                return false;
            }
            return true;
        }
    </script>
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>College and Institute Selection</p>
    </div>

    <div class="container">
        <div class="form-container" style="max-width: 700px;">
            <h2>Select College and Institute</h2>

            <div class="alert alert-info">
                Welcome, <strong><%= userName != null ? userName : userId %></strong>!
                Please select the college and institute where you wish to apply for admission.
            </div>

            <form action="agreement.jsp" method="post" onsubmit="return validateSelection()">
                <div class="cascading-dropdown">
                    <div class="form-group">
                        <label class="required">Select College</label>
                        <select name="collegeType" id="collegeType" onchange="chg()" required>
                            <option value="">-- Select College --</option>
                            <%
                                // Get admin database connection
                                Connection con = null;
                                PreparedStatement pstmt = null;
                                ResultSet rs = null;

                                try {
                                    con = DBConnection.getAdminConnection();
                                    String query = "SELECT institute_type, institute_name FROM institute_type WHERE is_active = 'Yes' ORDER BY institute_name";
                                    pstmt = con.prepareStatement(query);
                                    rs = pstmt.executeQuery();

                                    while (rs.next()) {
                                        String instType = rs.getString("institute_type");
                                        String instName = rs.getString("institute_name");
                            %>
                                        <option value="<%= instType %>"><%= instName %></option>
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
                        <label class="required">Select Institute</label>
                        <select name="instituteCode" id="instituteDropdown" required>
                            <option value="">-- First Select College --</option>
                        </select>
                    </div>
                </div>

                <div class="form-group text-center mt-20">
                    <button type="submit" class="btn btn-primary">Proceed</button>
                    <a href="logout.jsp" class="btn btn-secondary">Logout</a>
                </div>
            </form>
        </div>
    </div>

    <div class="footer">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>
</body>
</html>
