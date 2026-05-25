<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.swansheet.repository.*, com.swansheet.model.*, java.util.List" %>
<%
    // 🌟 Security Check: Super Admin, Admin, Co_Admin အားလုံး ဝင်ခွင့်ရှိသည် 🌟
    String userRole = (String) session.getAttribute("role");
    if (userRole == null || (!userRole.equalsIgnoreCase("Super Admin") && !userRole.equalsIgnoreCase("Admin") && !userRole.equalsIgnoreCase("Co_Admin"))) {
        response.sendRedirect("../login.jsp");
        return;
    }

    SheetRepository sheetRepo = new SheetRepository();
    List<Sheet> allSheets = sheetRepo.getAllSheets();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Sheets | SwanSheet Admin</title>
    
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <link href="https://api.fontshare.com/v2/css?f[]=clash-display@200,300,400,500,600,700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:opsz,wght@9..40,300;9..40,400;9..40,500;9..40,600&display=swap" rel="stylesheet">
    
    <style>
        *, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box; }

        :root {
            /* 🌟 SwanSheet Blue Theme 🌟 */
            --white:         #ffffff;
            --bg:            #f7f8fc;
            --border:        rgba(99, 120, 255, 0.15);
            --blue-deep:     #2563eb;
            --blue-mid:      #3b82f6;
            --text-1:        #0f172a;
            --text-3:        #64748b;
            --radius-lg:     24px;
            --radius-xl:     32px;
            --shadow-md:     0 10px 24px rgba(37,99,235,.08);
        }

        body { 
            background: var(--bg);
            color: var(--text-1);
            font-family: 'DM Sans', sans-serif;
            padding: 40px 5%;
            min-height: 100vh;
        }

        /* ─── 🌟 MESH BACKGROUND (Same as index.jsp) 🌟 ─── */
        .mesh-bg { 
            position: fixed; inset: 0; z-index: -2; 
            background: radial-gradient(ellipse at 10% 10%, rgba(219,234,254,.7) 0%, transparent 60%), 
                        radial-gradient(ellipse at 90% 80%, rgba(224,231,255,.6) 0%, transparent 60%); 
        }

        .back-link {
            display: inline-flex; align-items: center; gap: 10px;
            text-decoration: none; color: var(--text-1);
            font-family: 'Clash Display', sans-serif; font-weight: 700;
            margin-bottom: 30px; transition: 0.3s;
        }
        .back-link:hover { color: var(--blue-mid); transform: translateX(-5px); }

        .admin-hub {
            background: rgba(255, 255, 255, 0.85);
            backdrop-filter: blur(20px);
            border-radius: var(--radius-xl); border: 1px solid var(--border);
            padding: 50px; box-shadow: var(--shadow-md);
            animation: fade-up 0.6s ease both;
        }

        .page-header { font-family: 'Clash Display', sans-serif; font-weight: 800; color: var(--text-1); font-size: 2.2rem; }

        /* ─── TABLE STYLING ─── */
        .table { --bs-table-bg: transparent; border-collapse: separate; border-spacing: 0 12px; }
        .table thead th { 
            border: none; color: var(--text-3); font-size: 0.8rem; 
            text-transform: uppercase; letter-spacing: 1.5px; font-weight: 800; padding: 0 20px 10px 20px;
        }
        .table tbody tr {
            background: white; border-radius: 20px;
            transition: 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            box-shadow: 0 4px 10px rgba(37,99,235,0.04);
        }
        .table tbody tr:hover { transform: translateY(-5px); box-shadow: var(--shadow-md); background: #fff; }
        .table tbody td { 
            vertical-align: middle; border-top: 1px solid var(--border); border-bottom: 1px solid var(--border);
            padding: 22px 20px; color: var(--text-1); font-weight: 600;
        }
        td:first-child { border-left: 1px solid var(--border); border-radius: 20px 0 0 20px; }
        td:last-child { border-right: 1px solid var(--border); border-radius: 0 20px 20px 0; }

        /* Action Buttons */
        .action-btn {
            border: none; width: 42px; height: 42px; border-radius: 12px;
            display: inline-flex; align-items: center; justify-content: center;
            transition: 0.3s; text-decoration: none; font-size: 1rem; cursor: pointer;
        }
        .btn-view { background: rgba(37, 99, 235, 0.08); color: var(--blue-mid); }
        .btn-view:hover { background: var(--blue-mid); color: white; transform: rotate(-10deg); }
        
        .btn-hide { background: #fffbeb; color: #d97706; margin-left: 8px; }
        .btn-hide:hover { background: #f59e0b; color: white; transform: rotate(10deg); }

        .btn-hidden { background: #fee2e2; color: #b91c1c; opacity: 0.6; cursor: not-allowed; margin-left: 8px;}

        /* Modal Custom */
        .modal-content {
            background: white; border-radius: var(--radius-xl); border: none;
            box-shadow: 0 30px 70px rgba(37,99,235,0.15); padding: 20px;
        }
        .modal-header h4 { font-family: 'Clash Display', sans-serif; font-weight: 700; color: var(--text-1); }
        .qv-label { font-size: 0.75rem; text-transform: uppercase; color: var(--text-3); font-weight: 800; letter-spacing: 1px; margin-bottom: 8px; }

        @keyframes fade-up { from { opacity: 0; transform: translateY(30px); } to { opacity: 1; transform: translateY(0); } }
    </style>
</head>
<body>

    <div class="mesh-bg"></div>

    <div class="container-fluid" style="max-width: 1400px; margin: 0 auto;">
        <a href="admin_dashboard.jsp" class="back-link">
            <i class="fas fa-arrow-left"></i> Dashboard
        </a>

        <div class="admin-hub">
            <div class="d-flex justify-content-between align-items-center flex-wrap gap-4 mb-4">
                <div>
                    <h1 class="page-header">Content Repository</h1>
                    <p style="color: var(--text-3); font-weight: 500;">Manage and monitor all community-created cheat sheets.</p>
                </div>
                <div style="background: var(--white); padding: 12px 25px; border-radius: 18px; border: 1.5px solid var(--border); box-shadow: var(--shadow-md);">
                    <span style="font-family:'Clash Display'; font-weight: 800; color: var(--blue-deep); font-size: 1.4rem;"><%= allSheets.size() %></span>
                    <span style="font-size: 0.8rem; color: var(--text-3); font-weight: 700; margin-left: 8px;">TOTAL SHEETS</span>
                </div>
            </div>
            
            <div class="table-responsive">
                <table class="table">
                    <thead>
                        <tr>
                            <th style="width: 80px;">No.</th>
                            <th>Sheet Title</th>
                            <th>Category</th>
                            <th>Author</th>
                            <th>Status</th>
                            <th style="text-align: right;">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% int count = 1; for(Sheet s : allSheets) { 
                            String status = (s.getStatus() != null) ? s.getStatus() : "Active";
                        %>
                        <tr>
                            <td style="color: var(--text-3);">#<%= String.format("%02d", count++) %></td>
                            <td style="font-family:'Clash Display'; font-size: 1.1rem; max-width: 250px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis;">
                                <%= s.getTitle() %>
                            </td>
                            <td>
                                <span class="badge" style="background: rgba(37, 99, 235, 0.08); color: var(--blue-deep); padding: 8px 16px; border-radius: 10px; font-weight: 700;">
                                    Cat ID: <%= s.getCategoryId() %>
                                </span>
                            </td>
                            <td>
                                <div class="d-flex align-items-center gap-2">
                                    <i class="fas fa-user-circle" style="color: var(--blue-mid); font-size: 1.1rem;"></i>
                                    <span style="font-weight: 700;"><%= (s.getCreatedBy() != null) ? s.getCreatedBy() : "Member" %></span>
                                </div>
                            </td>
                            <td>
                                <% if(status.equalsIgnoreCase("Hidden")) { %>
                                    <span class="badge" style="background: #fee2e2; color: #b91c1c; padding: 6px 12px; border-radius: 8px;"><i class="fas fa-eye-slash"></i> Hidden</span>
                                <% } else { %>
                                    <span class="badge" style="background: #d1fae5; color: #065f46; padding: 6px 12px; border-radius: 8px;"><i class="fas fa-check"></i> Active</span>
                                <% } %>
                            </td>
                            <td style="text-align: right;">
                                <div class="d-flex justify-content-end align-items-center">
                                    <button class="action-btn btn-view" 
                                            data-title="<%= s.getTitle() %>"
                                            data-author="<%= s.getCreatedBy() %>"
                                            data-desc="<%= s.getDescription() != null ? s.getDescription() : "No description available." %>"
                                            data-id="<%= s.getId() %>"
                                            onclick="openQuickView(this)" title="Quick View">
                                        <i class="fas fa-eye"></i>
                                    </button>
                                    
                                    <% if(status.equalsIgnoreCase("Active")) { %>
                                        <form action="../AdminActionServlet" method="post" style="margin: 0;" onsubmit="return confirm('Are you sure you want to hide this sheet from the public?');">
                                            <input type="hidden" name="action" value="hideSheet">
                                            <input type="hidden" name="sheetId" value="<%= s.getId() %>">
                                            <button type="submit" class="action-btn btn-hide" title="Hide Sheet">
                                                <i class="fas fa-eye-slash"></i>
                                            </button>
                                        </form>
                                    <% } else { %>
                                        <button type="button" class="action-btn btn-hidden" disabled title="Already Hidden">
                                            <i class="fas fa-ban"></i>
                                        </button>
                                    <% } %>
                                </div>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <div class="modal fade" id="quickViewModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header border-0">
                    <h4 class="modal-title" id="qvTitle">Sheet Details</h4>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body">
                    <div class="d-flex align-items-center gap-2 mb-4">
                        <i class="fas fa-user-circle" style="color: var(--blue-mid);"></i>
                        <span id="qvAuthor" style="font-weight: 700;">Author</span>
                    </div>
                    
                    <div class="qv-label">Description</div>
                    <p id="qvDesc" style="color: var(--text-3); line-height: 1.6;"></p>
                </div>
                <div class="modal-footer border-0">
                    <a href="#" id="qvFullLink" class="btn btn-dark w-100 py-3 rounded-4 fw-bold" style="font-family:'Clash Display'; background: var(--text-1);">
                        Open Full Sheet <i class="fas fa-external-link-alt ms-2"></i>
                    </a>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function openQuickView(btn) {
            document.getElementById('qvTitle').innerText = btn.getAttribute('data-title');
            document.getElementById('qvAuthor').innerText = "By " + btn.getAttribute('data-author');
            document.getElementById('qvDesc').innerText = btn.getAttribute('data-desc');
            document.getElementById('qvFullLink').href = "../view_sheet.jsp?id=" + btn.getAttribute('data-id');

            new bootstrap.Modal(document.getElementById('quickViewModal')).show();
        }
    </script>
</body>
</html>