<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="business.VerifyForm" %>
<%@ page import="javax.servlet.http.HttpServletRequest" %>
<%@ page import="javax.servlet.http.HttpServletResponse" %>
<%
    // Form Verification Handler
    // This JSP calls the VerifyForm Java class to verify the student's application form
    // and send email notification

    // Get user session info
    String userId = (String) session.getAttribute("userId");
    String userRole = (String) session.getAttribute("userRole");

    // Get the application form number from session (set by webFormList.jsp)
    String applicationFormNo = (String) session.getAttribute("applicationFormNo");

    if (applicationFormNo == null || applicationFormNo.isEmpty()) {
        session.setAttribute("errorMsg", "No form selected for verification");
        response.sendRedirect("webFormList.jsp");
        return;
    }

    try {
        // Call the static verify method from VerifyForm class
        int result = VerifyForm.verify(request, response);

        if (result == 1) {
            // Verification successful
            session.setAttribute("verify", "verified");
        } else if (result == 0) {
            // Form already verified
            session.setAttribute("verify", "already_verified");
        } else {
            // Verification failed
            session.setAttribute("errorMsg", "Verification failed. Please try again.");
        }

    } catch (Exception e) {
        e.printStackTrace();
        session.setAttribute("errorMsg", "Error during verification: " + e.getMessage());
    }

    // Redirect back to the form search page
    response.sendRedirect("webFormList.jsp");
%>
