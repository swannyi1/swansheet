<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.swansheet.repository.*, com.swansheet.model.*, java.util.List" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    String username = (String) session.getAttribute("username");
    
    if (userId == null) { 
        response.sendRedirect("login.jsp"); 
        return; 
    }

    SheetRepository sheetRepo = new SheetRepository();
    List<Sheet> mySheets = sheetRepo.getUserSheets(userId);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>User Dashboard | SwanSheet</title>
    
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
            --blue-light:    #93c5fd;
            --blue-ghost:    #eff6ff;
            --indigo:        #6366f1;
            --text-1:        #0f172a;
            --text-3:        #64748b;
            --text-4:        #94a3b8;
            --shadow-sm:     0 4px 10px rgba(0,0,0,0.03);
            --shadow-md:     0 15px 40px rgba(0,0,0,0.04);
            --shadow-xl:     0 25px 60px rgba(37,99,235,0.12);
            --radius-lg:     24px;
            --radius-xl:     32px;
        }

        body { 
            background: var(--bg); color: var(--text-1); 
            font-family: 'DM Sans', sans-serif; 
            padding: 50px 6%; min-height: 100vh;
        }

        /* ─── MESH BACKGROUND ─── */
        .mesh-bg { position: fixed; inset: 0; z-index: -2; background: radial-gradient(circle at 10% 10%, #dbeafe 0%, transparent 40%), radial-gradient(circle at 90% 90%, #e0e7ff 0%, transparent 40%), #f7f8fc; }
        .mesh-orb { position: fixed; border-radius: 50%; filter: blur(70px); z-index: -1; animation: orb-float 20s ease-in-out infinite; opacity: 0.5; }
        .orb-1 { width: 400px; height: 400px; background: radial-gradient(#bfdbfe, transparent); top: -100px; left: -100px; }
        @keyframes orb-float { 0%,100%{transform:translate(0,0) scale(1)} 50%{transform:translate(30px,-20px) scale(1.05)} }

        .container { max-width: 1280px; margin: 0 auto; }

        /* ─── BACK LINK ─── */
        .back-link {
            display: inline-flex; align-items: center; gap: 8px;
            text-decoration: none; color: var(--text-3); font-weight: 700;
            font-family: 'Clash Display', sans-serif; font-size: 1.05rem;
            margin-bottom: 30px; transition: 0.3s;
        }
        .back-link:hover { color: var(--blue-deep); transform: translateX(-5px); }

        /* ─── DASHBOARD HEADER ─── */
        .dash-header {
            background: rgba(255, 255, 255, 0.8);
            backdrop-filter: blur(20px);
            border-radius: var(--radius-xl);
            border: 1px solid var(--border);
            padding: 45px 50px;
            box-shadow: var(--shadow-md);
            display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 20px;
            margin-bottom: 50px;
        }
        .dash-header h2 { font-family: 'Clash Display', sans-serif; font-weight: 800; font-size: 2.2rem; margin-bottom: 8px; display: flex; align-items: center; gap: 12px; }
        .dash-header h2 i { color: var(--blue-mid); }
        .dash-header p { color: var(--text-3); font-weight: 500; font-size: 1.05rem; margin: 0; }

        .btn-create {
            background: linear-gradient(135deg, var(--blue-mid), var(--indigo));
            color: white; padding: 14px 28px; border-radius: 16px;
            text-decoration: none; font-weight: 700; font-family: 'Clash Display', sans-serif;
            display: inline-flex; align-items: center; gap: 8px; font-size: 1.05rem;
            box-shadow: 0 10px 20px rgba(37,99,235,0.2); transition: 0.3s;
        }
        .btn-create:hover { transform: translateY(-3px); box-shadow: 0 15px 30px rgba(37,99,235,0.3); color: white; }

        .section-title { font-family: 'Clash Display', sans-serif; font-weight: 800; font-size: 1.5rem; margin-bottom: 30px; }

        /* ─── 3D CARD SHAKE ANIMATION ─── */
        @keyframes cardShake3d {
            0% { transform: perspective(1000px) rotateY(0deg) rotateX(0deg) translateY(0); }
            25% { transform: perspective(1000px) rotateY(-8deg) rotateX(5deg) translateY(-5px); }
            50% { transform: perspective(1000px) rotateY(8deg) rotateX(-5deg) translateY(-8px); }
            75% { transform: perspective(1000px) rotateY(-4deg) rotateX(3deg) translateY(-5px); }
            100% { transform: perspective(1000px) rotateY(0deg) rotateX(0deg) translateY(-6px); }
        }

        /* ─── SHEET GRID & DYNAMIC CARDS ─── */
        .sheet-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(320px, 1fr)); gap: 24px; }
        .sheet-card {
            background: var(--white); border-radius: var(--radius-lg); padding: 26px; 
            display: flex; flex-direction: column; border: 1.5px solid var(--border); 
            box-shadow: var(--shadow-sm); transition: all 0.3s cubic-bezier(.34,1.56,.64,1); 
            position: relative; overflow: hidden;
        }
        .sheet-card:hover { 
            animation: cardShake3d 0.5s cubic-bezier(.36,.07,.19,.97) both;
            box-shadow: var(--shadow-xl); 
        }

        .card-top { display: flex; gap: 14px; margin-bottom: 16px; align-items: flex-start; }
        .card-icon-wrap { width: 50px; height: 50px; flex-shrink: 0; border-radius: 15px; display: flex; align-items: center; justify-content: center; font-size: 1.25rem; transition: 0.3s; }
        .card-info { flex:1; min-width:0; }
        .card-title { font-family:'Clash Display',sans-serif; font-weight:700; font-size:1.15rem; color:var(--text-1); margin-bottom:5px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
        .card-desc { font-size: 0.9rem; color: var(--text-3); line-height: 1.5; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; }

        /* ─── CARD ACTIONS ─── */
        .card-actions { display: flex; gap: 10px; margin-top: auto; padding-top: 20px; border-top: 1px solid var(--border); }
        .action-btn { 
            padding: 10px; border-radius: 12px; font-weight: 700; text-decoration: none; 
            display: inline-flex; align-items: center; justify-content: center; transition: 0.3s; font-size: 0.9rem;
        }
        .btn-view { flex: 1; background: var(--blue-ghost); color: var(--blue-deep); gap: 6px; }
        .btn-view:hover { background: var(--blue-deep); color: white; }
        
        .btn-icon { width: 42px; height: 42px; flex-shrink: 0; }
        .btn-edit { background: #fffbeb; color: #d97706; }
        .btn-edit:hover { background: #d97706; color: white; transform: rotate(10deg); }
        
        .btn-delete { background: #fef2f2; color: #ef4444; }
        .btn-delete:hover { background: #ef4444; color: white; transform: scale(1.1); }

        /* ─── EMPTY STATE ─── */
        .empty-state { text-align: center; padding: 60px 20px; background: rgba(255,255,255,0.7); backdrop-filter: blur(15px); border-radius: var(--radius-xl); border: 1px solid var(--border); box-shadow: var(--shadow-sm); }
        .empty-icon { font-size: 4rem; color: var(--blue-pale); margin-bottom: 20px; }
        .empty-title { font-family: 'Clash Display', sans-serif; font-size: 1.3rem; font-weight: 700; color: var(--text-3); margin-bottom: 10px; }

        .anim-fade { opacity: 0; transform: translateY(20px); transition: 0.6s; }
        .anim-fade.visible { opacity: 1; transform: translateY(0); }
    </style>
</head>
<body>

    <div class="mesh-bg"></div>
    <div class="mesh-orb orb-1"></div>

    <div class="container">
        
        <a href="index.jsp" class="back-link anim-fade">
            <i class="fas fa-arrow-left"></i> Back to Home
        </a>
        
        <div class="dash-header anim-fade">
            <div>
                <h2><i class="fas fa-user-circle"></i> <%= username %>'s Hub</h2>
                <p>Manage your personal cheat sheets easily.</p>
            </div>
            <a href="create_sheet.jsp" class="btn-create">
                <i class="fas fa-plus"></i> Create New
            </a>
        </div>

        <h3 class="section-title anim-fade">My Cheat Sheets (<%= mySheets.size() %>)</h3>
        
        <% if(mySheets.isEmpty()) { %>
            <div class="empty-state anim-fade">
                <i class="fas fa-folder-open empty-icon"></i>
                <div class="empty-title">You haven't created any sheets yet.</div>
                <p style="color: var(--text-4); font-size: 0.95rem;">Click the "Create New" button above to get started!</p>
            </div>
        <% } else { %>
            <div class="sheet-grid">
                <% for(Sheet s : mySheets) { 
                    // 🎨 Database က အရောင်ကို ယူပါမယ်
                    String themeColor = (s.getColor() != null) ? s.getColor() : "#2563eb";
                %>
                    <div class="sheet-card anim-fade" style="border-left: 5px solid <%= themeColor %>;">
                        <div class="card-top">
                            <div class="card-icon-wrap" style="background: <%= themeColor %>15; color: <%= themeColor %>;">
                                <i class="fas fa-file-code"></i>
                            </div>
                            <div class="card-info">
                                <div class="card-title"><%= s.getTitle() %></div>
                                <div class="card-desc"><%= s.getDescription() != null ? s.getDescription() : "No description provided." %></div>
                            </div>
                        </div>
                        
                        <div class="card-actions">
                            <a href="view_sheet.jsp?id=<%= s.getId() %>" class="action-btn btn-view">
                                <i class="fas fa-eye"></i> View
                            </a>
                            <a href="edit_sheet.jsp?id=<%= s.getId() %>" class="action-btn btn-icon btn-edit" title="Edit">
                                <i class="fas fa-pen"></i>
                            </a>
                            <a href="delete_sheet.jsp?id=<%= s.getId() %>" class="action-btn btn-icon btn-delete" title="Delete" onclick="return confirm('Are you sure you want to permanently delete this sheet?')">
                                <i class="fas fa-trash-alt"></i>
                            </a>
                        </div>
                    </div>
                <% } %>
            </div>
        <% } %>
        
    </div>

    <script>
        const observer = new IntersectionObserver((entries) => {
            entries.forEach((entry, i) => {
                if (entry.isIntersecting) {
                    setTimeout(() => entry.target.classList.add('visible'), i * 80);
                    observer.unobserve(entry.target);
                }
            });
        }, { threshold: 0.1 });
        document.querySelectorAll('.anim-fade').forEach(el => observer.observe(el));
    </script>
</body>
</html>