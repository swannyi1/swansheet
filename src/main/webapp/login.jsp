<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Login ဝင်ပြီးသားဆိုရင် Dashboard သို့ တိုက်ရိုက်ပို့မည်
    if (session.getAttribute("userId") != null) {
        response.sendRedirect("user_dashboard.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login | SwanSheet</title>
    
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://api.fontshare.com/v2/css?f[]=clash-display@200,300,400,500,600,700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">

    <style>
        *, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box; }

        :root {
            --white:         #ffffff;
            --bg:            #f7f8fc;
            --border:        rgba(99, 120, 255, 0.15);
            --border-strong: rgba(99, 120, 255, 0.25);
            --blue-deep:     #2563eb;
            --blue-mid:      #3b82f6;
            --blue-ghost:    #eff6ff;
            --indigo:        #6366f1;
            --text-1:        #0f172a;
            --text-2:        #334155;
            --text-3:        #64748b;
            --text-4:        #94a3b8;
            --shadow-xl:     0 25px 50px rgba(37,99,235,0.15);
            --radius-md:     16px; 
            --radius-lg:     24px;
        }

        body {
            background: var(--bg); color: var(--text-1); font-family: 'DM Sans', sans-serif;
            min-height: 100vh; display: flex; flex-direction: column; align-items: center; justify-content: center;
            overflow-x: hidden; position: relative;
        }

        /* ─── MESH BACKGROUND ─── */
        .mesh-bg { position: fixed; inset: 0; z-index: -2; background: radial-gradient(ellipse 80% 60% at 10% 10%, rgba(219,234,254,.7) 0%, transparent 60%), radial-gradient(ellipse 60% 50% at 90% 80%, rgba(224,231,255,.6) 0%, transparent 60%), radial-gradient(ellipse 50% 40% at 50% 50%, rgba(240,249,255,.4) 0%, transparent 70%), #f7f8fc; }
        .mesh-orb { position: fixed; border-radius: 50%; filter: blur(70px); z-index: -1; animation: orb-float 20s ease-in-out infinite; opacity: 0.6; }
        .orb-1 { width: 400px; height: 400px; background: radial-gradient(#bfdbfe, transparent); top: -100px; left: -100px; }
        .orb-2 { width: 300px; height: 300px; background: radial-gradient(#c7d2fe, transparent); bottom: -50px; right: -50px; }
        @keyframes orb-float { 0%,100%{transform:translate(0,0) scale(1)} 50%{transform:translate(20px,-20px) scale(1.05)} }

        /* ─── LOGIN CONTAINER ─── */
        .login-wrapper { width: 100%; max-width: 440px; padding: 20px; z-index: 10; animation: fade-up 0.6s ease-out both; }
        
        .logo-box { text-align: center; margin-bottom: 30px; }
        .logo-box a { font-family: 'Clash Display', sans-serif; font-weight: 800; font-size: 1.8rem; color: var(--blue-deep); text-decoration: none; display: inline-flex; align-items: center; gap: 10px; }
        .logo-icon { width: 40px; height: 40px; background: linear-gradient(135deg, var(--blue-mid), var(--indigo)); border-radius: 12px; display: flex; align-items: center; justify-content: center; color: #fff; font-size: 1.2rem; box-shadow: 0 4px 15px rgba(37,99,235,0.3); }

        .login-card { background: rgba(255, 255, 255, 0.85); backdrop-filter: blur(20px); border: 1px solid var(--white); box-shadow: var(--shadow-xl); border-radius: var(--radius-lg); padding: 40px; }
        .login-header { text-align: center; margin-bottom: 30px; }
        .login-header h2 { font-family: 'Clash Display', sans-serif; font-size: 1.8rem; font-weight: 700; color: var(--text-1); margin-bottom: 8px; }
        .login-header p { font-size: 0.95rem; color: var(--text-3); }

        /* ─── FORM ELEMENTS ─── */
        .input-group { margin-bottom: 20px; text-align: left; }
        .input-group label { display: block; font-size: 0.85rem; font-weight: 700; color: var(--text-2); margin-bottom: 8px; text-transform: uppercase; letter-spacing: 0.05em; }
        .input-wrap { position: relative; }
        .input-wrap i { position: absolute; left: 16px; top: 50%; transform: translateY(-50%); color: var(--text-4); font-size: 1.1rem; transition: 0.3s; }
        .input-wrap input { width: 100%; padding: 14px 16px 14px 45px; border: 1.5px solid var(--border-strong); border-radius: var(--radius-md); font-family: inherit; font-size: 1rem; color: var(--text-1); background: var(--white); transition: all 0.3s; }
        .input-wrap input:focus { outline: none; border-color: var(--blue-mid); box-shadow: 0 0 0 4px var(--blue-ghost); }
        .input-wrap input:focus + i { color: var(--blue-mid); }

        .btn-submit { width: 100%; padding: 15px; border: none; border-radius: var(--radius-md); background: linear-gradient(135deg, var(--blue-mid), var(--indigo)); color: white; font-family: 'Clash Display', sans-serif; font-size: 1.1rem; font-weight: 600; cursor: pointer; transition: 0.3s; box-shadow: 0 8px 20px rgba(37,99,235,0.25); margin-top: 10px; }
        .btn-submit:hover { transform: translateY(-2px); box-shadow: 0 12px 25px rgba(37,99,235,0.35); }

        .bottom-text { text-align: center; margin-top: 25px; font-size: 0.95rem; color: var(--text-3); }
        .bottom-text a { color: var(--blue-deep); font-weight: 700; text-decoration: none; transition: 0.2s; }
        .bottom-text a:hover { text-decoration: underline; }

        .error-msg { background: #fee2e2; color: #dc2626; padding: 12px; border-radius: 12px; font-size: 0.9rem; font-weight: 600; text-align: center; margin-bottom: 20px; border: 1px solid #fca5a5; display: none; }
        <% if(request.getParameter("error") != null) { %> .error-msg { display: block; } <% } %>

        @keyframes fade-up { from { opacity: 0; transform: translateY(20px); } to { opacity: 1; transform: translateY(0); } }
    </style>
</head>
<body>

    <div class="mesh-bg"></div>
    <div class="mesh-orb orb-1"></div>
    <div class="mesh-orb orb-2"></div>

    <div class="login-wrapper">
        <div class="logo-box">
            <a href="index.jsp"><div class="logo-icon"><i class="fas fa-layer-group"></i></div> SwanSheet</a>
        </div>

        <div class="login-card">
            <div class="login-header">
                <h2>Welcome Back</h2>
                <p>Login with your email and password.</p>
            </div>

            <div class="error-msg"><i class="fas fa-exclamation-circle"></i> Invalid email or password!</div>

            <form action="LoginServlet" method="POST">
                <div class="input-group">
                    <label>Email Address</label>
                    <div class="input-wrap">
                        <input type="email" name="email" placeholder="e.g. you@gmail.com" required>
                        <i class="fas fa-envelope"></i>
                    </div>
                </div>

                <div class="input-group">
                    <label>Password</label>
                    <div class="input-wrap">
                        <input type="password" name="password" placeholder="Enter your password" required>
                        <i class="fas fa-lock"></i>
                    </div>
                </div>

                <button type="submit" class="btn-submit">Sign In</button>
            </form>

            <div class="bottom-text">
                Don't have an account? <a href="register.jsp">Sign up now</a>
            </div>
        </div>
    </div>

</body>
</html>