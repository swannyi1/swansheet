<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.swansheet.repository.*" %>
<%
    String idParam = request.getParameter("id");
    
    if (idParam != null && !idParam.trim().isEmpty()) {
        try {
            int sheetId = Integer.parseInt(idParam);
            SheetRepository repo = new SheetRepository();
            repo.deleteSheet(sheetId);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
    
    // Role ကို စစ်ပြီး ပြန်ပို့မည့် စာမျက်နှာကို ရွေးမည်
    String userRole = (String) session.getAttribute("role");
    
    // 🌟 Database ထဲက "Admin" (Capitalized) နှင့် ကိုက်ညီအောင် ပြင်ပေးထားပါသည် 🌟
    if (userRole != null && userRole.equals("Admin")) {
        response.sendRedirect("admin/manage_sheets.jsp");
    } else {
        response.sendRedirect("my_sheets.jsp");
    }
%>