<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.swansheet.repository.*, com.swansheet.model.*, java.util.List" %>
<%
    // Admin Check
    String userRole = (String) session.getAttribute("role");
    if (userRole == null || !userRole.equalsIgnoreCase("Admin")) {
        response.sendRedirect("../login.jsp");
        return;
    }

    int sheetId = 0;
    try { 
        sheetId = Integer.parseInt(request.getParameter("id")); 
    } catch (Exception e) { 
        response.sendRedirect("manage_sheets.jsp"); 
        return; 
    }

    SheetRepository sheetRepo = new SheetRepository();
    CardRepository cardRepo = new CardRepository();
    CategoryRepository catRepo = new CategoryRepository();

    Sheet currentSheet = sheetRepo.getSheetById(sheetId);
    if (currentSheet == null) {
        response.sendRedirect("manage_sheets.jsp");
        return;
    }

    // 🌟 Update လုပ်မည့် အပိုင်း 🌟
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String newTitle = request.getParameter("title");
        int newCatId = 1;
        try { newCatId = Integer.parseInt(request.getParameter("categoryId")); } catch (Exception e) {}
        String newDescription = request.getParameter("description");
        String newContent = request.getParameter("content");

        boolean isUpdated = sheetRepo.updateUserSheet(sheetId, currentSheet.getUserId(), newTitle, newCatId, newDescription);
        if (isUpdated) {
            cardRepo.updateCard(sheetId, newContent); 
            response.sendRedirect("manage_sheets.jsp?status=success");
        } else {
            response.sendRedirect("manage_sheets.jsp?status=error");
        }
        return;
    }

    String currentMarkdown = cardRepo.getCardBySheetId(sheetId); 
    List<Category> categories = catRepo.getAllCategories();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Sheet | SwanSheet Admin</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <link href="https://api.fontshare.com/v2/css?f[]=clash-display@200,300,400,500,600,700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:opsz,wght@9..40,300;9..40,400;9..40,500;9..40,600&display=swap" rel="stylesheet">

    <style>
        *, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box; }

        :root {
            --white:         #ffffff;
            --bg:            #f7f8fc;
            --border:        rgba(99, 120, 255, 0.12);
            --blue-deep:     #1e3a8a;
            --admin-red:     #dc2626;
            --text-1:        #0f172a;
            --text-3:        #64748b;
            --radius-lg:     24px;
            --radius-xl:     32px;
        }

        body {
            background: var(--bg);
            color: var(--text-1);
            font-family: 'DM Sans', sans-serif;
            padding: 60px 20px;
            min-height: 100vh;
        }

        /* ─── MESH BACKGROUND ─── */
        .mesh-bg { position: fixed; inset: 0; z-index: -2; background: radial-gradient(circle at 10% 10%, #dbeafe 0%, transparent 40%), radial-gradient(circle at 90% 90%, #fee2e2 0%, transparent 40%), #f7f8fc; }

        .container {
            max-width: 900px;
            margin: auto;
            background: rgba(255, 255, 255, 0.8);
            backdrop-filter: blur(20px);
            padding: 50px;
            border-radius: var(--radius-xl);
            border: 1px solid var(--border);
            box-shadow: 0 25px 50px rgba(0,0,0,0.03);
            animation: fade-up 0.6s ease both;
        }

        .back-nav { margin-bottom: 30px; }
        .back-nav a { text-decoration: none; color: var(--text-3); font-weight: 700; display: inline-flex; align-items: center; gap: 8px; transition: 0.3s; font-size: 0.9rem; }
        .back-nav a:hover { color: var(--admin-red); transform: translateX(-5px); }

        h2 { font-family: 'Clash Display', sans-serif; font-weight: 800; font-size: 2rem; color: var(--text-1); margin-bottom: 40px; display: flex; align-items: center; gap: 15px; }
        h2 i { color: var(--admin-red); }

        /* ─── FORM ELEMENTS ─── */
        .form-group { margin-bottom: 25px; }
        label { font-family: 'Clash Display', sans-serif; font-weight: 700; color: var(--text-1); display: block; margin-bottom: 10px; font-size: 0.95rem; }
        
        input[type="text"], select, textarea {
            width: 100%; padding: 16px 20px; border-radius: 18px; border: 2px solid var(--border);
            background: #f8fafc; font-family: inherit; font-size: 1rem; font-weight: 500;
            transition: 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275); outline: none;
        }
        input:focus, select:focus, textarea:focus { border-color: var(--admin-red); background: white; transform: translateY(-2px); box-shadow: 0 10px 20px rgba(0,0,0,0.02); }
        
        textarea { height: 350px; resize: vertical; line-height: 1.6; font-family: 'Courier New', Courier, monospace; }

        /* ─── BUTTONS ─── */
        .btn-group { display: flex; gap: 20px; margin-top: 40px; }
        .btn-save {
            flex: 1; padding: 18px; border-radius: 18px; border: none; cursor: pointer;
            background: var(--admin-red); color: white; font-weight: 700; 
            font-family: 'Clash Display'; font-size: 1rem;
            transition: 0.3s; box-shadow: 0 10px 20px rgba(220, 38, 38, 0.15);
        }
        .btn-save:hover { transform: translateY(-4px); box-shadow: 0 15px 30px rgba(220, 38, 38, 0.25); }
        
        .btn-cancel {
            width: 160px; padding: 18px; border-radius: 18px; text-decoration: none;
            color: var(--text-3); font-weight: 700; font-family: 'Clash Display';
            text-align: center; background: #f1f5f9; transition: 0.3s;
        }
        .btn-cancel:hover { background: #e2e8f0; color: var(--admin-red); }

        @keyframes fade-up { from { opacity: 0; transform: translateY(30px); } to { opacity: 1; transform: translateY(0); } }
    </style>
</head>
<body>

    <div class="mesh-bg"></div>

    <div class="container">
        <div class="back-nav">
            <a href="manage_sheets.jsp"><i class="fas fa-arrow-left"></i> Manage Sheets</a>
        </div>

        <h2><i class="fas fa-edit"></i> Edit Sheet Content</h2>
        
        <form action="edit_sheet.jsp?id=<%= sheetId %>" method="POST">
            <div class="form-group">
                <label>Sheet Title</label>
                <input type="text" name="title" value="<%= currentSheet.getTitle() %>" required placeholder="Enter professional title...">
            </div>

            <div class="form-group">
                <label>Category</label>
                <select name="categoryId">
                    <% if(categories != null) { for(Category c : categories) { %>
                        <option value="<%= c.getId() %>" <%= currentSheet.getCategoryId() == c.getId() ? "selected" : "" %>><%= c.getName() %></option>
                    <% } } %>
                </select>
            </div>

            <div class="form-group">
                <label>Short Description</label>
                <input type="text" name="description" value="<%= currentSheet.getDescription() != null ? currentSheet.getDescription() : "" %>" placeholder="Brief overview of this sheet...">
            </div>

            <div class="form-group">
                <label>Markdown Content</label>
                <textarea name="content" required placeholder="# Header 1\nYour content here..."><%= currentMarkdown != null ? currentMarkdown : "" %></textarea>
            </div>

            <div class="btn-group">
                <a href="manage_sheets.jsp" class="btn-cancel">Cancel</a>
                <button type="submit" class="btn-save"><i class="fas fa-save me-2"></i> Save Changes</button>
            </div>
        </form>
    </div>

</body>
</html>