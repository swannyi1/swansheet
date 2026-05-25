<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.swansheet.repository.*, com.swansheet.model.*, java.util.List" %>
<%
    Object sessionUserIdObj = session.getAttribute("userId");
    if (sessionUserIdObj == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    int userId = (int) sessionUserIdObj; 

    boolean isSuccess = false; 
    String errorMessage = ""; 

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        try {
            String title = request.getParameter("title");
            String catIdStr = request.getParameter("categoryId");
            String description = request.getParameter("description");
            String content = request.getParameter("content");
            String color = request.getParameter("color"); // 🎨 အရောင်ယူရန်
            
            if (title == null || title.trim().isEmpty()) {
                errorMessage = "Sheet Title ထည့်ရန် လိုအပ်ပါသည်။";
            } else if (catIdStr == null || catIdStr.trim().isEmpty()) {
                errorMessage = "Category ရွေးချယ်ရန် လိုအပ်ပါသည်။";
            } else {
                int categoryId = Integer.parseInt(catIdStr);
                SheetRepository sheetRepo = new SheetRepository();
                
                // 🌟 Repository မှာ color ပါသိမ်းဖို့ addSheetAndGetId() ကို ပြင်ထားဖို့လိုပါမယ် 🌟
                int newSheetId = sheetRepo.addSheetAndGetId(title, userId, categoryId, description, color);
                
                if (newSheetId > 0) {
                    try {
                        CardRepository cardRepo = new CardRepository();
                        cardRepo.saveCard(newSheetId, content); 
                    } catch(Exception e) { e.printStackTrace(); }
                    isSuccess = true; 
                } else {
                    errorMessage = "Database သိမ်းဆည်းမှု မအောင်မြင်ပါ။";
                }
            }
        } catch (Exception e) {
            errorMessage = "System Error: " + e.getMessage();
            e.printStackTrace();
        }
    }

    CategoryRepository catRepo = new CategoryRepository();
    List<Category> categories = null;
    try { categories = catRepo.getAllCategories(); } catch (Exception e) { e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Sheet | SwanSheet</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <link href="https://api.fontshare.com/v2/css?f[]=clash-display@200,300,400,500,600,700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:opsz,wght@9..40,300;9..40,400;9..40,500;9..40,600&display=swap" rel="stylesheet">
    
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/simplemde/latest/simplemde.min.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <script src="https://cdn.jsdelivr.net/simplemde/latest/simplemde.min.js"></script>
    
    <style>
        *, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box; }
        :root {
            --white: #ffffff;
            --bg: #f7f8fc;
            --border: rgba(99, 120, 255, 0.12);
            --blue-deep: #2563eb;
            --blue-mid: #3b82f6;
            --text-1: #0f172a;
            --text-3: #64748b;
            --radius-xl: 32px;
        }

        body { background: var(--bg); color: var(--text-1); font-family: 'DM Sans', sans-serif; overflow-x: hidden; line-height: 1.6; }

        /* ─── MESH BACKGROUND ─── */
        .mesh-bg { position: fixed; inset: 0; z-index: -2; background: radial-gradient(circle at 10% 10%, #dbeafe 0%, transparent 40%), radial-gradient(circle at 90% 90%, #e0e7ff 0%, transparent 40%), #f7f8fc; }
        .mesh-orb { position: fixed; border-radius: 50%; filter: blur(70px); z-index: -1; animation: orb-float 20s ease-in-out infinite; opacity: 0.5; }
        .orb-1 { width: 500px; height: 500px; background: radial-gradient(#bfdbfe, transparent); top: -150px; left: -100px; }
        @keyframes orb-float { 0%,100%{transform:translate(0,0) scale(1)} 50%{transform:translate(30px,-20px) scale(1.05)} }

        nav { position: sticky; top: 0; z-index: 1000; display: flex; justify-content: space-between; align-items: center; padding: 0 8%; height: 75px; background: rgba(255,255,255,.8); backdrop-filter: blur(20px); border-bottom: 1px solid var(--border); }
        .logo { font-family: 'Clash Display', sans-serif; font-weight: 800; font-size: 1.4rem; color: var(--blue-deep); text-decoration: none; display: flex; align-items: center; gap: 10px; }
        .logo-icon { width: 34px; height: 34px; background: var(--blue-deep); border-radius: 10px; display: flex; align-items: center; justify-content: center; color: #fff; }

        .container { max-width: 1200px; margin: 60px auto; padding: 0 20px; display: grid; grid-template-columns: 1fr 350px; gap: 40px; }
        @media (max-width: 1024px) { .container { grid-template-columns: 1fr; } }

        .main-form { background: white; padding: 50px; border-radius: var(--radius-xl); border: 1px solid var(--border); box-shadow: 0 25px 50px rgba(0,0,0,0.03); animation: fade-up 0.7s ease both; }
        h1 { font-family: 'Clash Display', sans-serif; font-size: 2.2rem; font-weight: 800; margin-bottom: 35px; }

        .form-group { margin-bottom: 25px; }
        label { font-family: 'Clash Display', sans-serif; font-weight: 700; display: block; margin-bottom: 10px; font-size: 0.95rem; }
        
        input[type="text"], select, textarea.short-desc { 
            width: 100%; padding: 16px 20px; border-radius: 18px; border: 2px solid var(--border); background: #f8fafc; font-family: inherit; font-size: 1rem; transition: 0.3s;
        }
        input:focus, select:focus { border-color: var(--blue-mid); background: white; outline: none; }

        /* ─── COLOR PICKER STYLING ─── */
        .color-presets { display: flex; gap: 12px; margin-top: 5px; flex-wrap: wrap; }
        .color-option { width: 40px; height: 40px; border-radius: 12px; cursor: pointer; border: 3px solid transparent; transition: 0.2s; position: relative; }
        .color-option.active { border-color: var(--blue-deep); transform: scale(1.1); }
        .color-option:hover { transform: translateY(-3px); }

        .btn-submit { 
            width: 100%; padding: 18px; border-radius: 18px; border: none; background: var(--blue-deep); color: white; 
            font-family: 'Clash Display', sans-serif; font-weight: 700; font-size: 1.1rem; cursor: pointer; transition: 0.3s; margin-top: 20px;
        }
        .btn-submit:hover { transform: translateY(-4px); box-shadow: 0 15px 30px rgba(37,99,235,0.2); }

        .sidebar-card { background: white; padding: 30px; border-radius: 24px; border: 1px solid var(--border); height: fit-content; position: sticky; top: 100px; }
        .sidebar-card h3 { font-family:'Clash Display'; margin-bottom: 20px; font-size: 1.2rem; }
        .sidebar-card li { margin-bottom: 15px; font-size: 0.9rem; color: var(--text-3); list-style: none; display: flex; gap: 10px; }
        .sidebar-card li i { color: var(--blue-mid); }

        @keyframes fade-up { from { opacity: 0; transform: translateY(30px); } to { opacity: 1; transform: translateY(0); } }
    </style>
</head>
<body>

    <div class="mesh-bg"></div>
    <div class="mesh-orb orb-1"></div>

    <nav>
        <a href="index.jsp" class="logo"><div class="logo-icon"><i class="fas fa-layer-group"></i></div> SwanSheet</a>
        <div class="nav-links" style="display:flex; gap:20px;">
            <a href="index.jsp" style="text-decoration:none; color:var(--text-1); font-weight:700;">Home</a>
        </div>
    </nav>

    <main class="container">
        <div class="main-form">
            <h1>Create New Sheet</h1>
            <form method="POST" id="sheetForm">
                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
                    <div class="form-group">
                        <label>Sheet Title</label>
                        <input type="text" name="title" placeholder="e.g. Java Streams API" required>
                    </div>
                    <div class="form-group">
                        <label>Category</label>
                        <select name="categoryId" required>
                            <option value="" disabled selected>Choose Topic</option>
                            <% if (categories != null) { for (Category c : categories) { %>
                                <option value="<%= c.getId() %>"><%= c.getName() %></option>
                            <% } } %>
                        </select>
                    </div>
                </div>

                <div class="form-group">
                    <label>Card Theme Color</label>
                    <div class="color-presets" id="colorPicker">
                        <div class="color-option active" style="background: #2563eb;" data-color="#2563eb"></div>
                        <div class="color-option" style="background: #7c3aed;" data-color="#7c3aed"></div>
                        <div class="color-option" style="background: #db2777;" data-color="#db2777"></div>
                        <div class="color-option" style="background: #ea580c;" data-color="#ea580c"></div>
                        <div class="color-option" style="background: #16a34a;" data-color="#16a34a"></div>
                        <div class="color-option" style="background: #0891b2;" data-color="#0891b2"></div>
                        <div class="color-option" style="background: #4b5563;" data-color="#4b5563"></div>
                    </div>
                    <input type="hidden" name="color" id="selectedColor" value="#2563eb">
                </div>

                <div class="form-group">
                    <label>Short Description</label>
                    <textarea name="description" class="short-desc" placeholder="A brief overview..."></textarea>
                </div>

                <div class="form-group">
                    <label>Markdown Content</label>
                    <textarea id="mde" name="content"></textarea>
                </div>

                <button type="submit" class="btn-submit">Publish Sheet</button>
            </form>
        </div>

        <aside class="sidebar-card">
            <h3><i class="fas fa-lightbulb"></i> Tips</h3>
            <ul>
                <li><i class="fas fa-check"></i> Choose a color that matches the topic.</li>
                <li><i class="fas fa-check"></i> Use code blocks for programming.</li>
                <li><i class="fas fa-check"></i> Keep titles short and catchy.</li>
            </ul>
        </aside>
    </main>

    <script>
        // SimpleMDE Initialization
        var simplemde = new SimpleMDE({ element: document.getElementById("mde"), spellChecker: false });

        // 🎨 Color Picker Logic 🎨
        document.querySelectorAll('.color-option').forEach(option => {
            option.addEventListener('click', function() {
                document.querySelectorAll('.color-option').forEach(opt => opt.classList.remove('active'));
                this.classList.add('active');
                document.getElementById('selectedColor').value = this.dataset.color;
            });
        });

        <% if (isSuccess) { %>
            Swal.fire({ title: 'Success!', text: 'Sheet published!', icon: 'success' })
            .then(() => window.location.href = 'index.jsp');
        <% } else if (!errorMessage.isEmpty()) { %>
            Swal.fire({ title: 'Error', text: '<%= errorMessage %>', icon: 'error' });
        <% } %>
    </script>
</body>
</html>