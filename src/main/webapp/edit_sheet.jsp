<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.swansheet.repository.*, com.swansheet.model.*, java.util.List" %>
<%
    // (၁) Login စစ်ဆေးခြင်း နှင့် User ID ယူခြင်း
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) { 
        response.sendRedirect("login.jsp"); 
        return; 
    }

    int sheetId = 0;
    try {
        sheetId = Integer.parseInt(request.getParameter("id"));
    } catch (Exception e) {
        response.sendRedirect("my_sheets.jsp");
        return;
    }

    SheetRepository sheetRepo = new SheetRepository();
    CardRepository cardRepo = new CardRepository();
    CategoryRepository catRepo = new CategoryRepository();

    // (၂) Form ကနေ Save Changes နှိပ်လိုက်ရင် Data လာပြင်မည့် အပိုင်း
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String newTitle = request.getParameter("title");
        
        int newCatId = 0;
        try {
            newCatId = Integer.parseInt(request.getParameter("categoryId"));
        } catch (NumberFormatException e) {
            newCatId = 1; // Default category
        }
        
        String newDescription = request.getParameter("description");
        String newContent = request.getParameter("content");

        boolean isUpdated = sheetRepo.updateUserSheet(sheetId, userId, newTitle, newCatId, newDescription);
        
        if (isUpdated) {
            cardRepo.saveCard(sheetId, newContent); 
            response.sendRedirect("my_sheets.jsp?status=success");
        } else {
            response.sendRedirect("my_sheets.jsp?status=error");
        }
        return;
    }

    // (၃) မူလ Data အဟောင်းများကို Form ထဲတွင် ပြန်ပေါ်နေစေရန် ဆွဲထုတ်ခြင်း
    Sheet currentSheet = sheetRepo.getSheetById(sheetId);
    
    // Security Check: Sheet မရှိလျှင် (သို့မဟုတ်) တခြားသူ၏ Sheet ဖြစ်နေလျှင် ပေးမပြင်ပါ
    if (currentSheet == null || currentSheet.getUserId() != userId) {
        response.sendRedirect("my_sheets.jsp");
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
    <title>Edit Sheet | SwanSheet</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <link href="https://api.fontshare.com/v2/css?f[]=clash-display@200,300,400,500,600,700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:opsz,wght@9..40,300;9..40,400;9..40,500;9..40,600&display=swap" rel="stylesheet">
    
    <style>
        *, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box; }

        :root {
            --white:         #ffffff;
            --bg:            #f7f8fc;
            --border:        rgba(99, 120, 255, 0.12);
            --blue-deep:     #2563eb;
            --blue-mid:      #3b82f6;
            --blue-ghost:    #eff6ff;
            --text-1:        #0f172a;
            --text-3:        #64748b;
            --radius-lg:     24px;
            --radius-xl:     32px;
        }

        body { 
            background: var(--bg); color: var(--text-1); 
            font-family: 'DM Sans', sans-serif; 
            padding: 60px 20px; min-height: 100vh;
        }

        /* ─── MESH BACKGROUND ─── */
        .mesh-bg { position: fixed; inset: 0; z-index: -2; background: radial-gradient(circle at 10% 10%, #dbeafe 0%, transparent 40%), radial-gradient(circle at 90% 90%, #e0e7ff 0%, transparent 40%), #f7f8fc; }

        .container {
            max-width: 900px;
            margin: auto;
            background: rgba(255, 255, 255, 0.85);
            backdrop-filter: blur(20px);
            padding: 50px;
            border-radius: var(--radius-xl);
            border: 1px solid var(--border);
            box-shadow: 0 25px 50px rgba(0,0,0,0.04);
            animation: fade-up 0.6s ease both;
        }

        .back-nav { margin-bottom: 30px; }
        .back-nav a { text-decoration: none; color: var(--text-3); font-weight: 700; display: inline-flex; align-items: center; gap: 8px; transition: 0.3s; font-size: 0.95rem; }
        .back-nav a:hover { color: var(--blue-deep); transform: translateX(-5px); }

        h2 { font-family: 'Clash Display', sans-serif; font-weight: 800; font-size: 2.2rem; color: var(--text-1); margin-bottom: 40px; display: flex; align-items: center; gap: 15px; }
        h2 i { color: var(--blue-mid); }

        /* ─── FORM ELEMENTS ─── */
        .form-group { margin-bottom: 25px; }
        label { font-family: 'Clash Display', sans-serif; font-weight: 700; color: var(--text-1); display: block; margin-bottom: 10px; font-size: 1rem; }
        
        input[type="text"], select, textarea {
            width: 100%; padding: 18px 20px; border-radius: 18px; border: 2px solid var(--border);
            background: #f8fafc; font-family: inherit; font-size: 1rem; font-weight: 500;
            transition: 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275); outline: none; color: var(--text-1);
        }
        input:focus, select:focus, textarea:focus { border-color: var(--blue-mid); background: white; transform: translateY(-2px); box-shadow: 0 10px 20px rgba(37,99,235,0.08); }
        
        textarea { height: 350px; resize: vertical; line-height: 1.6; font-family: 'Courier New', Courier, monospace; }

        /* ─── BUTTONS ─── */
        .btn-group { display: flex; gap: 20px; margin-top: 40px; }
        .btn-save {
            flex: 1; padding: 18px; border-radius: 18px; border: none; cursor: pointer;
            background: linear-gradient(135deg, var(--blue-mid), var(--blue-deep)); color: white; 
            font-weight: 700; font-family: 'Clash Display', sans-serif; font-size: 1.05rem;
            transition: 0.3s; box-shadow: 0 10px 20px rgba(37,99,235,0.2);
            display: flex; justify-content: center; align-items: center; gap: 10px;
        }
        .btn-save:hover { transform: translateY(-4px); box-shadow: 0 15px 30px rgba(37,99,235,0.3); }
        
        .btn-cancel {
            width: 180px; padding: 18px; border-radius: 18px; text-decoration: none;
            color: var(--text-3); font-weight: 700; font-family: 'Clash Display', sans-serif; font-size: 1.05rem;
            text-align: center; background: #f1f5f9; transition: 0.3s;
            display: flex; justify-content: center; align-items: center;
        }
        .btn-cancel:hover { background: #e2e8f0; color: var(--text-1); }

        @keyframes fade-up { from { opacity: 0; transform: translateY(30px); } to { opacity: 1; transform: translateY(0); } }
    </style>
</head>
<body>

    <div class="mesh-bg"></div>

    <div class="container">
        <div class="back-nav">
            <a href="my_sheets.jsp"><i class="fas fa-arrow-left"></i> My Sheets</a>
        </div>

        <h2><i class="fas fa-pen-nib"></i> Edit Cheat Sheet</h2>
        
        <form method="POST">
            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
                <div class="form-group">
                    <label>Sheet Title</label>
                    <input type="text" name="title" value="<%= currentSheet.getTitle() %>" required>
                </div>

                <div class="form-group">
                    <label>Category</label>
                    <select name="categoryId">
                        <% if(categories != null) { for(Category c : categories) { %>
                            <option value="<%= c.getId() %>" <%= currentSheet.getCategoryId() == c.getId() ? "selected" : "" %>>
                                <%= c.getName() %>
                            </option>
                        <% } } %>
                    </select>
                </div>
            </div>

            <div class="form-group">
                <label>Short Description</label>
                <input type="text" name="description" value="<%= currentSheet.getDescription() != null ? currentSheet.getDescription() : "" %>">
            </div>

            <div class="form-group">
                <label>Markdown Content</label>
                <textarea name="content" required><%= currentMarkdown != null ? currentMarkdown : "" %></textarea>
            </div>

            <div class="btn-group">
                <a href="my_sheets.jsp" class="btn-cancel">Cancel</a>
                <button type="submit" class="btn-save"><i class="fas fa-save"></i> Save Changes</button>
            </div>
        </form>
    </div>

</body>
</html>