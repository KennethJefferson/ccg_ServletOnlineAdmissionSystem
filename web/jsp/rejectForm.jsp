<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="business.VerifyForm" %>
<%@ page import="javax.servlet.http.HttpServletRequest" %>
<%@ page import="javax.servlet.http.HttpServletResponse" %>
<%
    // Form Rejection Handler
    // This JSP calls the VerifyForm Java class to reject the student's application form
    // with a reason and send email notification

    // Get user session info
    String userId = (String) session.getAttribute("userId");
    String userRole = (String) session.getAttribute("userRole");

    // Get the application form number from session (set by webFormList.jsp)
    String applicationFormNo = (String) session.getAttribute("applicationFormNo");

    // Get rejection reason from request parameter
    String reason = request.getParameter("reason");

    if (applicationFormNo == null || applicationFormNo.isEmpty()) {
        session.setAttribute("errorMsg", "No form selected for rejection");
        response.sendRedirect("webFormList.jsp");
        return;
    }

    if (reason == null || reason.trim().isEmpty()) {
        session.setAttribute("errorMsg", "Please provide a reason for rejection");
        response.sendRedirect("webFormList.jsp");
        return;
    }

    try {
        // Call the static reject method from VerifyForm class
        int result = VerifyForm.reject(request, response);

        if (result == 1) {
            // Rejection successful
            session.setAttribute("reject", "rejected");
        } else {
            // Rejection failed
            session.setAttribute("errorMsg", "Rejection failed. Please try again.");
        }

    } catch (Exception e) {
        e.printStackTrace();
        session.setAttribute("errorMsg", "Error during rejection: " + e.getMessage());
    }

    // Redirect back to the form search page
    response.sendRedirect("webFormList.jsp");
%>
