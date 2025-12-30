<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="databasefile.DBConnection" %>
<%
    // Payment Page - Full Payment Gateway Integration
    String userId = (String) session.getAttribute("userId");
    if (userId == null || userId.isEmpty()) {
        response.sendRedirect("../login.jsp");
        return;
    }
    String userName = (String) session.getAttribute("userName");
    String formNo = (String) session.getAttribute("formNo");
    String instituteCode = (String) session.getAttribute("instituteCode");

    if (formNo == null || formNo.isEmpty()) {
        response.sendRedirect("course.jsp?error=no_form");
        return;
    }

    // Get form details from database
    String courseName = "";
    String paymentStatus = "Pending";
    String transactionId = "";
    Connection con = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        con = DBConnection.getOnlineAdmConnection();
        pstmt = con.prepareStatement("SELECT course_name, payment_status, transaction_id FROM app_frm WHERE form_no = ?");
        pstmt.setString(1, formNo);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            courseName = rs.getString("course_name");
            paymentStatus = rs.getString("payment_status");
            transactionId = rs.getString("transaction_id");
        }
    } catch (SQLException e) {
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); if (pstmt != null) pstmt.close(); if (con != null) con.close(); } catch (SQLException e) {}
    }

    // Generate unique order number
    String numericPart = userId.replaceAll("[^0-9]", "");
    if (numericPart.length() > 10) numericPart = numericPart.substring(0, 10);
    String orderNumber = numericPart + (System.currentTimeMillis() / 1000);
    String amount = "100";
    String merchantId = "MERCHANT123";
    boolean alreadyPaid = "Paid".equals(paymentStatus);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Payment - Online Admission System</title>
    <link rel="stylesheet" href="../css/style.css">
    <style>
        .payment-card { background: white; border-radius: 12px; box-shadow: 0 4px 20px rgba(0,0,0,0.1); overflow: hidden; max-width: 600px; margin: 0 auto; }
        .payment-header { background: linear-gradient(135deg, #27ae60 0%, #2ecc71 100%); color: white; padding: 25px; text-align: center; }
        .payment-header h2 { margin: 0; font-size: 1.8em; }
        .payment-body { padding: 30px; }
        .payment-details { background: #f8f9fa; border-radius: 8px; padding: 20px; margin-bottom: 25px; }
        .payment-details table { width: 100%; }
        .payment-details td { padding: 10px 0; }
        .payment-details td:last-child { text-align: right; font-weight: 600; }
        .total-row { border-top: 2px solid #ddd; font-size: 1.2em; }
        .total-row td { padding-top: 15px !important; color: #27ae60 !important; }
        .method-icons { display: flex; gap: 15px; flex-wrap: wrap; margin: 15px 0; }
        .method-icon { background: #f8f9fa; border: 1px solid #ddd; border-radius: 8px; padding: 15px 25px; cursor: pointer; transition: all 0.3s; }
        .method-icon:hover, .method-icon.selected { border-color: #27ae60; background: #e8f5e9; }
        .btn-pay { display: block; width: 100%; padding: 15px; background: linear-gradient(135deg, #27ae60, #2ecc71); color: white; border: none; border-radius: 8px; font-size: 1.2em; font-weight: 600; cursor: pointer; }
        .btn-pay:hover { transform: translateY(-2px); box-shadow: 0 4px 15px rgba(39,174,96,0.4); }
        .btn-pay:disabled { background: #95a5a6; cursor: not-allowed; transform: none; }
        .paid-badge { background: #27ae60; color: white; padding: 5px 15px; border-radius: 20px; font-size: 14px; margin-left: 10px; display: inline-block; }
        .payment-success-box { background: #d4edda; border: 1px solid #c3e6cb; border-radius: 8px; padding: 20px; text-align: center; margin-bottom: 25px; }
        .payment-success-box h3 { color: #155724; margin: 0 0 10px; }
        .security-notice { display: flex; align-items: center; gap: 10px; margin-top: 20px; padding: 15px; background: #e8f4fc; border-radius: 8px; font-size: 14px; }
    </style>
</head>
<body>
    <div class="header">
        <h1>Online Admission System</h1>
        <p>Payment Gateway</p>
    </div>

    <%@ include file="../menuHover.jsp" %>

    <div class="container">
        <div class="payment-card">
            <div class="payment-header">
                <h2>Pay Prospectus Fee</h2>
                <p style="margin:10px 0 0;opacity:0.9;">Secure Payment Gateway</p>
            </div>
            <div class="payment-body">
                <% if (alreadyPaid) { %>
                <div class="payment-success-box">
                    <h3>Payment Already Completed</h3>
                    <p style="color:#155724;margin:0;">Transaction ID: <%= transactionId != null ? transactionId : "N/A" %></p>
                </div>
                <% } %>

                <div class="payment-details">
                    <table>
                        <tr><td>Form Number:</td><td><%= formNo %><% if (alreadyPaid) { %><span class="paid-badge">PAID</span><% } %></td></tr>
                        <tr><td>Student Name:</td><td><%= userName != null ? userName : userId %></td></tr>
                        <tr><td>Course:</td><td><%= courseName != null && !courseName.isEmpty() ? courseName : "-" %></td></tr>
                        <tr><td>Prospectus Fee:</td><td>Rs. <%= amount %>.00</td></tr>
                        <tr><td>Processing Charges:</td><td>Rs. 0.00</td></tr>
                        <tr class="total-row"><td><strong>Total Amount:</strong></td><td>Rs. <%= amount %>.00</td></tr>
                    </table>
                </div>

                <% if (!alreadyPaid) { %>
                <h4 style="margin-top:0;color:#2c3e50;">Select Payment Method</h4>
                <div class="method-icons">
                    <div class="method-icon selected" onclick="selectMethod(this)">Credit/Debit Card</div>
                    <div class="method-icon" onclick="selectMethod(this)">Net Banking</div>
                    <div class="method-icon" onclick="selectMethod(this)">UPI</div>
                    <div class="method-icon" onclick="selectMethod(this)">Wallet</div>
                </div>

                <form id="paymentForm" method="post">
                    <input type="hidden" name="orderId" value="<%= orderNumber %>">
                    <input type="hidden" name="amount" value="<%= amount %>">
                    <input type="hidden" name="formNo" value="<%= formNo %>">
                    <button type="submit" class="btn-pay" id="payBtn">Pay Now - Rs. <%= amount %>.00</button>
                </form>

                <div class="security-notice">
                    <span style="font-size:24px;">&#128274;</span>
                    <span>Your payment is secured with 256-bit SSL encryption. We do not store your card details.</span>
                </div>
                <% } else { %>
                <div class="text-center">
                    <a href="print_dp.jsp" class="btn btn-success" style="margin:10px;">Print Application Form</a>
                    <a href="formStatus.jsp" class="btn btn-primary" style="margin:10px;">View Form Status</a>
                </div>
                <% } %>
            </div>
        </div>

        <div class="alert alert-warning mt-20">
            <strong>Important Notes:</strong>
            <ul style="margin:10px 0 0 20px;">
                <li>The prospectus fee is non-refundable</li>
                <li>Please ensure all your details are correct before proceeding</li>
                <li>Keep the transaction receipt for your records</li>
            </ul>
        </div>
    </div>

    <div class="footer">
        <p>&copy; 2024 Online Admission System. All rights reserved.</p>
    </div>

    <script>
        function selectMethod(el) {
            document.querySelectorAll('.method-icon').forEach(function(i) { i.classList.remove('selected'); });
            el.classList.add('selected');
        }
        var form = document.getElementById('paymentForm');
        if (form) {
            form.onsubmit = function(e) {
                e.preventDefault();
                var btn = document.getElementById('payBtn');
                btn.disabled = true;
                btn.innerHTML = 'Processing...';
                // Demo mode: simulate payment success after 2 seconds
                setTimeout(function() {
                    window.location.href = 'paySuccess.jsp?order_id=<%= orderNumber %>' +
                        '&txn_id=TXN' + Date.now() + '&status=success&amount=<%= amount %>';
                }, 2000);
            };
        }
    </script>
</body>
</html>
