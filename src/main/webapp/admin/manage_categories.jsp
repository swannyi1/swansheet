<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.swansheet.repository.CategoryRepository, com.swansheet.model.Category, java.util.List" %>
<%
    CategoryRepository catRepo = new CategoryRepository();
    List<Category> cats = catRepo.getAllCategories();
    
    String editId = request.getParameter("editId");
    Category editCat = null;
    if (editId != null && !editId.isEmpty()) {
        try { editCat = catRepo.getCategoryById(Integer.parseInt(editId)); } catch (Exception e) {}
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Categories | SwanSheet Admin</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <link href="https://api.fontshare.com/v2/css?f[]=clash-display@200,300,400,500,600,700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:opsz,wght@9..40,300;9..40,400;9..40,500;9..40,600&display=swap" rel="stylesheet">

    <style>
        *, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box; }

        :root {
            --white:         #ffffff;
            --bg:            #f7f8fc;
            --border:        rgba(99, 120, 255, 0.15);
            --blue-deep:     #2563eb;
            --blue-mid:      #3b82f6;
            --indigo:        #6366f1;
            --text-1:        #0f172a;
            --text-3:        #64748b;
            --radius-lg:     24px;
            --radius-xl:     32px;
        }

        body {
            background: var(--bg);
            color: var(--text-1);
            font-family: 'DM Sans', sans-serif;
            padding: 40px 20px;
            min-height: 100vh;
        }

        /* ─── 🌟 MESH BACKGROUND (SwanSheet Style) 🌟 ─── */
        .mesh-bg { 
            position: fixed; inset: 0; z-index: -2; 
            background: radial-gradient(ellipse at 10% 10%, rgba(219,234,254,.7) 0%, transparent 60%), 
                        radial-gradient(ellipse at 90% 80%, rgba(224,231,255,.6) 0%, transparent 60%); 
        }

        .container {
            max-width: 1100px;
            margin: auto;
            background: rgba(255, 255, 255, 0.85);
            backdrop-filter: blur(20px);
            padding: 50px;
            border-radius: var(--radius-xl);
            border: 1px solid var(--border);
            box-shadow: 0 25px 50px rgba(37, 99, 235, 0.05);
            animation: fade-up 0.6s ease both;
        }

        .header-flex { display: flex; justify-content: space-between; align-items: center; margin-bottom: 40px; }
        .header-flex h2 { font-family: 'Clash Display', sans-serif; font-weight: 800; font-size: 2.2rem; display: flex; align-items: center; gap: 15px; color: var(--text-1); }
        .header-flex h2 i { color: var(--blue-deep); }

        .btn-back {
            text-decoration: none;
            color: var(--text-1); font-weight: 700; padding: 12px 24px; 
            border: 2px solid var(--border); border-radius: 16px; background: white; 
            transition: 0.3s; display: flex; align-items: center; gap: 10px; font-size: 0.9rem;
        }
        .btn-back:hover { background: var(--blue-ghost); transform: translateX(-5px); border-color: var(--blue-mid); }

        /* ─── FORM SECTION ─── */
        .form-section {
            background: white;
            padding: 35px; border-radius: var(--radius-lg); margin-bottom: 50px;
            border: 1px solid var(--border); border-left: 6px solid var(--blue-mid);
            box-shadow: 0 10px 30px rgba(37, 99, 235, 0.03);
        }
        .form-section h4 { font-family: 'Clash Display', sans-serif; margin-bottom: 25px; color: var(--blue-deep); font-weight: 700; font-size: 1.1rem; text-transform: uppercase; letter-spacing: 1px; }

        .input-group { display: flex; gap: 15px; align-items: center; flex-wrap: wrap; }
        input[type="text"], input[type="file"] {
            padding: 14px 20px;
            border-radius: 15px; border: 2px solid var(--border);
            font-family: inherit; font-size: 0.95rem; outline: none; transition: 0.3s;
            background: #f8fafc; font-weight: 600;
        }
        input[type="text"]:focus { border-color: var(--blue-mid); background: white; }

        .btn-save {
            padding: 14px 30px;
            border-radius: 15px; border: none; cursor: pointer;
            background: linear-gradient(135deg, var(--blue-mid), var(--indigo));
            color: white; font-weight: 700; font-family: 'Clash Display';
            transition: 0.3s;
            box-shadow: 0 8px 20px rgba(37, 99, 235, 0.2);
        }
        .btn-save:hover { transform: translateY(-3px); box-shadow: 0 12px 25px rgba(37, 99, 235, 0.3); }

        /* ─── TABLE SECTION ─── */
        table { width: 100%; border-collapse: separate; border-spacing: 0 12px; }
        th { padding: 15px 20px; text-align: left; color: var(--text-3); font-weight: 800; font-size: 0.8rem; text-transform: uppercase; letter-spacing: 1.5px; }
        td { padding: 20px; vertical-align: middle; background: white; border-top: 1px solid var(--border); border-bottom: 1px solid var(--border); font-weight: 600; transition: 0.3s; }
        tr:hover td { background: #f8fafc; transform: scale(1.005); }
        td:first-child { border-left: 1px solid var(--border); border-radius: 18px 0 0 18px; }
        td:last-child { border-right: 1px solid var(--border); border-radius: 0 18px 18px 0; text-align: right; }

        .cat-img { width: 55px; height: 55px; object-fit: cover; border-radius: 14px; border: 2px solid var(--border); }
        .cat-icon-fallback { 
            width: 55px; height: 55px; background: rgba(37, 99, 235, 0.05); color: var(--blue-deep); 
            display: flex; align-items: center; justify-content: center; border-radius: 14px; font-size: 1.3rem; 
        }

        .action-link { text-decoration: none; font-weight: 700; padding: 10px 18px; border-radius: 12px; transition: 0.3s; display: inline-flex; align-items: center; gap: 8px; font-size: 0.85rem; }
        .action-edit { color: var(--blue-deep); background: rgba(37, 99, 235, 0.08); }
        .action-edit:hover { background: var(--blue-deep); color: white; }
        .action-delete { color: #94a3b8; background: #f1f5f9; margin-left: 8px; }
        .action-delete:hover { background: #ef4444; color: white; }

        @keyframes fade-up { from { opacity: 0; transform: translateY(30px); } to { opacity: 1; transform: translateY(0); } }
    </style>
</head>
<body>

    <div class="mesh-bg"></div>

    <div class="container">
        <div class="header-flex">
            <h2><i class="fas fa-layer-group"></i> Manage Categories</h2>
            <a href="admin_dashboard.jsp" class="btn-back">
                <i class="fas fa-arrow-left"></i> Dashboard
            </a>
        </div>
        
        <div class="form-section">
            <h4><%= (editCat != null) ? "Update Existing Category" : "Create New Category" %></h4>
            <form action="../category?action=<%= (editCat != null) ? "update" : "add" %>" method="POST" enctype="multipart/form-data" class="input-group">
                <% if(editCat != null) { %> 
                    <input type="hidden" name="id" value="<%= editCat.getId() %>"> 
                    <input type="hidden" name="existing_image" value="<%= editCat.getIconUrl() %>">
                <% } %>
                <input type="text" name="name" value="<%= (editCat != null) ? editCat.getName() : "" %>" placeholder="e.g., Programming, Health" required style="width: 300px;">
                <input type="file" name="image_file" accept="image/*">
                <button type="submit" class="btn-save">
                    <i class="fas <%= (editCat != null) ? "fa-check" : "fa-plus" %>"></i> 
                    <%= (editCat != null) ? "Save Changes" : "Create Now" %>
                </button>
                <% if(editCat != null) { %> 
                    <a href="manage_categories.jsp" style="color:var(--text-3); font-weight:700; text-decoration:none; margin-left:15px;">Cancel</a> 
                <% } %>
            </form>
        </div>

        <table>
            <thead>
                <tr>
                    <th style="width: 80px;">No.</th>
                    <th style="width: 120px;">Icon</th>
                    <th>Category Name</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <% int count = 1;
                if(cats != null && !cats.isEmpty()) { for(Category c : cats) { %>
                <tr>
                    <td style="color: var(--text-3);">#<%= String.format("%02d", count++) %></td>
                    <td>
                        <% if(c.getIconUrl() != null && c.getIconUrl().startsWith("data:image")) { %>
                            <img src="<%= c.getIconUrl() %>" class="cat-img" alt="<%= c.getName() %>">
                        <% } else { %>
                            <div class="cat-icon-fallback"><i class="fas fa-folder-open"></i></div>
                        <% } %>
                    </td>
                    <td style="font-family:'Clash Display'; font-size: 1.15rem; font-weight: 700;"><%= c.getName() %></td>
                    <td>
                        <a href="manage_categories.jsp?editId=<%= c.getId() %>" class="action-link action-edit">
                            <i class="fas fa-pen-nib"></i> Edit
                        </a>
                        <a href="../category?action=delete&id=<%= c.getId() %>" onclick="return confirm('Permanently delete this category?')" class="action-link action-delete">
                            <i class="fas fa-trash-alt"></i>
                        </a>
                    </td>
                </tr>
                <% } } else { %>
                <tr>
                    <td colspan="4" style="text-align: center; padding: 80px; color: var(--text-3);">
                        <i class="fas fa-folder-open" style="font-size: 3rem; opacity: 0.2; margin-bottom: 20px; display: block;"></i>
                        <p style="font-weight: 600;">No categories found. Start by creating one!</p>
                    </td>
                </tr>
                <% } %>
            </tbody>
        </table>
    </div>
</body>
</html>