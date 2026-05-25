<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.swansheet.model.User" %>
<%
    User user = (User) session.getAttribute("loggedInUser");
    if (user == null || !"Admin".equalsIgnoreCase(user.getRole())) {
        response.sendRedirect("../login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>SwanSheet - Admin Panel</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        body { font-family: 'Segoe UI', sans-serif; margin: 0; background: #f0f2f5; display: flex; }
        .sidebar { width: 260px; height: 100vh; background: #1a1a2e; color: white; padding: 25px; position: fixed; }
        .main { margin-left: 310px; padding: 30px; width: calc(100% - 310px); }
        .sidebar h2 { color: #00d2ff; letter-spacing: 2px; text-transform: uppercase; margin-bottom: 30px; }
        .nav-link { display: block; color: #adb5bd; text-decoration: none; padding: 12px 0; border-bottom: 1px solid #2d2d44; transition: 0.3s; }
        .nav-link:hover { color: #00d2ff; padding-left: 10px; }
        .header { display: flex; justify-content: space-between; align-items: center; background: white; padding: 15px 30px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.05); }
        .card-grid { display: flex; gap: 25px; margin-top: 30px; }
        .stat-card { background: white; padding: 25px; border-radius: 12px; flex: 1; box-shadow: 0 4px 15px rgba(0,0,0,0.05); border-left: 5px solid #00d2ff; }
        .stat-card h3 { margin: 0; color: #6c757d; font-size: 14px; }
        .stat-card p { margin: 10px 0 0; font-size: 28px; font-weight: bold; color: #1a1a2e; }
        .action-btn { padding: 12px 20px; cursor: pointer; color: white; border: none; border-radius: 6px; font-weight: 600; transition: 0.2s; text-decoration: none; display: inline-block; }
        .btn-dark { background: #1a1a2e; }
        .btn-blue { background: #00d2ff; }
        .logout-btn { background: #ff4757; color: white; padding: 8px 20px; border-radius: 5px; text-decoration: none; font-size: 14px; }
    </style>
</head>
<body>

    <div class="sidebar">
        <h2>SWAN SHEET</h2>
        <p style="font-size: 13px; color: #888;">Logged in as: <b style="color: #00d2ff;"><%= user.getUsername() %></b></p>
        <nav style="margin-top: 40px;">
            <a href="admin_dashboard.jsp" class="nav-link"><i class="fas fa-chart-line"></i> Control Center</a>
            <a href="manage_categories.jsp" class="nav-link"><i class="fas fa-folder"></i> Manage Categories</a>
            <a href="manage_sheets.jsp" class="nav-link"><i class="fas fa-file-code"></i> Manage Sheets</a>
            <a href="manage_cards.jsp" class="nav-link"><i class="fas fa-th-large"></i> Shortcut Cards</a>
            <a href="../login.jsp" class="nav-link" style="color: #ff4757; border: none; margin-top: 50px;"><i class="fas fa-door-open"></i> Logout System</a>
        </nav>
    </div>

    <div class="main">
        <div class="header">
            <h2 style="margin: 0; color: #1a1a2e;">Admin Dashboard</h2>
            <a href="../login.jsp" class="logout-btn">Sign Out</a>
        </div>

        <div class="card-grid">
            <div class="stat-card">
                <h3>TOTAL CATEGORIES</h3>
                <p>6</p>
            </div>
            <div class="stat-card" style="border-left-color: #2ecc71;">
                <h3>TOTAL SHEETS</h3>
                <p>42</p>
            </div>
            <div class="stat-card" style="border-left-color: #f1c40f;">
                <h3>ACTIVE USERS</h3>
                <p><%= user.getUsername().equals("admin") ? "125" : "1" %></p>
            </div>
        </div>

        <div style="background: white; margin-top: 30px; padding: 30px; border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.05);">
            <h3 style="margin-top: 0; color: #1a1a2e;">Quick Management</h3>
            <p style="color: #666;">စီမံခန့်ခွဲလိုသည့် အပိုင်းကို ရွေးချယ်ပါ-</p>
            <div style="display: flex; gap: 15px; margin-top: 20px;">
                <a href="manage_categories.jsp" class="action-btn btn-dark"><i class="fas fa-plus"></i> Add Category</a>
                <a href="manage_sheets.jsp" class="action-btn btn-blue"><i class="fas fa-plus"></i> Add New Sheet</a>
                <a href="manage_cards.jsp" class="action-btn btn-dark" style="background: #2ecc71;"><i class="fas fa-edit"></i> Edit Shortcuts</a>
            </div>
        </div>
    </div>

</body>
</html>