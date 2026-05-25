<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.swansheet.repository.*, com.swansheet.model.*, java.util.List" %>
<%
    // 🌟 Security Check: Admin, Super Admin, Co_Admin မှလွဲ၍ ကျန်သူများကို Login သို့ ပြန်ပို့မည် 🌟
    String userRole = (String) session.getAttribute("role");
    if (userRole == null || (!userRole.equalsIgnoreCase("Admin") && !userRole.equalsIgnoreCase("Super Admin") && !userRole.equalsIgnoreCase("Co_Admin"))) {
        response.sendRedirect("../login.jsp");
        return;
    }

    String username = (String) session.getAttribute("username");

    SheetRepository sheetRepo = new SheetRepository();
    CategoryRepository catRepo = new CategoryRepository();
    
    int totalSheets = 0;
    int totalCategories = 0;
    
    try {
        totalSheets = sheetRepo.getAllSheets().size(); 
        totalCategories = catRepo.getAllCategories().size(); 
    } catch(Exception e) { e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Control Center | SwanSheet</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <link href="https://api.fontshare.com/v2/css?f[]=clash-display@200,300,400,500,600,700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">

    <style>
        *, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box; }

        :root {
            /* 🌟 SwanSheet Main Blue Theme Colors 🌟 */
            --white: #ffffff; 
            --bg: #f7f8fc; 
            --border: rgba(37, 99, 235, 0.15);
            --border-strong: rgba(37, 99, 235, 0.3);
            --blue-deep: #2563eb; 
            --blue-mid: #3b82f6; 
            --blue-light: #93c5fd;
            --blue-ghost: #eff6ff; 
            --indigo: #6366f1;
            --text-1: #0f172a; 
            --text-2: #334155; 
            --text-3: #64748b; 
            --radius-lg: 20px;
            --radius-xl: 28px;
            --shadow-md: 0 10px 24px rgba(37,99,235,.08);
        }

        body {
            background: var(--bg);
            color: var(--text-1);
            font-family: 'DM Sans', sans-serif;
            display: flex;
            height: 100vh;
            overflow: hidden;
        }

        .mesh-bg { position: fixed; inset: 0; z-index: -2; background: radial-gradient(ellipse at 10% 10%, rgba(219,234,254,.7) 0%, transparent 60%), radial-gradient(ellipse at 90% 80%, rgba(224,231,255,.6) 0%, transparent 60%); }

        /* ─── SIDEBAR ─── */
        .sidebar {
            width: 280px;
            background: rgba(255, 255, 255, 0.85);
            backdrop-filter: blur(20px);
            border-right: 1px solid var(--border);
            display: flex;
            flex-direction: column;
            padding: 40px 25px;
            box-shadow: 4px 0 15px rgba(0,0,0,0.02);
        }

        /* ─── 3D LOGO SHAKE ─── */
        @keyframes shake3d {
            0% { transform: perspective(800px) rotateY(0deg) rotateX(0deg) scale(1); }
            25% { transform: perspective(800px) rotateY(-15deg) rotateX(10deg) scale(1.1); }
            50% { transform: perspective(800px) rotateY(15deg) rotateX(-10deg) scale(1.1); }
            75% { transform: perspective(800px) rotateY(-10deg) rotateX(5deg) scale(1.1); }
            100% { transform: perspective(800px) rotateY(0deg) rotateX(0deg) scale(1); }
        }

        .logo {
            font-family: 'Clash Display', sans-serif;
            font-weight: 800; font-size: 1.5rem;
            color: var(--blue-deep); text-decoration: none;
            display: flex; align-items: center; gap: 12px; margin-bottom: 40px;
            transition: 0.3s;
        }

        .logo i {
            background: linear-gradient(135deg, var(--blue-mid), var(--blue-deep));
            color: white; padding: 10px; border-radius: 12px;
            font-size: 1.1rem; display: inline-block;
            box-shadow: 0 4px 10px rgba(37,99,235,.2);
        }

        .logo:hover i { animation: shake3d 0.5s cubic-bezier(.36,.07,.19,.97) both; backface-visibility: hidden; }

        /* ─── NAV ITEMS ─── */
        .nav-item {
            padding: 14px 20px;
            color: var(--text-2);
            text-decoration: none; font-weight: 600;
            border-radius: 16px; margin-bottom: 8px;
            display: flex; align-items: center; gap: 15px; transition: 0.3s;
            font-size: 0.95rem;
        }
        .nav-item:hover { background: var(--blue-ghost); color: var(--blue-deep); }
        .nav-item.active { 
            background: linear-gradient(135deg, var(--blue-mid), var(--blue-deep)); 
            color: white; box-shadow: 0 10px 20px rgba(37,99,235,0.2); 
        }

        .logout { margin-top: auto; color: #dc2626; border: 1px solid rgba(220, 38, 38, 0.2); }
        .logout:hover { background: #fee2e2; color: #b91c1c; }

        /* ─── CONTENT ─── */
        .main-content { flex: 1; padding: 40px 6%; overflow-y: auto; position: relative; }
        .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 40px; }
        .header h1 { font-family: 'Clash Display', sans-serif; font-size: 2.2rem; font-weight: 800; color: var(--text-1); }

        .role-badge {
            background: var(--blue-ghost); color: var(--blue-deep);
            border: 1px solid var(--blue-pale); padding: 8px 16px;
            border-radius: 50px; font-weight: 700; font-size: 0.85rem;
            display: flex; align-items: center; gap: 8px;
        }

        .stats-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 25px; margin-bottom: 40px; }
        .stat-card {
            background: rgba(255, 255, 255, 0.9); backdrop-filter: blur(10px);
            padding: 30px; border-radius: var(--radius-lg);
            border: 1px solid var(--border); box-shadow: var(--shadow-md);
            transition: 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            display: flex; flex-direction: column;
        }
        .stat-card:hover { transform: translateY(-8px); border-color: var(--blue-light); box-shadow: 0 20px 40px rgba(37,99,235,0.12); }
        .stat-card .icon-wrap { width: 50px; height: 50px; border-radius: 14px; display: flex; align-items: center; justify-content: center; font-size: 1.5rem; margin-bottom: 15px; }
        .stat-card .number { font-family: 'Clash Display', sans-serif; font-size: 2.5rem; font-weight: 800; color: var(--text-1); line-height: 1.1; margin-bottom: 5px;}
        .stat-card .label { font-size: 0.85rem; text-transform: uppercase; color: var(--text-3); font-weight: 700; letter-spacing: 0.5px;}

        /* Grid for Panels */
        .panel-grid { display: grid; grid-template-columns: 1.5fr 1fr; gap: 30px; }

        .panel { background: rgba(255, 255, 255, 0.9); padding: 35px; border-radius: var(--radius-xl); border: 1px solid var(--border); box-shadow: var(--shadow-md); }
        .panel h2 { font-family: 'Clash Display', sans-serif; font-size: 1.4rem; margin-bottom: 10px; display: flex; align-items: center; gap: 10px;}
        
        .btn { padding: 12px 24px; border-radius: 12px; font-weight: 700; text-decoration: none; display: inline-flex; align-items: center; gap: 8px; transition: 0.3s; font-size: 0.9rem; border: none; cursor: pointer;}
        .btn-primary { background: linear-gradient(135deg, var(--blue-mid), var(--blue-deep)); color: white; box-shadow: 0 8px 16px rgba(37,99,235,0.2); }
        .btn-primary:hover { transform: translateY(-2px); box-shadow: 0 12px 24px rgba(37,99,235,0.3); }
        .btn-outline { border: 2px solid var(--border-strong); color: var(--text-1); background: transparent;}
        .btn-outline:hover { background: var(--blue-ghost); border-color: var(--blue-light); color: var(--blue-deep); transform: translateY(-2px); }

        /* Announcement Form */
        .form-group { margin-bottom: 15px; }
        .form-group textarea { width: 100%; padding: 15px; border-radius: 12px; border: 1px solid var(--border-strong); font-family: inherit; font-size: 0.95rem; resize: vertical; min-height: 100px; outline: none; transition: 0.3s; background: var(--bg);}
        .form-group textarea:focus { border-color: var(--blue-mid); box-shadow: 0 0 0 4px var(--blue-pale); background: white;}

        .anim-fade { opacity: 0; transform: translateY(20px); transition: opacity 0.6s, transform 0.6s; }
        .anim-fade.visible { opacity: 1; transform: translateY(0); }
    </style>
