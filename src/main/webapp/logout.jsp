<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Session ကို အပြီးတိုင် ဖျက်သိမ်းလိုက်ခြင်း
    session.invalidate();

    // Login page ကို ပြန်လွှတ်ခြင်း
    response.sendRedirect("login.jsp");
%>