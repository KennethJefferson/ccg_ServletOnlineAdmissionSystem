<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="databasefile.DBConnection" %>
<%
    // Merit List Report Generation and Display
    // Dynamically generates merit list based on selected criteria

    String userId = (String) session.getAttribute("userId");
    String userRole = (String) session.getAttribute("userRole");

    // Check if user has permission (admin or user role)
    if (!"admin".equals(userRole) && !"user".equals(userRole)) {
        response.sendRedirect("../login.jsp?error=unauthorized");
        return;
    }

    // Get criteria from request parameters
    String instituteType = request.getParameter("instituteType");
    String instituteCode = request.getParameter("instituteCode");
    String course = request.getParameter("course");
    String category = request.getParameter("category");
    String groupC = request.getParameter("groupC");
    String studentType = request.getParameter("studentType");
    String prevStream = request.getParameter("prevStream");
    String sortBy = request.getParameter("sortBy");
    String limitResults = request.getParameter("limitResults");

    // Validate required parameters
    if (instituteCode == null || instituteCode.isEmpty() || course == null || course.isEmpty()) {
        response.sendRedirect("meritListCriteria.jsp?error=missing_params");
        return;
    }

    // Build dynamic query based on criteria
    StringBuilder queryBuilder = new StringBuilder();
    queryBuilder.append("SELECT af.form_no, af.marksheet_no, af.course_name, ");
    queryBuilder.append("sr.first_name, sr.last_name, sr.middle_name, ");
    queryBuilder.append("ed.hsc_marks_obtained, ed.hsc_marks_outof, ed.hsc_percentage, ");
    queryBuilder.append("ed.ssc_marks_obtained, ed.ssc_marks_outof, ed.ssc_percentage, ");
    queryBuilder.append("ed.category_group, ed.sub_category, ed.hsc_stream, ");
    queryBuilder.append("ed.maths_marks, ed.science_marks, ed.english_marks, ");
    // Calculate converted marks (to 650)
    queryBuilder.append("CASE WHEN ed.hsc_marks_outof > 0 THEN ");
    queryBuilder.append("ROUND((CAST(ed.hsc_marks_obtained AS DECIMAL) * 650) / ed.hsc_marks_outof, 2) ");
    queryBuilder.append("ELSE 0 END AS converted_marks ");
    queryBuilder.append("FROM app_frm af ");
    queryBuilder.append("JOIN std_registration sr ON af.marksheet_no = sr.marksheet_no ");
    queryBuilder.append("JOIN edu_detail ed ON af.marksheet_no = ed.marksheet_no ");
    queryBuilder.append("WHERE af.verified = 'Verified' ");
    queryBuilder.append("AND af.institute_code = ? ");

    // Add course filter if not ALL
    if (!"ALL".equals(course)) {
        queryBuilder.append("AND af.course_name = ? ");
    }

    // Add category filter based on selection
    if (!"ALL".equals(category)) {
        if ("OPEN".equals(category) || "SC".equals(category) || "ST".equals(category) ||
            "OBC".equals(category) || "NT".equals(category) || "VJ".equals(category) ||
            "SBC".equals(category) || "EWS".equals(category)) {
            queryBuilder.append("AND ed.category_group = ? ");
        }
    }

    // Add Group C filter
    if (groupC != null && !groupC.isEmpty() && !"NONE".equals(groupC)) {
        queryBuilder.append("AND ed.sub_category = ? ");
    }

    // Add student type filter
    if ("REGULAR".equals(studentType)) {
        queryBuilder.append("AND ed.hsc_first_attempt = 'Y' ");
    } else if ("REPEATER".equals(studentType)) {
        queryBuilder.append("AND ed.hsc_first_attempt = 'N' ");
    }

    // Add previous stream filter
    if (prevStream != null && !"ALL".equals(prevStream)) {
        queryBuilder.append("AND ed.hsc_stream = ? ");
    }

    // Add GROUP BY for aggregation
    queryBuilder.append("GROUP BY af.form_no, af.marksheet_no, af.course_name, ");
    queryBuilder.append("sr.first_name, sr.last_name, sr.middle_name, ");
    queryBuilder.append("ed.hsc_marks_obtained, ed.hsc_marks_outof, ed.hsc_percentage, ");
    queryBuilder.append("ed.ssc_marks_obtained, ed.ssc_marks_outof, ed.ssc_percentage, ");
    queryBuilder.append("ed.category_group, ed.sub_category, ed.hsc_stream, ");
    queryBuilder.append("ed.maths_marks, ed.science_marks, ed.english_marks ");

    // Add ORDER BY clause
    if ("name".equals(sortBy)) {
        queryBuilder.append("ORDER BY sr.last_name, sr.first_name ");
    } else if ("formno".equals(sortBy)) {
        queryBuilder.append("ORDER BY af.form_no ");
    } else {
        // Default: sort by marks
        queryBuilder.append("ORDER BY converted_marks DESC ");
    }

    // Add LIMIT if specified
    int limit = 0;
    try {
        if (limitResults != null && !limitResults.isEmpty()) {
            limit = Integer.parseInt(limitResults);
        }
    } catch (NumberFormatException e) {
        // Ignore
    }
    if (limit > 0) {
        queryBuilder.append("LIMIT ").append(limit);
    }

    String query = queryBuilder.toString();

    // Get institute name for display
    String instituteName = "";
    Connection adminCon = null;
    try {
        adminCon = DBConnection.getAdminConnection();
        PreparedStatement pstmt = adminCon.prepareStatement(
            "SELECT institute_name FROM institute_master WHERE institute_code = ?");
        pstmt.setString(1, instituteCode);
        ResultSet rs = pstmt.executeQuery();
        if (rs.next()) {
            instituteName = rs.getString("institute_name");
        }
        rs.close();
        pstmt.close();
    } catch (SQLException e) {
        e.printStackTrace();
    } finally {
        if (adminCon != null) {
            try { adminCon.close(); } catch (SQLException e) {}
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Merit List - Online Admission System</title>
    <link rel="stylesheet" href="../css/style.css">
    <style>
        @media print {
            .no-print { display: none !important; }
            .header { background: #333 !important; -webkit-print-color-adjust: exact; }
            body { background: white; font-size: 10pt; }
            .merit-table { font-size: 9pt; }
            .footer { display: none; }
        }
        .merit-header {
            background: white;
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-bottom: 20px;
        }
        .merit-header h2 {
            margin: 0 0 15px 0;
            color: #2c3e50;
        }
        .criteria-summary {
            display: flex;
            flex-wrap: wrap;
            gap: 15px;
            background: #f8f9fa;
            padding: 15px;
            border-radius: 4px;
            margin-bottom: 15px;
        }
        .criteria-item {
            display: inline-flex;
            align-items: center;
            gap: 5px;
        }
        .criteria-item strong {
            color: #666;
        }
        .criteria-item span {
            background: #3498db;
            color: white;
            padding: 3px 10px;
            border-radius: 20px;
            font-size: 12px;
        }
        .merit-table {
            width: 100%;
            border-collapse: collapse;
            background: white;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .merit-table th, .merit-table td {
            padding: 12px 10px;
            text-align: left;
            border-bottom: 1px solid #ddd;
        }
        .merit-table th {
            background: #2c3e50;
            color: white;
            font-weight: 600;
            position: sticky;
            top: 0;
        }
        .merit-table tr:hover {
            background: #f5f5f5;
        }
        .merit-table tr:nth-child(even) {
            background: #fafafa;
        }
        .merit-rank {
            width: 60px;
            text-align: center;
            font-weight: bold;
            color: #3498db;
        }
        .converted-marks {
            font-weight: bold;
            color: #27ae60;
        }
        .actual-marks {
            color: #666;
            font-size: 12px;
        }
        .btn-toolbar {
            margin-bottom: 15px;
            text-align: right;
        }
        .btn-toolbar .btn {
            margin-left: 10px;
        }
        .no-data {
            text-align: center;
            padding: 50px;
            background: white;
            border-radius: 8px;
            color: #666;
        }
        .no-data h3 {
            color: #e74c3c;
        }
        .total-count {
            background: #27ae60;
            color: white;
            padding: 10px 20px;
            border-radius: 4px;
            display: inline-block;
            margin-bottom: 15px;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Merit List Report</p>
    </div>

    <div class="no-print">
        <%@ include file="../menuHover.jsp" %>
    </div>

    <div class="container" style="max-width: 1400px;">
        <div class="merit-header">
            <h2>Merit List - <%= instituteName %></h2>

            <div class="criteria-summary">
                <div class="criteria-item">
                    <strong>Institute:</strong>
                    <span><%= instituteName %></span>
                </div>
                <div class="criteria-item">
                    <strong>Course:</strong>
                    <span><%= "ALL".equals(course) ? "All Courses" : course %></span>
                </div>
                <div class="criteria-item">
                    <strong>Category:</strong>
                    <span><%= "ALL".equals(category) ? "All Categories" : category %></span>
                </div>
                <% if (groupC != null && !groupC.isEmpty() && !"NONE".equals(groupC)) { %>
                <div class="criteria-item">
                    <strong>Group C:</strong>
                    <span><%= groupC %></span>
                </div>
                <% } %>
                <div class="criteria-item">
                    <strong>Student Type:</strong>
                    <span><%= studentType != null ? studentType : "All" %></span>
                </div>
                <div class="criteria-item">
                    <strong>Generated:</strong>
                    <span><%= new java.text.SimpleDateFormat("dd-MMM-yyyy HH:mm").format(new java.util.Date()) %></span>
                </div>
            </div>

            <div class="btn-toolbar no-print">
                <a href="meritListCriteria.jsp" class="btn btn-secondary">Back to Criteria</a>
                <button onclick="window.print();" class="btn btn-primary">Print Report</button>
                <button onclick="exportToCSV();" class="btn btn-success">Export to CSV</button>
            </div>
        </div>

        <%
            Connection con = null;
            PreparedStatement pstmt = null;
            ResultSet rs = null;
            int rank = 0;
            int totalRecords = 0;

            try {
                con = DBConnection.getOnlineAdmConnection();
                pstmt = con.prepareStatement(query);

                int paramIndex = 1;
                pstmt.setString(paramIndex++, instituteCode);

                if (!"ALL".equals(course)) {
                    pstmt.setString(paramIndex++, course);
                }

                if (!"ALL".equals(category)) {
                    if ("OPEN".equals(category) || "SC".equals(category) || "ST".equals(category) ||
                        "OBC".equals(category) || "NT".equals(category) || "VJ".equals(category) ||
                        "SBC".equals(category) || "EWS".equals(category)) {
                        pstmt.setString(paramIndex++, category);
                    }
                }

                if (groupC != null && !groupC.isEmpty() && !"NONE".equals(groupC)) {
                    pstmt.setString(paramIndex++, groupC);
                }

                if (prevStream != null && !"ALL".equals(prevStream)) {
                    pstmt.setString(paramIndex++, prevStream);
                }

                rs = pstmt.executeQuery();

                // Check if we have results
                if (!rs.isBeforeFirst()) {
        %>
                    <div class="no-data">
                        <h3>No Records Found</h3>
                        <p>No verified application forms match the selected criteria.</p>
                        <a href="meritListCriteria.jsp" class="btn btn-primary" style="margin-top: 20px;">Try Different Criteria</a>
                    </div>
        <%
                } else {
        %>
                    <table class="merit-table" id="meritTable">
                        <thead>
                            <tr>
                                <th class="merit-rank">Rank</th>
                                <th>Form No</th>
                                <th>Student Name</th>
                                <th>HSC Marks</th>
                                <th>Converted (650)</th>
                                <th>SSC Marks</th>
                                <th>Category</th>
                                <th>Stream</th>
                                <th>Course</th>
                            </tr>
                        </thead>
                        <tbody>
        <%
                    while (rs.next()) {
                        rank++;
                        totalRecords++;

                        String formNo = rs.getString("form_no");
                        String firstName = rs.getString("first_name");
                        String lastName = rs.getString("last_name");
                        String middleName = rs.getString("middle_name");
                        String fullName = firstName + " " +
                                         (middleName != null ? middleName + " " : "") +
                                         lastName;

                        int hscObtained = rs.getInt("hsc_marks_obtained");
                        int hscOutOf = rs.getInt("hsc_marks_outof");
                        double hscPercentage = rs.getDouble("hsc_percentage");

                        int sscObtained = rs.getInt("ssc_marks_obtained");
                        int sscOutOf = rs.getInt("ssc_marks_outof");

                        double convertedMarks = rs.getDouble("converted_marks");
                        String categoryGrp = rs.getString("category_group");
                        String hscStream = rs.getString("hsc_stream");
                        String courseName = rs.getString("course_name");
        %>
                            <tr>
                                <td class="merit-rank"><%= rank %></td>
                                <td><%= formNo %></td>
                                <td><%= fullName %></td>
                                <td>
                                    <span><%= hscObtained %>/<%= hscOutOf %></span>
                                    <div class="actual-marks">(<%= String.format("%.2f", hscPercentage) %>%)</div>
                                </td>
                                <td class="converted-marks"><%= String.format("%.2f", convertedMarks) %></td>
                                <td><%= sscObtained %>/<%= sscOutOf %></td>
                                <td><%= categoryGrp != null ? categoryGrp : "-" %></td>
                                <td><%= hscStream != null ? hscStream : "-" %></td>
                                <td><%= courseName != null ? courseName : "-" %></td>
                            </tr>
        <%
                    }
        %>
                        </tbody>
                    </table>

                    <div class="total-count">
                        Total Records: <%= totalRecords %>
                    </div>
        <%
                }
            } catch (SQLException e) {
        %>
                <div class="alert alert-error">
                    Error generating merit list: <%= e.getMessage() %>
                </div>
        <%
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
    </div>

    <div class="footer no-print">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>

    <script>
        function exportToCSV() {
            var table = document.getElementById('meritTable');
            if (!table) {
                alert('No data to export');
                return;
            }

            var csv = [];
            var rows = table.querySelectorAll('tr');

            for (var i = 0; i < rows.length; i++) {
                var row = [], cols = rows[i].querySelectorAll('td, th');

                for (var j = 0; j < cols.length; j++) {
                    // Clean the text content
                    var text = cols[j].innerText.replace(/"/g, '""');
                    row.push('"' + text + '"');
                }
                csv.push(row.join(','));
            }

            // Create download link
            var csvContent = csv.join('\n');
            var blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
            var link = document.createElement('a');
            var url = URL.createObjectURL(blob);
            link.setAttribute('href', url);
            link.setAttribute('download', 'merit_list_<%= new java.text.SimpleDateFormat("yyyyMMdd_HHmmss").format(new java.util.Date()) %>.csv');
            link.style.visibility = 'hidden';
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
        }
    </script>
</body>
</html>
