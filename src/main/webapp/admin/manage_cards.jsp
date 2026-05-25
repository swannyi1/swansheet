<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.swansheet.repository.CardRepository" %>
<%
    // (၁) Admin Check
    String userRole = (String) session.getAttribute("role");
    if (userRole == null || !userRole.equalsIgnoreCase("ADMIN")) {
        response.sendRedirect("../login.jsp");
        return;
    }

    CardRepository cardRepo = new CardRepository();
    String sheetIdStr = request.getParameter("sheetId");
    
    if (sheetIdStr == null || sheetIdStr.isEmpty()) { 
        response.sendRedirect("manage_sheets.jsp"); 
        return; 
    }
    
    int sheetId = Integer.parseInt(sheetIdStr);
    String msg = "";

    // (၂) 🌟 Save နှိပ်လိုက်လျှင် Update/Insert လုပ်မည့် Logic 🌟
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String newContent = request.getParameter("contentMarkdown");
        
        boolean updated = cardRepo.updateCard(sheetId, newContent);
        
        if(!updated) {
            updated = cardRepo.saveCard(sheetId, newContent);
        }
        
        if(updated) {
            msg = "success";
        }
    }

    // (၃) Database မှ Data အစစ်ကို ဆွဲထုတ်ခြင်း
    String content = cardRepo.getCardBySheetId(sheetId);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Edit Shortcuts | Swan Admin</title>
    <!-- SimpleMDE CSS -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/simplemde/latest/simplemde.min.css">
    <script src="https://cdn.jsdelivr.net/simplemde/latest/simplemde.min.js"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;800&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    
    <style>
        body { font-family: 'Plus Jakarta Sans', sans-serif; background: #f4f9fd; padding: 40px; margin: 0; }
        .editor-container { background: white; padding: 35px; border-radius: 24px; max-width: 950px; margin: auto; box-shadow: 0 15px 40px rgba(0,0,0,0.05); }
        .header-box { display: flex; justify-content: space-between; align-items: center; margin-bottom: 30px; }
        .btn-save { background: #1e3a8a; color: white; padding: 14px 40px; border:none; border-radius:12px; cursor:pointer; font-weight:700; font-size: 16px; transition: 0.3s; }
        .btn-save:hover { background: #0369a1; transform: translateY(-2px); }
        .btn-back { text-decoration: none; color: #64748b; font-weight: 700; }
    </style>
</head>
<body>
    <div class="editor-container">
        <div class="header-box">
            <h2 style="margin: 0; color: #1e3a8a;">📝 Edit Markdown Content</h2>
            <a href="manage_sheets.jsp" class="btn-back">← Back to Sheets</a>
        </div>

        <% if("success".equals(msg)) { %>
            <div class="alert alert-success alert-dismissible fade show" role="alert" style="border-radius: 12px;">
                <strong><i class="fas fa-check-circle"></i> Success!</strong> Content updated in database.
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        <% } %>
        
        <p style="color: #64748b; margin-bottom: 25px;">Editing Content for Sheet ID: <b>#<%= sheetId %></b></p>
        
        <form action="" method="POST">
            <input type="hidden" name="sheetId" value="<%= sheetId %>">
            <!-- 🌟 trim() သုံးပြီး extra spaces များ ဖယ်ထုတ်ထားပါသည် 🌟 -->
            <textarea id="mde" name="contentMarkdown"><%= (content != null) ? content.trim() : "" %></textarea>
            <br>
            <div style="display: flex; align-items: center; gap: 20px;">
                <button type="submit" class="btn-save">
                    <i class="fas fa-save"></i> Save Changes
                </button>
                <a href="manage_sheets.jsp" style="color: #ef4444; text-decoration: none; font-weight: 700;">Discard Changes</a>
            </div>
        </form>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // 🌟 Editor Cache ပြဿနာကို ရှင်းရန် Logic 🌟
        var simplemde = new SimpleMDE({ 
            element: document.getElementById("mde"), 
            spellChecker: false,
            // (၁) Autosave ကို လုံးဝ ပိတ်လိုက်ပါ
            autosave: {
                enabled: false 
            },
            // (၂) Unique ID အသစ် အမြဲပေးခြင်းဖြင့် Cache ဟောင်း မယူစေရန် လုပ်သည်
            uniqueId: "editor_sheet_" + <%= sheetId %> + "_" + Math.random(),
            placeholder: "Enter markdown table or content here..."
        });

        // (၃) 🌟 Browser မှာ အမှတ်မှားနေတဲ့ စာဟောင်းတွေကို အတင်းဖျက်ခိုင်းခြင်း 🌟
        window.onload = function() {
            // SimpleMDE က သိမ်းထားတတ်တဲ့ localStorage key တွေကို ရှင်းပစ်ပါမယ်
            for (var key in localStorage) {
                if (key.startsWith("smde_")) {
                    localStorage.removeItem(key);
                }
            }
        };
    </script>
</body>
</html>