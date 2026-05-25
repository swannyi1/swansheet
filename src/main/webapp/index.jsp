<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.swansheet.repository.*, com.swansheet.model.*, java.util.List" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    String username = (String) session.getAttribute("username");
    String userRole = (String) session.getAttribute("role");
    boolean isLoggedIn = (userId != null);

    List<Category> categories = null;
    List<Sheet> trendingSheets = null;
    String announcement = null; 

    try {
        CategoryRepository catRepo = new CategoryRepository();
        SheetRepository sheetRepo = new SheetRepository();
        categories = catRepo.getAllCategories();
        trendingSheets = sheetRepo.getTrendingSheets();
        announcement = sheetRepo.getLatestAnnouncement();
    } catch (Exception e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SwanSheet | Ultimate Cheat Sheet Hub</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://api.fontshare.com/v2/css?f[]=clash-display@200,300,400,500,600,700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">

    <style>
        *, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box; }
        :root {
            --white: #ffffff; --bg: #f7f8fc; --surface-2: #f0f4ff;
            --border: rgba(99, 120, 255, 0.12); --border-strong: rgba(99, 120, 255, 0.22);
            --blue-deep: #2563eb; --blue-mid: #3b82f6; --blue-light: #93c5fd;
            --blue-pale: #dbeafe; --blue-ghost: #eff6ff; --indigo: #6366f1; --sky: #0ea5e9;
            --text-1: #0f172a; --text-2: #334155; --text-3: #64748b; --text-4: #94a3b8;
            --shadow-sm: 0 4px 10px rgba(37,99,235,.05);
            --shadow-md: 0 10px 24px rgba(37,99,235,.08);
            --shadow-xl: 0 24px 60px rgba(37,99,235,.15);
            --radius-sm: 12px; --radius-md: 16px; --radius-lg: 24px; --radius-xl: 32px;
        }
        html { scroll-behavior: smooth; }
        body { background: var(--bg); color: var(--text-1); font-family: 'DM Sans', sans-serif; overflow-x: hidden; line-height: 1.6; }
        body.loading { overflow: hidden; height: 100vh; }

        #intro-preloader { 
            position: fixed; inset: 0; z-index: 999999; background: var(--bg); 
            display: flex; justify-content: center; align-items: center; 
            transition: transform 0.8s cubic-bezier(0.77, 0, 0.175, 1);
            overflow: hidden; perspective: 1800px; 
        }
        .preloader-hidden { transform: translateY(-100%); }
        .spiral-scene { position: relative; width: 100vw; height: 100vh; display: flex; justify-content: center; align-items: center; transform-style: preserve-3d; }
        
        .spiral-card {
            position: absolute; width: 340px; height: 200px; border-radius: 24px;
            box-shadow: -15px 15px 35px rgba(37,99,235,0.15), inset 0 0 0 1.5px rgba(255,255,255,0.6);
            display: flex; flex-direction: column; justify-content: space-between; padding: 25px;
            --tz: 0px; --tx: 0px; --ty: 0px; --delay: 0s;
            animation: sp-enter 1.5s cubic-bezier(0.2, 0.8, 0.2, 1) var(--delay) forwards,
                       sp-float 4s ease-in-out calc(var(--delay) + 1.5s) infinite alternate;
            opacity: 0;
        }
        .spiral-card::before { content:''; width:40px; height:40px; border-radius:12px; background:rgba(255,255,255,0.8); display:block; }
        .spiral-card::after { content:''; width:60%; height:12px; border-radius:10px; background:rgba(255,255,255,0.5); display:block; }
        
        .s-card-1 { --tx: -400px; --ty: 200px; --tz: -800px; --delay: 0.1s; background: linear-gradient(135deg, #1e3a8a, #3b82f6); z-index: 1; }
        .s-card-2 { --tx: -280px; --ty: 150px; --tz: -600px; --delay: 0.2s; background: rgba(255,255,255,0.9); backdrop-filter: blur(10px); z-index: 2; }
        .s-card-3 { --tx: -160px; --ty: 100px; --tz: -400px; --delay: 0.3s; background: linear-gradient(135deg, #ea580c, #f43f5e); z-index: 3; }
        .s-card-4 { --tx: -40px;  --ty: 50px;  --tz: -200px; --delay: 0.4s; background: rgba(255,255,255,0.95); backdrop-filter: blur(10px); z-index: 4; }
        .s-card-5 { --tx: 80px;   --ty: 0px;   --tz: 0px;    --delay: 0.5s; background: linear-gradient(135deg, #0284c7, #38bdf8); z-index: 5; }
        .s-card-6 { --tx: 200px;  --ty: -50px; --tz: 200px;  --delay: 0.6s; background: rgba(255,255,255,0.9); backdrop-filter: blur(10px); z-index: 6; }
        .s-card-7 { --tx: 320px;  --ty: -100px;--tz: 400px;  --delay: 0.7s; background: linear-gradient(135deg, #7c3aed, #a855f7); z-index: 7; }
        .s-card-8 { --tx: 440px;  --ty: -150px;--tz: 600px;  --delay: 0.8s; background: rgba(255,255,255,0.85); backdrop-filter: blur(10px); z-index: 8; }

        @keyframes sp-enter { 0% { opacity:0; transform: translate3d(calc(var(--tx) - 400px), calc(var(--ty) + 300px), calc(var(--tz) - 800px)) rotateX(75deg) rotateZ(-60deg) scale(0.3); } 100% { opacity:1; transform: translate3d(var(--tx), var(--ty), var(--tz)) rotateX(55deg) rotateZ(-35deg) scale(1); } }
        @keyframes sp-float { 0% { transform: translate3d(var(--tx), var(--ty), var(--tz)) rotateX(55deg) rotateZ(-35deg); } 100% { transform: translate3d(var(--tx), calc(var(--ty) - 25px), var(--tz)) rotateX(58deg) rotateZ(-35deg); } }

        .pre-logo { position: absolute; z-index: 50; display: flex; align-items: center; gap: 24px; font-family: 'Clash Display', sans-serif; font-size: clamp(3.5rem, 6vw, 5.5rem); font-weight: 800; color: var(--text-1); background: rgba(255, 255, 255, 0.9); backdrop-filter: blur(20px); padding: 25px 50px; border-radius: 40px; box-shadow: 0 30px 60px rgba(37,99,235,0.25), inset 0 0 0 2px rgba(255,255,255,1); animation: logo-burst 1.5s cubic-bezier(0.34, 1.56, 0.64, 1) 1.2s both; }
        .pre-logo-icon { width: 90px; height: 90px; border-radius: 24px; background: linear-gradient(135deg, var(--blue-mid), var(--indigo)); color: white; display: center; justify-content: center; align-items: center; font-size: 3rem; box-shadow: 0 15px 35px rgba(37,99,235,0.4); }
        @keyframes logo-burst { 0% { opacity: 0; transform: translateZ(-800px) scale(0.2); filter: blur(20px); } 60% { transform: translateZ(150px) scale(1.1); filter: blur(0px); } 100% { opacity: 1; transform: translateZ(100px) scale(1); } }

        .mesh-bg { position:fixed; inset:0; z-index:-4; background: radial-gradient(ellipse at 10% 10%, rgba(219,234,254,.7) 0%, transparent 60%), radial-gradient(ellipse at 90% 80%, rgba(224,231,255,.6) 0%, transparent 60%); }
        .sheets-container { position: fixed; inset: 0; z-index: -3; overflow: hidden; perspective: 1200px; }
        .sheet-element { position: absolute; border-radius: 8px; box-shadow: var(--shadow-sm); animation: fly linear infinite; opacity: 0; }
        @keyframes fly { 0%{transform: translate3d(var(--sx), var(--sy), -300px) rotate(0deg); opacity:0;} 10%, 90%{opacity:0.15;} 100%{transform: translate3d(var(--ex), var(--ey), 400px) rotate(360deg); opacity:0;} }
        .s-1 { --sx: 10vw; --sy: 110vh; --ex: 5vw; --ey: -20vh; width: 60px; height: 90px; background: rgba(37,99,235,0.1); animation-duration: 25s; animation-delay: 1s; }
        .s-2 { --sx: 80vw; --sy: 120vh; --ex: 85vw; --ey: -10vh; width: 80px; height: 120px; background: rgba(99,102,241,0.12); animation-duration: 30s; animation-delay: 5s; }
        .s-3 { --sx: 40vw; --sy: 105vh; --ex: 35vw; --ey: -30vh; width: 50px; height: 75px; background: rgba(37,99,235,0.08); animation-duration: 22s; animation-delay: 8s; }
        .s-4 { --sx: 90vw; --sy: 115vh; --ex: 95vw; --ey: -15vh; width: 70px; height: 105px; background: rgba(99,102,241,0.1); animation-duration: 28s; animation-delay: 12s; }
        .s-5 { --sx: 20vw; --sy: 130vh; --ex: 25vw; --ey: -25vh; width: 90px; height: 135px; background: rgba(37,99,235,0.15); animation-duration: 35s; animation-delay: 15s; }

        .noti-wrapper { position: relative; display: inline-block; margin: 0 10px; }
        .noti-bell { color: var(--text-3); font-size: 1.3rem; cursor: pointer; position: relative; padding: 8px; text-decoration: none; display: flex; align-items: center; transition: 0.3s;}
        .noti-bell:hover { color: var(--blue-deep); }
        .noti-badge { position: absolute; top: 0px; right: 0px; background: #ef4444; color: white; font-size: 0.65rem; font-weight: bold; width: 18px; height: 18px; border-radius: 50%; display: flex; align-items: center; justify-content: center; border: 2px solid white; box-shadow: 0 2px 4px rgba(239,68,68,0.3); transition: 0.2s; }
        .noti-badge.hidden { display: none !important; }
        .noti-dropdown { display: none; position: absolute; top: 50px; right: -20px; background: white; border-radius: 16px; box-shadow: 0 15px 40px rgba(37,99,235,0.15); width: 340px; z-index: 1000; border: 1px solid var(--border); overflow: hidden; animation: fade-in 0.2s cubic-bezier(0.2, 0.8, 0.2, 1); transform-origin: top right; }
        .noti-dropdown.show { display: block; }
        .noti-header { background: var(--blue-ghost); padding: 16px 20px; font-weight: 800; font-family: 'Clash Display', sans-serif; color: var(--blue-deep); border-bottom: 1px solid var(--border); display: flex; align-items: center; gap: 10px; font-size: 1.1rem; }
        .noti-body { padding: 22px 20px; font-size: 0.95rem; color: var(--text-2); line-height: 1.6; }
        @keyframes fade-in { from { opacity: 0; transform: scale(0.95) translateY(-10px); } to { opacity: 1; transform: scale(1) translateY(0); } }

        nav { position:sticky; top:0; z-index:1000; display:flex; justify-content:space-between; align-items:center; padding:0 6%; height:68px; background:rgba(255,255,255,.8); backdrop-filter:blur(20px); border-bottom:1px solid var(--border); box-shadow:var(--shadow-sm); }
        .logo { font-family:'Clash Display',sans-serif; font-weight:800; font-size:1.4rem; color:var(--blue-deep); text-decoration:none; display:flex; align-items:center; gap:9px; }
        .logo-icon { width:34px; height:34px; background:linear-gradient(135deg,var(--blue-mid),var(--indigo)); border-radius:10px; display:flex; justify-content:center; align-items:center; color:#fff; font-size:.85rem; }
        .nav-links { display:flex; align-items:center; gap:8px; }
        .nav-links a { color:var(--text-2); text-decoration:none; font-size:.9rem; font-weight:600; padding:8px 16px; border-radius:var(--radius-sm); transition:0.2s; }
        .nav-links a:hover { background:var(--blue-ghost); color:var(--blue-deep); }
        .btn-create { background:linear-gradient(135deg,var(--blue-mid),var(--indigo)); color:#fff!important; font-weight:700!important; box-shadow:0 4px 14px rgba(37,99,235,.28); display: inline-flex; align-items: center; gap: 8px;}
        .btn-admin { background: #fee2e2; color: #b91c1c !important; font-weight: 700 !important; display: inline-flex; align-items: center; gap: 8px; border: 1px solid #fca5a5; }
        .btn-admin:hover { background: #fecaca; color: #991b1b !important; }

        .hero { padding:90px 6% 70px; display:grid; grid-template-columns:1fr 1fr; gap:60px; align-items:center; max-width:1280px; margin:0 auto; }
        .hero-left { animation:fade-up .7s ease both; }
        .hero-badge { display:inline-flex; align-items:center; gap:7px; background:var(--blue-ghost); border:1px solid var(--blue-pale); color:var(--blue-deep); font-size:.8rem; font-weight:600; padding:6px 14px; border-radius:50px; margin-bottom:24px; }
        .hero-title { font-family:'Clash Display',sans-serif; font-size:clamp(2.4rem, 4.5vw, 3.8rem); font-weight:800; line-height:1.1; margin-bottom:20px; color:var(--text-1); }
        .gradient-text { background:linear-gradient(135deg,var(--blue-deep),var(--indigo),var(--sky)); -webkit-background-clip:text; -webkit-text-fill-color:transparent; }
        .hero-desc { font-size:1.05rem; color:var(--text-3); max-width:440px; margin-bottom:36px; line-height:1.75; }
        .btn-primary { display:inline-flex; align-items:center; gap:9px; background:linear-gradient(135deg,var(--blue-mid),var(--indigo)); color:#fff; padding:14px 28px; border-radius:var(--radius-md); font-weight:600; box-shadow:var(--shadow-md); text-decoration:none; transition:0.25s; }
        .btn-primary:hover { transform:translateY(-2px); box-shadow:var(--shadow-xl); }

        .hero-right { position:relative; height:480px; animation:fade-up .7s .15s ease both; display: flex; justify-content: center; align-items: center; }
        .glow-orb { position: absolute; width: 380px; height: 380px; background: radial-gradient(circle, rgba(15, 23, 42, 0.8) 0%, rgba(15, 23, 42, 0) 70%); border-radius: 50%; z-index: 1; }
        #hero-particle-canvas { position: absolute; z-index: 2; width: 100%; height: 100%; top: 0; left: 0; cursor: crosshair; }

        .search-section { max-width:680px; margin:0 auto; padding:0 20px 60px; }
        .search-wrap { display:flex; align-items:center; background:var(--white); border-radius:var(--radius-lg); border:1.5px solid var(--border-strong); box-shadow:var(--shadow-md); overflow:hidden; }
        .search-icon-wrap { padding:0 18px 0 22px; color:var(--blue-mid); }
        .search-bar { flex:1; padding:18px 0; border:none; outline:none; font-family:inherit; font-size:.97rem; font-weight:500; color:var(--text-1); background:transparent; }
        
        .stats-bar { display:flex; justify-content:center; gap:60px; padding:30px 20px 60px; max-width:800px; margin:0 auto; }
        .stat-num { font-family:'Clash Display',sans-serif; font-size:2.2rem; font-weight:800; background:linear-gradient(135deg,var(--blue-deep),var(--indigo)); -webkit-background-clip:text; -webkit-text-fill-color:transparent; }
        .stat-label { font-size:.85rem; color:var(--text-4); font-weight:600; margin-top:2px; }

        .container { max-width:1280px; margin:0 auto; padding:0 6% 80px; }
        .section-head { display:flex; justify-content:space-between; align-items:flex-end; margin-bottom:32px; }
        .section-title { font-family:'Clash Display',sans-serif; font-size:1.8rem; font-weight:800; color:var(--text-1); }

        .trending-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 60px 30px; margin-bottom: 90px; padding-top: 30px; }
        .trending-scene { position: relative; height: 250px; perspective: 1200px; width: 100%; max-width: 320px; margin: 0 auto; }
        .t-card-wrapper { position: absolute; inset: 0; transform-style: preserve-3d; animation: t-card-float 6s ease-in-out infinite; }
        
        .t-card-main {
            position: absolute; inset: 0; background: rgba(255, 255, 255, 0.85); backdrop-filter: blur(12px);
            border-radius: var(--radius-xl); padding: 24px; text-decoration: none; color: inherit;
            display: flex; flex-direction: column; z-index: 3;
            box-shadow: var(--shadow-md), inset 0 0 0 1px rgba(255,255,255,0.5);
            border: 1px solid var(--border-strong); transform-origin: center center; transition: transform 1s cubic-bezier(0.25, 1, 0.5, 1), box-shadow 0.5s;
        }

        .t-card-back { position: absolute; top: 15px; left: -10px; right: -10px; bottom: -15px; border-radius: var(--radius-lg); z-index: 1; opacity: 0.6; transition: transform 1s cubic-bezier(0.25, 1, 0.5, 1), opacity 0.5s; }
        .trending-scene:hover .t-card-main { transform: translateY(-20px) rotateY(360deg) scale(1.05); box-shadow: 0 30px 60px rgba(37,99,235,.2), 0 0 0 2px var(--blue-light); }
        .trending-scene:hover .t-card-back { transform: translateY(10px) rotateY(360deg) scale(1.02); opacity: 0.2; }

        .t-pill {
            position: absolute; display: flex; align-items: center; gap: 6px; background: var(--white);
            border: 1px solid var(--border); border-radius: 50px; padding: 6px 14px;
            font-size: 0.8rem; font-weight: 700; color: var(--text-2); box-shadow: var(--shadow-md); z-index: 4; white-space: nowrap; transition: transform 0.5s;
        }
        .trending-scene:hover .t-pill { transform: scale(1.1); } 
        
        .t-pill-1 { top: -15px; left: -10px; animation: pill-1 5s ease-in-out infinite; }
        .t-pill-2 { bottom: 30px; right: -15px; animation: pill-2 6s ease-in-out infinite; }
        .t-pill-3 { bottom: -15px; left: 15px; animation: pill-3 5.5s ease-in-out infinite; }

        @keyframes t-card-float { 0%, 100% { transform: translateY(0) rotateX(3deg) rotateY(-3deg); } 50% { transform: translateY(-15px) rotateX(6deg) rotateY(-6deg); } }
        @keyframes pill-1 { 0%,100%{transform:translateY(0)} 50%{transform:translateY(-10px)} }
        @keyframes pill-2 { 0%,100%{transform:translateY(0)} 50%{transform:translateY(10px)} }
        @keyframes pill-3 { 0%,100%{transform:translateY(0)} 50%{transform:translateY(-8px)} }

        .card-icon-wrap { width:46px; height:46px; border-radius:12px; display:flex; align-items:center; justify-content:center; font-size:1.2rem; margin-bottom:12px; }
        .card-title { font-family:'Clash Display',sans-serif; font-weight:700; font-size:1.1rem; color:var(--text-1); margin-bottom:5px; }
        .card-desc { font-size:0.85rem; color:var(--text-3); flex:1; display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; overflow:hidden; }

        .search-grid { display:grid; grid-template-columns:repeat(auto-fill, minmax(300px, 1fr)); gap:22px; margin-bottom:70px; }
        .search-card { background:var(--white); border-radius:var(--radius-lg); padding:24px; text-decoration:none; display:flex; flex-direction:column; border:1.5px solid var(--border); box-shadow:var(--shadow-sm); transition:all .3s; }
        .search-card:hover { transform: translateY(-6px); box-shadow:var(--shadow-md); border-color:var(--blue-light); }

        .cat-grid { display:grid; grid-template-columns:repeat(auto-fill, minmax(150px, 1fr)); gap:16px; }
        .cat-card { background:var(--white); border:1.5px solid var(--border); border-radius:var(--radius-md); padding:26px 16px 22px; text-align:center; text-decoration:none; transition:all .3s cubic-bezier(.34,1.56,.64,1); box-shadow:var(--shadow-sm); display:flex; flex-direction:column; align-items:center; gap:12px; }
        .cat-card:hover { transform:translateY(-6px) scale(1.04); border-color:var(--blue-light); box-shadow:var(--shadow-md); }
        .cat-icon-wrap { width:54px; height:54px; border-radius:16px; background:linear-gradient(135deg, var(--blue-ghost), #e0e7ff); display:flex; align-items:center; justify-content:center; color:var(--blue-deep); font-size:1.35rem; transition:transform .3s; }
        .cat-card:hover .cat-icon-wrap { transform:rotate(-8deg) scale(1.15); }
        .cat-name { font-family:'Syne',sans-serif; font-weight:700; font-size:.88rem; color:var(--text-2); }

        footer { padding:36px 6%; background:rgba(255,255,255,0.7); text-align:center; color:var(--text-4); font-size:.85rem; border-top:1px solid var(--border); }

        .anim-fade { opacity:0; transform:translateY(20px); transition: 0.6s; }
        .anim-fade.visible { opacity:1; transform:translateY(0); }

        @media (max-width: 900px) { .hero { grid-template-columns: 1fr; padding-top: 60px; } .hero-right { display: none; } .stats-bar { gap: 30px; } }
        @media (max-width: 600px) { nav { padding: 0 4%; } .hero { padding: 50px 4% 40px; } .container { padding: 0 4% 60px; } .hero h1 { font-size: 2.2rem; } .trending-grid { gap: 40px 20px; } .t-pill-2 { right: -10px; } .pre-logo { flex-direction: column; text-align: center; } }
    </style>
</head>
<body class="loading">

    <div id="intro-preloader">
        <div class="spiral-scene">
            <div class="spiral-card s-card-8"></div><div class="spiral-card s-card-7"></div><div class="spiral-card s-card-6"></div><div class="spiral-card s-card-5"></div>
            <div class="spiral-card s-card-4"></div><div class="spiral-card s-card-3"></div><div class="spiral-card s-card-2"></div><div class="spiral-card s-card-1"></div>
            <div class="pre-logo"><div class="pre-logo-icon"><i class="fas fa-layer-group"></i></div> SwanSheet</div>
        </div>
    </div>

    <div class="mesh-bg"></div>
    <div class="sheets-container">
        <div class="sheet-element s-1"></div><div class="sheet-element s-2"></div><div class="sheet-element s-3"></div><div class="sheet-element s-4"></div><div class="sheet-element s-5"></div>
    </div>

    <nav>
        <a href="index.jsp" class="logo"><div class="logo-icon"><i class="fas fa-layer-group"></i></div> SwanSheet</a>
        <div class="nav-links">
            <a href="explore.jsp">Explore</a>
            <% if(announcement != null && !announcement.trim().isEmpty()) { %>
                <div class="noti-wrapper" id="notiWrapper">
                    <a href="#" class="noti-bell" id="notiBtn">
                        <i class="fas fa-bell"></i>
                        <span class="noti-badge" id="notiBadge">!</span>
                    </a>
                    <div class="noti-dropdown" id="notiDropdown">
                        <div class="noti-header"><i class="fas fa-bullhorn"></i> Announcement</div>
                        <div class="noti-body"><%= announcement %></div>
                    </div>
                </div>
            <% } %>

            <% if(isLoggedIn) { %>
                <% if(userRole != null && (userRole.equalsIgnoreCase("Admin") || userRole.equalsIgnoreCase("Super Admin") || userRole.equalsIgnoreCase("Co_Admin"))) { %>
                    <a href="admin/admin_dashboard.jsp" class="btn-admin"><i class="fas fa-shield-alt"></i> Admin Panel</a>
                <% } %>
                <a href="user_dashboard.jsp" class="user-profile profile-user"><i class="fas fa-user-circle"></i> <%= username %></a>
                <a href="logout.jsp" style="color:var(--text-3);">Logout</a>
            <% } else { %>
                <a href="login.jsp">Login</a>
                <a href="register.jsp">Register</a>
            <% } %>
            <a href="<%= isLoggedIn ? "create_sheet.jsp" : "login.jsp" %>" class="btn-create"><i class="fas fa-plus"></i> Create</a>
        </div>
    </nav>

    <section class="hero">
        <div class="hero-left">
            <div class="hero-badge"><i class="fas fa-bolt" style="margin-right: 5px;"></i> The smartest cheat sheet hub</div>
            <h1 class="hero-title">Learn smarter,<br><span class="gradient-text">not harder.</span></h1>
            <p class="hero-desc">Discover, create and share beautiful cheat sheets. Quick references for developers, students, and curious minds.</p>
            <a href="explore.jsp" class="btn-primary"><i class="fas fa-compass"></i> Explore Sheets</a>
        </div>
        
        <div class="hero-right">
            <div class="glow-orb"></div>
            <canvas id="hero-particle-canvas"></canvas>
        </div>
    </section>

    <div class="search-section">
        <div class="search-wrap">
            <div class="search-icon-wrap"><i class="fas fa-search"></i></div>
            <input type="text" class="search-bar" id="search-input" placeholder="Search for Java, React, Fitness...">
        </div>
    </div>

    <div class="stats-bar anim-fade">
        <div class="stat-item"><div class="stat-num">500+</div><div class="stat-label">Cheat Sheets</div></div>
        <div class="stat-item"><div class="stat-num">120+</div><div class="stat-label">Topics</div></div>
        <div class="stat-item"><div class="stat-num">10k+</div><div class="stat-label">Learners</div></div>
    </div>

    <main class="container">
        <div class="section-head anim-fade" id="trending-header">
            <h2 class="section-title">Trending Sheets</h2>
            <a href="explore.jsp" style="color:var(--blue-mid);font-weight:600;text-decoration:none;">View All <i class="fas fa-arrow-right"></i></a>
        </div>

        <div class="trending-grid" id="trending-container">
            <% if(trendingSheets != null && !trendingSheets.isEmpty()) {
                int animDelay = 0;
                for(Sheet s : trendingSheets) { 
                    String themeColor = (s.getColor() != null) ? s.getColor() : "#2563eb";
                    animDelay += 2;
            %>
            <div class="trending-scene anim-fade">
                <div class="t-card-wrapper" style="animation-delay: -<%= animDelay %>s;">
                    <div class="t-card-back" style="background: <%= themeColor %>20; border: 1px solid <%= themeColor %>40;"></div>
                    
                    <a href="view_sheet.jsp?id=<%= s.getId() %>" class="t-card-main" style="border-top: 5px solid <%= themeColor %>;">
                        <div style="display:flex; gap:12px; align-items:flex-start;">
                            <div class="card-icon-wrap" style="background: <%= themeColor %>15; color: <%= themeColor %>;"><i class="fas fa-layer-group"></i></div>
                            <div>
                                <div class="card-title"><%= s.getTitle() %></div>
                                <div style="font-size:0.8rem; color:var(--text-4); font-weight:500;">By <%= s.getCreatedBy() != null ? s.getCreatedBy() : "Member" %></div>
                            </div>
                        </div>
                        <p class="card-desc"><%= s.getDescription() != null ? s.getDescription() : "High-quality cheat sheet guide." %></p>
                        <div style="margin-top:auto; font-size:0.75rem; font-weight:700; color:<%= themeColor %>; background:<%= themeColor %>15; padding:4px 12px; border-radius:50px; align-self:flex-start;">Community Guide</div>
                    </a>

                    <div class="t-pill t-pill-1"><i class="fas fa-eye" style="color: var(--blue-mid);"></i> <%= s.getViewCount() %></div>
                    <div class="t-pill t-pill-2"><i class="fas fa-fire" style="color: #f97316;"></i> <%= s.getLikeCount() %></div>
                    <div class="t-pill t-pill-3"><i class="fas fa-star" style="color: #f59e0b;"></i> <%= String.format("%.1f", s.getAverageRating()) %></div>
                </div>
            </div>
            <% } } else { %>
                <p style="grid-column: 1/-1; text-align:center; color:var(--text-4);">No trending sheets yet.</p>
            <% } %>
        </div>

        <div class="search-grid" id="search-results-grid" style="display: none;"></div>

        <div class="section-head anim-fade" style="margin-top: 40px;"><h2 class="section-title">Explore Topics</h2></div>
        <div class="cat-grid anim-fade">
            <% if(categories != null && !categories.isEmpty()) {
                for(Category c : categories) { 
                    String catName = c.getName();
                    String iconClass = "fa-folder";
                    String lower = catName.toLowerCase();
                    
                    if (lower.contains("program") || lower.contains("code") || lower.contains("java") || lower.contains("web")) iconClass = "fa-file-code";
                    else if (lower.contains("health") || lower.contains("medic")) iconClass = "fa-heartbeat";
                    else if (lower.contains("business") || lower.contains("market")) iconClass = "fa-briefcase";
                    else if (lower.contains("edu") || lower.contains("study")) iconClass = "fa-graduation-cap";
                    else if (lower.contains("game") || lower.contains("play")) iconClass = "fa-gamepad";
                    else if (lower.contains("art") || lower.contains("design")) iconClass = "fa-palette";
                    else if (lower.contains("music")) iconClass = "fa-music";
                    else if (lower.contains("food") || lower.contains("cook")) iconClass = "fa-utensils";
                    else if (lower.contains("sport") || lower.contains("fit")) iconClass = "fa-dumbbell";
                    else if (lower.contains("finance") || lower.contains("money")) iconClass = "fa-coins";

                    if (c.getIconUrl() != null && !c.getIconUrl().trim().isEmpty() && !c.getIconUrl().equals("fa-folder")) {
                        iconClass = c.getIconUrl();
                    }
            %>
            <a href="explore.jsp?category=<%= c.getId() %>" class="cat-card">
                <div class="cat-icon-wrap"><i class="fas <%= iconClass %>"></i></div>
                <span class="cat-name"><%= catName %></span>
            </a>
            <% } } %>
        </div>
    </main>

    <footer><p>&copy; 2026 <strong>SwanSheet</strong> · Seamless Learning</p></footer>

    <script>
    // 🌟 1. ONE-TIME PRELOADER LOGIC 🌟
    document.addEventListener('DOMContentLoaded', () => {
        const preloader = document.getElementById('intro-preloader');
        // Check if preloader has already been shown in this session
        if (!sessionStorage.getItem('swanPreloaderShown')) {
            setTimeout(() => {
                preloader.classList.add('preloader-hidden');
                setTimeout(() => { 
                    preloader.style.display = 'none'; 
                    document.body.classList.remove('loading'); 
                }, 800);
            }, 3400); 
            sessionStorage.setItem('swanPreloaderShown', 'true');
        } else {
            preloader.style.display = 'none';
            document.body.classList.remove('loading');
        }
    });

    const observer = new IntersectionObserver((entries) => {
        entries.forEach((entry, i) => { if (entry.isIntersecting) { setTimeout(() => entry.target.classList.add('visible'), i * 60); observer.unobserve(entry.target); } });
    }, { threshold: 0.1 });
    document.querySelectorAll('.anim-fade').forEach(el => observer.observe(el));
    
    // 🌟 Notification Script 🌟
    document.addEventListener('DOMContentLoaded', () => {
        const notiBtn = document.getElementById('notiBtn');
        const notiDropdown = document.getElementById('notiDropdown');
        const notiBadge = document.getElementById('notiBadge');

        if(notiBtn && notiDropdown) {
            notiBtn.addEventListener('click', (e) => {
                e.preventDefault(); e.stopPropagation();
                notiDropdown.classList.toggle('show');
                if(notiBadge) notiBadge.classList.add('hidden');
            });
            document.addEventListener('click', (e) => {
                if(!document.getElementById('notiWrapper').contains(e.target)) notiDropdown.classList.remove('show');
            });
        }
    });

    // 🌟 Search Script 🌟
    document.addEventListener('DOMContentLoaded', function () {
        const searchInput = document.getElementById('search-input');
        const trendingContainer = document.getElementById('trending-container');
        const searchGrid = document.getElementById('search-results-grid');
        const sectionTitle = document.getElementById('section-title');

        function buildSearchCard(sheet) {
            const color = sheet.color || "#2563eb";
            return `
            <a href="view_sheet.jsp?id=\${sheet.id}" class="search-card" style="border-left: 5px solid \${color};">
                <div style="display:flex;gap:14px;margin-bottom:16px;">
                    <div style="width:48px;height:48px;border-radius:14px;display:flex;align-items:center;justify-content:center;background:\${color}15;color:\${color};"><i class="fas fa-search"></i></div>
                    <div><div style="font-weight:700;font-size:1.05rem;color:#0f172a;margin-bottom:3px;">\${sheet.title}</div><div style="font-size:0.8rem;color:#64748b;">By \${sheet.createdBy || 'Member'}</div></div>
                </div>
                <div style="height:1px;background:rgba(99,120,255,0.1);margin-bottom:14px;"></div>
                <div style="display:flex;gap:12px;font-size:0.8rem;font-weight:600;color:#64748b;">
                    <span><i class="fas fa-eye"></i> \${sheet.viewCount || 0}</span>
                    <span><i class="fas fa-thumbs-up"></i> \${sheet.likeCount || 0}</span>
                    <span><i class="fas fa-star" style="color:#f59e0b;"></i> \${(sheet.averageRating || 0).toFixed(1)}</span>
                </div>
            </a>`;
        }

        let debounceTimer;
        searchInput.addEventListener('input', function () {
            clearTimeout(debounceTimer);
            const keyword = this.value.trim();
            if (keyword.length === 0) { 
                trendingContainer.style.display = 'grid'; searchGrid.style.display = 'none'; sectionTitle.innerHTML = 'Trending Sheets'; return; 
            }
            debounceTimer = setTimeout(() => {
                sectionTitle.innerHTML = `Results for "\${keyword}"`;
                fetch('SearchServlet?q=' + encodeURIComponent(keyword))
                    .then(r => r.json()).then(data => {
                        trendingContainer.style.display = 'none'; searchGrid.style.display = 'grid';
                        if (data.length === 0) { searchGrid.innerHTML = `<p style="grid-column:1/-1; text-align:center;">No results found.</p>`; return; }
                        searchGrid.innerHTML = data.map(buildSearchCard).join('');
                    }).catch(err => {
                        searchGrid.innerHTML = `<p style="grid-column:1/-1; text-align:center; color: red;">Search error. (Please Restart Tomcat Server)</p>`;
                    });
            }, 280);
        });
    });

    // 🌟 GIANT 3D PARTICLE CARD SCRIPT 🌟
    document.addEventListener('DOMContentLoaded', function() {
        const canvas = document.getElementById('hero-particle-canvas');
        if(!canvas) return;
        const ctx = canvas.getContext('2d');
        let width = canvas.width = canvas.parentElement.clientWidth;
        let height = canvas.height = canvas.parentElement.clientHeight;

        window.addEventListener('resize', () => {
            width = canvas.width = canvas.parentElement.clientWidth;
            height = canvas.height = canvas.parentElement.clientHeight;
        });

        const particles = [];
        const rows = 55;
        const cols = 40;
        const spacing = 8.5; // GIANT SIZE
        const cardWidth = cols * spacing;
        const cardHeight = rows * spacing;

        for(let i = 0; i < rows; i++) {
            for(let j = 0; j < cols; j++) {
                let x = (j * spacing) - cardWidth / 2;
                let y = (i * spacing) - cardHeight / 2;
                let isGold = Math.random() > 0.6;
                particles.push({
                    bx: x, by: y, bz: 0, cx: x, cy: y, cz: 0, vx: 0, vy: 0, vz: 0,
                    color: isGold ? '#f59e0b' : '#3b82f6',
                    size: Math.random() * 1.5 + 1.0
                });
            }
        }

        let angleY = 0, angleX = -0.2, mouse = { x: -1000, y: -1000, isHover: false };
        canvas.addEventListener('mousemove', (e) => {
            const rect = canvas.getBoundingClientRect();
            mouse.x = e.clientX - rect.left - width / 2;
            mouse.y = e.clientY - rect.top - height / 2;
            mouse.isHover = true;
        });
        canvas.addEventListener('mouseleave', () => { mouse.isHover = false; });

        function animate() {
            ctx.clearRect(0, 0, width, height);
            ctx.globalCompositeOperation = 'screen'; 
            angleY += 0.006;
            let targetAngleX = mouse.isHover ? (mouse.y * 0.0008) : -0.2;
            angleX += (targetAngleX - angleX) * 0.05;

            let cosY = Math.cos(angleY), sinY = Math.sin(angleY);
            let cosX = Math.cos(angleX), sinX = Math.sin(angleX);

            particles.forEach(p => {
                p.vx += (p.bx - p.cx) * 0.06; p.vy += (p.by - p.cy) * 0.06; p.vz += (p.bz - p.cz) * 0.06;
                p.vx *= 0.82; p.vy *= 0.82; p.vz *= 0.82;
                p.cx += p.vx; p.cy += p.vy; p.cz += p.vz;

                let x1 = p.cx * cosY - p.cz * sinY;
                let z1 = p.cz * cosY + p.cx * sinY;
                let y2 = p.cy * cosX - z1 * sinX;
                let z2 = z1 * cosX + p.cy * sinX;

                let focalLength = 350;
                let scale = focalLength / (focalLength + z2 + 100); 
                let px = x1 * scale;
                let py = y2 * scale;

                if (mouse.isHover) {
                    let dx = mouse.x - px, dy = mouse.y - py, dist = Math.sqrt(dx*dx + dy*dy);
                    if (dist < 100) {
                        let force = (100 - dist) / 100;
                        p.vx -= (dx / dist) * force * 3.5;
                        p.vy -= (dy / dist) * force * 3.5;
                    }
                }

                if (scale > 0) {
                    ctx.beginPath();
                    ctx.arc(px + width / 2, py + height / 2, p.size * scale, 0, Math.PI * 2);
                    ctx.fillStyle = p.color;
                    ctx.fill();
                }
            });
            requestAnimationFrame(animate);
        }
        animate();
    });
    </script>
</body>
</html>