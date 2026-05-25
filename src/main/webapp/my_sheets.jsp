<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.swansheet.repository.*, com.swansheet.model.*, java.util.List" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) { response.sendRedirect("login.jsp"); return; }

    SheetRepository sheetRepo = new SheetRepository();
    List<Sheet> mySheets = sheetRepo.getUserSheets(userId);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>My Cheat Sheets | SwanSheet</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;800&display=swap" rel="stylesheet">
    <style>
        :root { 
            --bg-color: #f4f9fd; 
            --accent-primary: #0284c7; 
            --text-dark: #1e293b; 
            --glass-white: rgba(255, 255, 255, 0.9);
        }
        body { 
            background-color: var(--bg-color); 
            font-family: 'Plus Jakarta Sans', sans-serif; 
            margin: 0; 
            padding: 40px 10%; 
        }
        
        /* Dashboard Link Styles */
        .back-nav {
            margin-bottom: 30px;
        }
        .back-nav a {
            text-decoration: none;
            color: #64748b;
            font-weight: 700;
            display: inline-flex;
            align-items: center;
            gap: 10px;
            transition: 0.3s;
            font-size: 1rem;
        }
        .back-nav a:hover {
            color: var(--accent-primary);
            transform: translateX(-5px);
        }

        .main-card { 
            background: var(--glass-white); 
            backdrop-filter: blur(20px); 
            border-radius: 32px; 
            padding: 45px; 
            border: 1px solid #fff; 
            box-shadow: 0 20px 50px rgba(0,0,0,0.04); 
        }
        
        .header-title { 
            font-weight: 800; 
            font-size: 2.2rem;
            color: var(--text-dark); 
            margin-bottom: 40px; 
            display: flex;
            align-items: center;
            gap: 18px;
        }

        .sheet-grid { 
            display: grid; 
            grid-template-columns: repeat(auto-fill, minmax(340px, 1fr)); 
            gap: 28px; 
        }

        .sheet-item { 
            background: white; 
            padding: 30px; 
            border-radius: 30px; 
            border: 1px solid #f1f5f9; 
            transition: 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275); 
        }
        .sheet-item:hover { 
            transform: translateY(-8px); 
            box-shadow: 0 15px 35px rgba(0,0,0,0.06);
            border-color: var(--accent-primary);
        }

        .title { 
            font-weight: 800; 
            font-size: 1.4rem; 
            color: var(--text-dark); 
            text-decoration: none;
            display: block;
            margin-bottom: 12px;
        }

        .description {
            color: #64748b; 
            font-size: 0.95rem; 
            line-height: 1.6;
            margin-bottom: 10px;
        }

        .actions { 
            display: flex; 
            gap: 20px; 
            margin-top: 25px; 
            padding-top: 20px;
            border-top: 1px solid #f8fafc;
        }
        .btn-link { 
            text-decoration: none; 
            font-weight: 700; 
            font-size: 0.9rem; 
            display: flex;
            align-items: center;
            gap: 8px;
            transition: 0.2s;
        }
        .btn-link:hover { opacity: 0.7; }
        .view { color: #0284c7; }
        .edit { color: #0284c7; }
        .delete { color: #ef4444; }
    </style>
</head>
<body>

    <!-- 🌟 ပုံ image_45.png အတိုင်း user_dashboard.jsp သို့ ပြန်ပို့ပေးထားပါသည် 🌟 -->
    <div class="back-nav">
        <a href="user_dashboard.jsp">
            <i class="fas fa-arrow-left"></i> Back to Dashboard
        </a>
    </div>
    
    <div class="main-card">
        <h1 class="header-title">
            <i class="fas fa-folder-open" style="color: #fbbf24;"></i>
            My Private Hub
        </h1>
        
        <div class="sheet-grid">
            <% if(mySheets != null && !mySheets.isEmpty()) { 
                for(Sheet s : mySheets) { %>
                <div class="sheet-item">
                    <a href="view_sheet.jsp?id=<%= s.getId() %>" class="title"><%= s.getTitle() %></a>
                    <p class="description">
                        <%= s.getDescription() != null ? s.getDescription() : "No description provided." %>
                    </p>
                    
                    <div class="actions">
                        <a href="view_sheet.jsp?id=<%= s.getId() %>" class="btn-link view"><i class="fas fa-eye"></i> View</a>
                        <a href="edit_sheet.jsp?id=<%= s.getId() %>" class="btn-link edit"><i class="fas fa-edit"></i> Edit</a>
                        <a href="delete_sheet.jsp?id=<%= s.getId() %>" class="btn-link delete" onclick="return confirm('ဖျက်မှာ သေချာလား?')"><i class="fas fa-trash-alt"></i> Delete</a>
                    </div>
                </div>
            <% } } else { %>
                <div style="grid-column: 1/-1; text-align: center; padding: 40px;">
                    <p style="color: #64748b;">You haven't created any sheets yet.</p>
                    <a href="create_sheet.jsp" style="color: var(--accent-primary); font-weight: 700; text-decoration: none;">Create your first sheet →</a>
                </div>
            <% } %>
        </div>
    </div>

</body>
</html>