</head>
<body>

    <div class="mesh-bg"></div>

    <div class="sidebar">
        <a href="admin_dashboard.jsp" class="logo">
            <i class="fas fa-layer-group"></i> SwanSheet
        </a>
        
        <nav style="display: flex; flex-direction: column;">
            <a href="admin_dashboard.jsp" class="nav-item active"><i class="fas fa-chart-pie"></i> Overview</a>
            <a href="manage_categories.jsp" class="nav-item"><i class="fas fa-folder-open"></i> Categories</a>
            <a href="manage_sheets.jsp" class="nav-item"><i class="fas fa-file-alt"></i> Moderation</a>
            
            <% if(userRole.equalsIgnoreCase("Super Admin")) { %>
                <a href="manage_users.jsp" class="nav-item"><i class="fas fa-users-cog"></i> User Management</a>
            <% } %>

            <a href="../index.jsp" class="nav-item"><i class="fas fa-external-link-alt"></i> Live Site</a>
        </nav>
        
        <a href="../logout.jsp" class="nav-item logout"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </div>

    <div class="main-content">
        <div class="header anim-fade">
            <h1>Control Center</h1>
            <div class="role-badge">
                <i class="fas fa-shield-alt"></i> <%= userRole %> : <%= username %>
            </div>
        </div>

        <% if(request.getParameter("success") != null) { %>
            <div style="background: #d1fae5; color: #065f46; padding: 15px 20px; border-radius: 12px; margin-bottom: 25px; border-left: 4px solid #10b981; font-weight: 600;" class="anim-fade">
                <i class="fas fa-check-circle"></i> <%= request.getParameter("success") %>
            </div>
        <% } %>
        <% if(request.getParameter("error") != null) { %>
            <div style="background: #fee2e2; color: #b91c1c; padding: 15px 20px; border-radius: 12px; margin-bottom: 25px; border-left: 4px solid #ef4444; font-weight: 600;" class="anim-fade">
                <i class="fas fa-exclamation-circle"></i> <%= request.getParameter("error") %>
            </div>
        <% } %>

        <div class="stats-grid anim-fade">
            <div class="stat-card">
                <div class="icon-wrap" style="background: var(--blue-ghost); color: var(--blue-deep);"><i class="fas fa-file-alt"></i></div>
                <div class="number"><%= totalSheets %></div>
                <div class="label">Total Sheets</div>
            </div>
            <div class="stat-card">
                <div class="icon-wrap" style="background: #f0fdf4; color: #16a34a;"><i class="fas fa-folder"></i></div>
                <div class="number"><%= totalCategories %></div>
                <div class="label">Categories</div>
            </div>
            <div class="stat-card">
                <div class="icon-wrap" style="background: #fef2f2; color: #dc2626;"><i class="fas fa-flag"></i></div>
                <div class="number">0</div> <div class="label">Reports Pending</div>
            </div>
        </div>

        <div class="panel-grid">
            <div class="panel anim-fade">
                <h2><i class="fas fa-bullhorn" style="color: var(--blue-mid);"></i> Broadcast Announcement</h2>
                <p style="color: var(--text-3); font-size: 0.9rem; margin-bottom: 20px;">Send a global notification to all users. This will appear on their dashboard.</p>
                
                <form action="../AdminActionServlet" method="post">
                    <input type="hidden" name="action" value="addAnnouncement">
                    <div class="form-group">
                        <textarea name="message" placeholder="Type your announcement here..." required></textarea>
                    </div>
                    <button type="submit" class="btn btn-primary"><i class="fas fa-paper-plane"></i> Publish Now</button>
                </form>
            </div>

            <div class="panel anim-fade" style="display: flex; flex-direction: column;">
                <h2><i class="fas fa-tasks" style="color: var(--indigo);"></i> Moderation</h2>
                <p style="color: var(--text-3); font-size: 0.9rem; margin-bottom: 20px;">Review reported sheets and manage platform content.</p>
                
                <div style="display: flex; flex-direction: column; gap: 15px; margin-top: auto;">
                    <a href="manage_sheets.jsp" class="btn btn-outline" style="justify-content: center;"><i class="fas fa-eye-slash"></i> Hide/Delete Sheets</a>
                    <a href="manage_categories.jsp" class="btn btn-outline" style="justify-content: center;"><i class="fas fa-plus"></i> Add Category</a>
                </div>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', () => {
            const elements = document.querySelectorAll('.anim-fade');
            elements.forEach((el, i) => {
                setTimeout(() => el.classList.add('visible'), i * 120);
            });
        });
    </script>
</body>
</html>