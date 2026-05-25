<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.swansheet.repository.*, com.swansheet.model.*, java.util.List" %>
<%
    // 🌟 Security Check 🌟
    String userRole = (String) session.getAttribute("role");
    if (userRole == null || (!userRole.equalsIgnoreCase("Super Admin") && !userRole.equalsIgnoreCase("Admin") && !userRole.equalsIgnoreCase("Co_Admin"))) {
        response.sendRedirect("../login.jsp");
        return;
    }
    String username = (String) session.getAttribute("username");

    SheetRepository sheetRepo = new SheetRepository();
    // Sheet အားလုံးကို ဆွဲထုတ်မည် (Deleted မဖြစ်သေးသော အရာများ)
    List<Sheet> allSheets = sheetRepo.getAllSheets();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Content Moderation | SwanSheet</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://api.fontshare.com/v2/css?f[]=clash-display@200,300,400,500,600,700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box; }
        :root {
            --white: #ffffff; --bg: #f7f8fc; --border: rgba(37, 99, 235, 0.15); --border-strong: rgba(37, 99, 235, 0.3);
            --blue-deep: #2563eb; --blue-mid: #3b82f6; --blue-light: #93c5fd; --blue-ghost: #eff6ff; --indigo: #6366f1;
            --text-1: #0f172a; --text-2: #334155; --text-3: #64748b; --radius-lg: 20px; --shadow-md: 0 10px 24px rgba(37,99,235,.08);
        }
        body { background: var(--bg); color: var(--text-1); font-family: 'DM Sans', sans-serif; display: flex; height: 100vh; overflow: hidden; }
        .mesh-bg { position: fixed; inset: 0; z-index: -2; background: radial-gradient(ellipse at 10% 10%, rgba(219,234,254,.7) 0%, transparent 60%), radial-gradient(ellipse at 90% 80%, rgba(224,231,255,.6) 0%, transparent 60%); }
        .sidebar { width: 280px; background: rgba(255, 255, 255, 0.85); backdrop-filter: blur(20px); border-right: 1px solid var(--border); display: flex; flex-direction: column; padding: 40px 25px; box-shadow: 4px 0 15px rgba(0,0,0,0.02); }
        .logo { font-family: 'Clash Display', sans-serif; font-weight: 800; font-size: 1.5rem; color: var(--blue-deep); text-decoration: none; display: flex; align-items: center; gap: 12px; margin-bottom: 40px; }
        .logo i { background: linear-gradient(135deg, var(--blue-mid), var(--blue-deep)); color: white; padding: 10px; border-radius: 12px; font-size: 1.1rem; }
        .nav-item { padding: 14px 20px; color: var(--text-2); text-decoration: none; font-weight: 600; border-radius: 16px; margin-bottom: 8px; display: flex; align-items: center; gap: 15px; transition: 0.3s; font-size: 0.95rem; }
        .nav-item:hover { background: var(--blue-ghost); color: var(--blue-deep); }
        .nav-item.active { background: linear-gradient(135deg, var(--blue-mid), var(--blue-deep)); color: white; box-shadow: 0 10px 20px rgba(37,99,235,0.2); }
        .logout { margin-top: auto; color: #dc2626; border: 1px solid rgba(220, 38, 38, 0.2); }
        .logout:hover { background: #fee2e2; color: #b91c1c; }
        .main-content { flex: 1; padding: 40px 6%; overflow-y: auto; position: relative; }
        .header { margin-bottom: 30px; }
        .header h1 { font-family: 'Clash Display', sans-serif; font-size: 2.2rem; font-weight: 800; }
        
        /* Table Styles */
        .table-container { background: white; border-radius: var(--radius-lg); border: 1px solid var(--border); box-shadow: var(--shadow-md); overflow: hidden; }
        table { width: 100%; border-collapse: collapse; text-align: left; }
        th, td { padding: 16px 20px; border-bottom: 1px solid var(--border); }
        th { background: var(--blue-ghost); color: var(--blue-deep); font-weight: 700; font-size: 0.85rem; text-transform: uppercase; letter-spacing: 0.5px; }
        tr:hover { background: #f8fafc; }
        
        .badge { padding: 6px 12px; border-radius: 50px; font-size: 0.75rem; font-weight: 700; }
        .badge-active { background: #d1fae5; color: #065f46; }
        .badge-hidden { background: #fee2e2; color: #b91c1c; }

        .btn-action { border: none; padding: 8px 15px; border-radius: 8px; font-weight: 600; font-size: 0.8rem; cursor: pointer; transition: 0.2s; display: inline-flex; align-items: center; gap: 5px; text-decoration: none;}
        .btn-warning { background: #fffbeb; color: #b45309; border: 1px solid #fcd34d; }
        .btn-warning:hover { background: #f59e0b; color: white; }
        .btn-view { background: var(--blue-ghost); color: var(--blue-deep); border: 1px solid var(--blue-light); }
        .btn-view:hover { background: var(--blue-deep); color: white; }
    </style>
</head>
<body>

    <div class="mesh-bg"></div>
    <div class="sidebar">
        <a href="admin_dashboard.jsp" class="logo"><i class="fas fa-layer-group"></i> SwanSheet</a>
        <nav style="display: flex; flex-direction: column;">
            <a href="admin_dashboard.jsp" class="nav-item"><i class="fas fa-chart-pie"></i> Overview</a>
            <a href="manage_categories.jsp" class="nav-item"><i class="fas fa-folder-open"></i> Categories</a>
            <a href="manage_sheets.jsp" class="nav-item active"><i class="fas fa-file-alt"></i> Moderation</a>
            <% if(userRole.equalsIgnoreCase("Super Admin")) { %>
                <a href="manage_users.jsp" class="nav-item"><i class="fas fa-users-cog"></i> User Management</a>
            <% } %>
            <a href="../index.jsp" class="nav-item"><i class="fas fa-external-link-alt"></i> Live Site</a>
        </nav>
        <a href="../logout.jsp" class="nav-item logout"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </div>

    <div class="main-content">
        <div class="header">
            <h1>Content Moderation</h1>
            <p style="color: var(--text-3);">Review all cheat sheets, check reports, and hide inappropriate content.</p>
        </div>

        <div class="table-container">
            <table>
                <thead>
                    <tr>
                        <th>Sheet Title</th>
                        <th>Author</th>
                        <th>Stats</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (allSheets != null && !allSheets.isEmpty()) { 
                        for (Sheet s : allSheets) { 
                            String status = (s.getStatus() != null) ? s.getStatus() : "Active";
                    %>
                    <tr>
                        <td style="font-weight: 700; color: var(--text-1); max-width: 250px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">
                            <%= s.getTitle() %>
                        </td>
                        <td style="font-weight: 500; color: var(--text-3);"><i class="fas fa-user-circle"></i> <%= s.getCreatedBy() %></td>
                        <td style="font-size: 0.85rem; color: var(--text-3); font-weight: 600;">
                            <span style="margin-right: 10px;"><i class="fas fa-eye" style="color: var(--blue-mid);"></i> <%= s.getViewCount() %></span>
                            <span><i class="fas fa-fire" style="color: #f97316;"></i> <%= s.getLikeCount() %></span>
                        </td>
                        <td>
                            <% if(status.equalsIgnoreCase("Hidden")) { %>
                                <span class="badge badge-hidden"><i class="fas fa-eye-slash"></i> Hidden</span>
                            <% } else { %>
                                <span class="badge badge-active"><i class="fas fa-globe"></i> Active</span>
                            <% } %>
                        </td>
                        <td style="display: flex; gap: 8px;">
                            <a href="../view_sheet.jsp?id=<%= s.getId() %>" target="_blank" class="btn-action btn-view">
                                <i class="fas fa-external-link-alt"></i> View
                            </a>
                            
                            <% if(status.equalsIgnoreCase("Active")) { %>
                                <form action="../AdminActionServlet" method="post" onsubmit="return confirm('Are you sure you want to hide this sheet from the public?');" style="margin: 0;">
                                    <input type="hidden" name="action" value="hideSheet">
                                    <input type="hidden" name="sheetId" value="<%= s.getId() %>">
                                    <button type="submit" class="btn-action btn-warning"><i class="fas fa-eye-slash"></i> Hide</button>
                                </form>
                            <% } %>
                        </td>
                    </tr>
                    <% } } else { %>
                        <tr><td colspan="5" style="text-align: center; color: var(--text-3); padding: 30px;">No sheets found in the database.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>