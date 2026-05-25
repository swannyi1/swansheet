<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.swansheet.repository.*, com.swansheet.model.*, java.util.List" %>
<%
    SheetRepository sheetRepo = new SheetRepository();
    CategoryRepository catRepo = new CategoryRepository();

    String catIdParam = request.getParameter("category");
    List<Sheet> allSheets;
    if (catIdParam != null) {
        allSheets = sheetRepo.getSheetsByCategory(Integer.parseInt(catIdParam));
    } else {
        allSheets = sheetRepo.getAllSheets();
    }

    List<Category> categories = catRepo.getAllCategories();
    boolean isLoggedIn = (session.getAttribute("userId") != null);
    String username = (String) session.getAttribute("username");
    String userRole = (String) session.getAttribute("role");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Explore | SwanSheet</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <link href="https://api.fontshare.com/v2/css?f[]=clash-display@200,300,400,500,600,700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:opsz,wght@9..40,300;9..40,400;9..40,500;9..40,600&display=swap" rel="stylesheet">

    <style>
        *, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box; }

        :root {
            --white:         #ffffff;
            --bg:            #f7f8fc;
            --surface:       #ffffff;
            --surface-2:     #f0f4ff;
            --border:        rgba(99, 120, 255, 0.12);
            --border-strong: rgba(99, 120, 255, 0.22);
            --blue-deep:     #2563eb;
            --blue-mid:      #3b82f6;
            --blue-pale:     #dbeafe;
            --blue-ghost:    #eff6ff;
            --indigo:        #6366f1;
            --sky:           #0ea5e9;
            --text-1:        #0f172a;
            --text-2:        #334155;
            --text-3:        #64748b;
            --text-4:        #94a3b8;
            --radius-sm: 12px;
            --radius-md: 18px; --radius-lg: 28px; --radius-xl: 36px;
        }

        html { scroll-behavior: smooth; }
        body {
            background: var(--bg);
            color: var(--text-1);
            font-family: 'DM Sans', sans-serif;
            overflow-x: hidden;
            line-height: 1.6;
        }

        /* ─── MESH BACKGROUND ─── */
        .mesh-bg { position: fixed; inset: 0; z-index: -2; background: radial-gradient(ellipse 80% 60% at 10% 10%, rgba(219,234,254,.7) 0%, transparent 60%), radial-gradient(ellipse 60% 50% at 90% 80%, rgba(224,231,255,.6) 0%, transparent 60%), radial-gradient(ellipse 50% 40% at 50% 50%, rgba(240,249,255,.4) 0%, transparent 70%), #f7f8fc; }
        .mesh-orb { position: fixed; border-radius: 50%; filter: blur(70px); z-index: -1; animation: orb-float 20s ease-in-out infinite; opacity: 0.5; }
        .orb-1 { width: 500px; height: 500px; background: radial-gradient(#bfdbfe, transparent); top: -150px; left: -100px; }
        .orb-2 { width: 400px; height: 400px; background: radial-gradient(#c7d2fe, transparent); bottom: -100px; right: -80px; }
        @keyframes orb-float { 0%,100%{opacity:.5;transform:translate(0,0) scale(1)} 33%{opacity:.7;transform:translate(30px,-20px) scale(1.05)} 66%{opacity:.4;transform:translate(-20px,30px) scale(.95)} }

        /* ─── NAV ─── */
        nav { position: sticky; top: 0; z-index: 1000; display: flex; justify-content: space-between; align-items: center; padding: 0 6%; height: 68px; background: rgba(255,255,255,.82); backdrop-filter: blur(20px) saturate(180%); border-bottom: 1px solid var(--border); }
        .logo { font-family: 'Clash Display', sans-serif; font-weight: 800; font-size: 1.4rem; color: var(--blue-deep); text-decoration: none; display: flex; align-items: center; gap: 9px; }
        .logo-icon { width: 34px; height: 34px; background: linear-gradient(135deg, var(--blue-mid), var(--indigo)); border-radius: 10px; display: flex; align-items: center; justify-content: center; color: #fff; }
        .nav-links { display: flex; align-items: center; gap: 6px; }
        .nav-links a { color: var(--text-2); text-decoration: none; font-size: .9rem; font-weight: 500; padding: 7px 14px; border-radius: var(--radius-sm); transition: 0.2s; }
        .nav-links a:hover { background: var(--blue-ghost); color: var(--blue-deep); }
        .btn-create { display: inline-flex; align-items: center; gap: 8px; background: linear-gradient(135deg, var(--blue-mid), var(--indigo)); color: #fff !important; padding: 9px 20px; border-radius: var(--radius-sm); font-family: 'Clash Display', sans-serif; font-weight: 700!important; text-decoration: none; transition: 0.25s; margin-left: 6px; box-shadow: 0 4px 14px rgba(37,99,235,.2); }

        /* ─── HERO BANNER ─── */
        .page-hero { padding: 80px 6% 40px; max-width: 1280px; margin: 0 auto; display: flex; align-items: flex-end; justify-content: space-between; gap: 24px; flex-wrap: wrap; }
        .page-badge { display: inline-flex; align-items: center; gap: 7px; background: var(--blue-ghost); color: var(--blue-deep); font-size: .8rem; font-weight: 600; padding: 6px 14px; border-radius: 50px; margin-bottom: 16px; font-family: 'DM Sans', sans-serif; }
        .page-title { font-family: 'Clash Display', sans-serif; font-weight: 800; font-size: clamp(2.2rem, 4vw, 3.5rem); letter-spacing: -1px; color: var(--text-1); line-height: 1.1; }
        .gradient-text { background: linear-gradient(135deg, var(--blue-deep), var(--indigo), var(--sky)); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }

        /* ─── SIDEBAR & LAYOUT ─── */
        .explore-layout { max-width: 1280px; margin: 0 auto 80px; padding: 0 6%; display: grid; grid-template-columns: 260px 1fr; gap: 40px; align-items: start; }
        @media (max-width: 960px) { .explore-layout { grid-template-columns: 1fr; } }

        .sidebar { position: sticky; top: 88px; background: var(--white); border: 1.5px solid var(--border); border-radius: var(--radius-xl); padding: 30px 22px; box-shadow: 0 4px 10px rgba(0,0,0,0.03); transition: 0.3s; }
        .sidebar:hover { box-shadow: 0 10px 20px rgba(0,0,0,0.04); transform: translateY(-2px); }
        .sidebar-title { font-family: 'Clash Display', sans-serif; font-weight: 700; font-size: 1.1rem; color: var(--text-1); margin-bottom: 20px; border-bottom: 1px solid var(--border); padding-bottom: 12px; }

        .cat-link { display: flex; align-items: center; gap: 12px; padding: 12px 16px; color: var(--text-3); text-decoration: none; border-radius: var(--radius-sm); margin-bottom: 6px; font-weight: 600; transition: 0.2s; }
        .cat-link:hover { color: var(--blue-deep); background: var(--blue-ghost); }
        .cat-link.active { background: linear-gradient(135deg, var(--blue-ghost), #e0e7ff); color: var(--blue-deep); box-shadow: 0 4px 10px rgba(0,0,0,0.03); }
        .cat-dot { width: 8px; height: 8px; border-radius: 50%; background: var(--blue-pale); transition: 0.3s; }
        .cat-link.active .cat-dot { background: var(--blue-mid); transform: scale(1.2); }

        /* ─── 🌟 ကဒ်ပြားပါ ရှယ်လှုပ်မည့် SHEET CARD 🌟 ─── */
        .sheet-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(300px, 1fr)); gap: 24px; }
        
        .sheet-card { 
            background: var(--white); 
            border: 1.5px solid var(--border); 
            border-radius: var(--radius-lg); 
            padding: 30px; 
            text-decoration: none; color: inherit; display: flex; flex-direction: column; 
            box-shadow: 0 4px 10px rgba(0,0,0,0.03); position: relative; overflow: hidden; 
            
            /* 🌟 ကဒ်ပြားကိုယ်တိုင် Spring လို ခုန်ထွက်လာရန် (Bouncy Effect) */
            transition: all 0.5s cubic-bezier(0.34, 1.8, 0.64, 1); 
        }
        
        /* 🌟 Mouse တင်လိုက်လျှင် ကဒ်ပြားပါ အပေါ်မြောက်တက်ပြီး ဘယ်ညာလှုပ်သွားမည် (Rotate & Scale) */
        .sheet-card:hover { 
            transform: translateY(-12px) scale(1.03) rotate(-2deg); 
            box-shadow: 0 20px 40px rgba(37,99,235,0.15); 
            border-color: var(--blue-mid); 
        }
        
        .card-icon { 
            width: 52px; height: 52px; border-radius: 16px; 
            display: flex; align-items: center; justify-content: center; 
            font-size: 1.3rem; margin-bottom: 20px; box-shadow: 0 4px 10px rgba(37,99,235,.1); 
            
            transition: transform 0.5s cubic-bezier(0.34, 1.8, 0.64, 1); 
        }
        
        /* 🌟 Icon လေးက ဆန့်ကျင်ဘက်သို့ လှည့်ပြီး လှုပ်မည် */
        .sheet-card:hover .card-icon { 
            transform: rotate(12deg) scale(1.2); 
        }

        .card-title { font-family: 'Clash Display', sans-serif; font-weight: 700; font-size: 1.15rem; color: var(--text-1); margin-bottom: 10px; }
        .card-desc { font-size: .9rem; color: var(--text-3); line-height: 1.6; margin-bottom: 24px; flex: 1; }

        .card-footer { display: flex; justify-content: space-between; align-items: center; border-top: 1px solid var(--border); padding-top: 18px; font-size: .85rem; font-weight: 600; color: var(--text-2); }
        
        .card-stats { display: flex; gap: 12px; align-items: center; font-size: 0.8rem; color: var(--text-3); font-weight: 600; }
        .card-stats i { margin-right: 4px; }

        .author-avatar { width: 28px; height: 28px; border-radius: 50%; background: linear-gradient(135deg, var(--blue-mid), var(--indigo)); display: flex; align-items: center; justify-content: center; color: #fff; font-size: .7rem; margin-right: 8px; }

        footer { padding: 40px; background: var(--white); border-top: 1px solid var(--border); text-align: center; color: var(--text-4); font-size: .85rem; }
        
        .anim-fade { opacity: 0; transform: translateY(20px); transition: opacity 0.6s, transform 0.6s; }
        .anim-fade.visible { opacity: 1; transform: translateY(0); }
    </style>
</head>
<body>

    <div class="mesh-bg"></div>
    <div class="mesh-orb orb-1"></div>
    <div class="mesh-orb orb-2"></div>

    <nav>
        <a href="index.jsp" class="logo"><div class="logo-icon"><i class="fas fa-layer-group"></i></div> SwanSheet</a>
        <div class="nav-links">
            <a href="index.jsp">Home</a>
            <% if (isLoggedIn) { %>
                <a href="user_dashboard.jsp" style="font-weight:700; color:var(--blue-deep);"><i class="fas fa-user-circle"></i> <%= username %></a>
                <a href="logout.jsp" style="opacity:0.6;">Logout</a>
                <a href="create_sheet.jsp" class="btn-create">Create</a>
            <% } else { %>
                <a href="login.jsp">Login</a>
                <a href="register.jsp">Register</a>
                <a href="login.jsp" class="btn-create">Create</a>
            <% } %>
        </div>
    </nav>

    <div class="page-hero anim-fade">
        <div>
            <div class="page-badge">Community Knowledge Base</div>
            <h1 class="page-title">Explore <span class="gradient-text">All Sheets</span></h1>
        </div>
        <div style="background: white; padding: 15px 25px; border-radius: 20px; border: 1.5px solid var(--border-strong); box-shadow: 0 4px 10px rgba(0,0,0,0.03);">
            <div style="font-family:'Clash Display'; font-size: 1.8rem; font-weight: 800; color: var(--blue-deep);"><%= allSheets.size() %></div>
            <div style="font-size: .75rem; color: var(--text-4); font-weight: 600;">Sheets Found</div>
        </div>
    </div>

    <div class="explore-layout">
        <aside class="sidebar anim-fade">
            <div class="sidebar-title">Categories</div>
            <a href="explore.jsp" class="cat-link <%= catIdParam == null ? "active" : "" %>">
                <div class="cat-dot"></div> All Topics
            </a>
            <% for (Category c : categories) { %>
            <a href="explore.jsp?category=<%= c.getId() %>" class="cat-link <%= (catIdParam != null && catIdParam.equals(String.valueOf(c.getId()))) ? "active" : "" %>">
                <div class="cat-dot"></div> <%= c.getName() %>
            </a>
            <% } %>
        </aside>

        <section class="content-area">
            <div class="sheet-grid">
                <% if (allSheets == null || allSheets.isEmpty()) { %>
                    <div style="grid-column: 1/-1; text-align: center; padding: 60px;">
                        <i class="fas fa-folder-open" style="font-size: 3rem; color: var(--blue-pale); margin-bottom: 20px;"></i>
                        <h3 style="font-family:'Clash Display';">No sheets here yet</h3>
                    </div>
                <% } else {
                    for (Sheet s : allSheets) { 
                        // 🎨 Database က အရောင်ကို ယူပါမယ်
                        String themeColor = (s.getColor() != null) ? s.getColor() : "#2563eb";
                    %>
                <a href="view_sheet.jsp?id=<%= s.getId() %>" class="sheet-card anim-fade" style="border-left: 5px solid <%= themeColor %>;">
                    <div class="card-icon" style="background: <%= themeColor %>15; color: <%= themeColor %>;"><i class="fas fa-file-code"></i></div>
                    <div class="card-title"><%= s.getTitle() %></div>
                    <div class="card-desc"><%= s.getDescription() != null ? s.getDescription() : "Explore high-quality guides from SwanSheet community." %></div>
                    
                    <div class="card-footer">
                        <div style="display:flex; align-items:center;">
                            <div class="author-avatar"><%= s.getCreatedBy() != null ? s.getCreatedBy().substring(0,1).toUpperCase() : "M" %></div>
                            <%= s.getCreatedBy() != null ? s.getCreatedBy() : "Member" %>
                        </div>
                        <div class="card-stats" style="color: <%= themeColor %>;">
                            <span><i class="fas fa-eye"></i> <%= s.getViewCount() %></span>
                            <span><i class="fas fa-thumbs-up"></i> <%= s.getLikeCount() %></span>
                            <span><i class="fas fa-star" style="color: #f59e0b;"></i> <%= String.format("%.1f", s.getAverageRating()) %></span>
                        </div>
                    </div>
                </a>
                <% } } %>
            </div>
        </section>
    </div>

    <footer><p>&copy; 2026 <strong>SwanSheet</strong> · Seamless Learning Experience</p></footer>

    <script>
        const observer = new IntersectionObserver((entries) => {
            entries.forEach((entry, i) => {
                if (entry.isIntersecting) {
                    setTimeout(() => entry.target.classList.add('visible'), i * 60);
                    observer.unobserve(entry.target);
                }
            });
        }, { threshold: 0.1 });
        document.querySelectorAll('.anim-fade').forEach(el => observer.observe(el));
    </script>
</body>
</html>