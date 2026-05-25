<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.swansheet.repository.*, com.swansheet.model.*, java.text.SimpleDateFormat, java.util.*" %>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    int sheetId = 0;
    try { sheetId = Integer.parseInt(request.getParameter("id")); } 
    catch (Exception e) { response.sendRedirect("explore.jsp"); return; }

    SheetRepository sheetRepo = new SheetRepository();
    CardRepository cardRepo = new CardRepository();

    // 🌟 View Count Logic
    Set<Integer> viewedSheets = (Set<Integer>) session.getAttribute("viewedSheets");
    if (viewedSheets == null) {
        viewedSheets = new HashSet<>();
        session.setAttribute("viewedSheets", viewedSheets);
    }
    if (!viewedSheets.contains(sheetId)) {
        sheetRepo.incrementViewCount(sheetId);
        viewedSheets.add(sheetId);
    }

    Sheet sheet = sheetRepo.getSheetById(sheetId);
    if (sheet == null) { response.sendRedirect("explore.jsp"); return; }

    String markdownContent = cardRepo.getCardBySheetId(sheetId);
    List<Comment> comments = sheetRepo.getCommentsBySheetId(sheetId);
    
    Integer userId = (Integer) session.getAttribute("userId");
    boolean isLoggedIn = (userId != null);

    int currentUserRating = isLoggedIn ? sheetRepo.getUserRating(sheetId, userId) : 0;

    String referer = request.getHeader("Referer");
    String backUrl = "explore.jsp"; 
    if (referer != null) {
        if (referer.contains("manage_sheets.jsp")) backUrl = "admin/manage_sheets.jsp";
        else if (referer.contains("user_dashboard.jsp")) backUrl = "user_dashboard.jsp";
        else if (referer.contains("explore.jsp")) backUrl = "explore.jsp";
        else if (referer.contains("index.jsp")) backUrl = "index.jsp";
    }

    SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy, hh:mm a");
    String publishedDate = (sheet.getCreatedAt() != null) ? sdf.format(sheet.getCreatedAt()) : "Unknown Date";
    String lastUpdated = (sheet.getUpdatedAt() != null) ? sdf.format(sheet.getUpdatedAt()) : publishedDate;
    String themeColor = (sheet.getColor() != null && !sheet.getColor().trim().isEmpty()) ? sheet.getColor() : "#2563eb";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= sheet.getTitle() %> | SwanSheet</title>
    
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/github-markdown-css/5.2.0/github-markdown.min.css">
    <link href="https://api.fontshare.com/v2/css?f[]=clash-display@200,300,400,500,600,700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    
    <script src="https://cdn.jsdelivr.net/npm/marked/marked.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/html2pdf.js/0.10.1/html2pdf.bundle.min.js"></script>
    
    <style>
        *, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box; }
        :root {
            --white: #ffffff; --bg: #f7f8fc; --border: rgba(99, 120, 255, 0.12);
            --blue-deep: #2563eb; --blue-ghost: #eff6ff; --text-1: #0f172a; --text-2: #334155; --text-3: #64748b; --text-4: #94a3b8;
            --radius-xl: 32px; --shadow-xl: 0 25px 50px -12px rgba(0, 0, 0, 0.08);
            --theme-color: <%= themeColor %>;
        }

        body { background: var(--bg); color: var(--text-1); font-family: 'DM Sans', sans-serif; line-height: 1.6; padding: 60px 10%; min-height: 100vh; }
        .mesh-bg { position: fixed; inset: 0; z-index: -2; background: radial-gradient(circle at 10% 10%, #dbeafe 0%, transparent 40%), radial-gradient(circle at 90% 90%, #e0e7ff 0%, transparent 40%), #f7f8fc; }

        .header-actions { display: flex; justify-content: space-between; align-items: center; max-width: 1000px; margin: 0 auto 30px; }
        .back-link { display: inline-flex; align-items: center; gap: 10px; text-decoration: none; color: var(--blue-deep); font-family: 'Clash Display', sans-serif; font-weight: 700; transition: 0.3s; }
        .back-link:hover { transform: translateX(-8px); color: var(--theme-color); }
        .btn-download { background: var(--theme-color); color: white; border: none; padding: 12px 24px; border-radius: 14px; font-family: 'Clash Display', sans-serif; font-weight: 700; cursor: pointer; transition: 0.3s; display: inline-flex; align-items: center; gap: 8px; box-shadow: 0 6px 15px rgba(0,0,0,0.15); }
        .btn-download:hover { transform: translateY(-3px); box-shadow: 0 10px 25px rgba(0,0,0,0.2); }

        .sheet-container { max-width: 1000px; margin: 0 auto; background: var(--white); border: 1px solid var(--border); border-top: 8px solid var(--theme-color); border-radius: var(--radius-xl); padding: 60px; box-shadow: var(--shadow-xl); }
        .page-title { font-family: 'Clash Display', sans-serif; font-weight: 800; font-size: clamp(2rem, 4vw, 2.8rem); margin-bottom: 20px; letter-spacing: -1px; }

        .meta-box { display: flex; flex-wrap: wrap; gap: 20px; align-items: center; background: #f8fafc; padding: 18px 25px; border-radius: 16px; border: 1px solid #e2e8f0; margin-bottom: 40px; }
        .meta-item { display: flex; align-items: center; gap: 8px; font-size: 0.9rem; font-weight: 600; color: var(--text-3); }
        .meta-item i { color: var(--theme-color); font-size: 1.1rem; }
        .author-badge { background: var(--theme-color); color: white; padding: 4px 12px; border-radius: 50px; font-weight: 700; font-size: 0.85rem; }

        /* ─── 🌟 ENHANCED MARKDOWN CONTENT 🌟 ─── */
        /* ဖတ်ရပိုလွယ်အောင် စာလုံးအရွယ်အစားကြီးပေးထားသည်၊ Line Height ချဲ့ပေးထားသည် */
        .markdown-body { font-family: 'DM Sans', sans-serif !important; color: #0f172a !important; background: transparent !important; font-size: 1.15rem !important; line-height: 1.8 !important; letter-spacing: 0.01em; }
        .markdown-body p { margin-bottom: 1.5em !important; }
        .markdown-body li { font-size: 1.15rem !important; margin-bottom: 0.5em !important; }
        .markdown-body h1, .markdown-body h2, .markdown-body h3 { font-family: 'Clash Display', sans-serif !important; border-bottom: 2px solid var(--border) !important; color: var(--theme-color) !important; margin-top: 1.5em !important; margin-bottom: 0.8em !important; }
        .markdown-body h1 { font-size: 2.2rem !important; }
        .markdown-body h2 { font-size: 1.8rem !important; }
        .markdown-body h3 { font-size: 1.5rem !important; }
        .markdown-body a { color: var(--theme-color) !important; font-weight: 600; text-decoration: underline; }
        .markdown-body strong { font-weight: 700 !important; color: #000; }
        
        /* 🌟 Code Block များကို သီးသန့်ဖြစ်အောင် အမည်းရောင် Background နဲ့ ပြင်ဆင်ထားသည် */
        .markdown-body pre { background: #0f172a !important; color: #f8fafc !important; padding: 20px !important; border-radius: 12px !important; font-size: 1.05rem !important; box-shadow: inset 0 2px 4px rgba(0,0,0,0.5); overflow-x: auto; margin-bottom: 1.5em !important; }
        .markdown-body code { font-family: 'Courier New', Courier, monospace !important; }
        
        /* 🌟 စာကြောင်းကြားထဲက Code အတိုလေးများကို Highlight လုပ်ရန် */
        .markdown-body :not(pre) > code { background: rgba(37,99,235,0.1) !important; color: var(--theme-color) !important; padding: 4px 8px !important; border-radius: 6px !important; font-size: 1.05rem !important; font-weight: 600; }
        
        /* 🌟 Quote (Blockquote) များကို လှပအောင် ပြင်ဆင်ထားသည် */
        .markdown-body blockquote { border-left: 5px solid var(--theme-color) !important; background: var(--blue-ghost) !important; padding: 15px 20px !important; margin: 1.5em 0 !important; border-radius: 0 12px 12px 0; color: var(--text-2) !important; font-style: italic; }


        /* ─── COMMUNITY BAR ─── */
        .community-bar { display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 15px; padding: 25px; background: var(--blue-ghost); border-radius: 18px; margin-top: 50px; border: 1px solid var(--border); }
        .action-btn { background: white; border: 1px solid var(--border); padding: 10px 22px; border-radius: 12px; cursor: pointer; font-weight: 700; color: var(--text-2); transition: 0.3s; display: inline-flex; align-items: center; gap: 8px; font-size: 1rem; }
        .action-btn:hover { background: var(--theme-color); color: white; border-color: var(--theme-color); transform: translateY(-2px); }
        
        .rating-box { display: flex; align-items: center; gap: 15px; background: white; padding: 10px 20px; border-radius: 12px; border: 1px solid var(--border); }
        .rating-stars { display: flex; gap: 5px; color: #cbd5e1; font-size: 1.2rem; cursor: pointer; }
        .rating-stars i.active { color: #f59e0b; }
        .rating-stars i:hover { transform: scale(1.15); transition: 0.2s; }

        /* ─── COMMENTS SECTION ─── */
        .comments-section { margin-top: 50px; }
        .comments-section h3 { font-family: 'Clash Display'; font-size: 1.5rem; margin-bottom: 25px; display: flex; align-items: center; gap: 10px; }
        .comment-card { background: #f8fafc; border: 1px solid #e2e8f0; padding: 20px; border-radius: 16px; margin-bottom: 15px; }
        .comment-reply-card { background: #ffffff; border-left: 4px solid var(--theme-color); padding: 15px; border-radius: 12px; margin-top: 15px; margin-left: 20px; box-shadow: 0 2px 8px rgba(0,0,0,0.02); }
        .comment-header { display: flex; justify-content: space-between; margin-bottom: 8px; }
        .comment-author { font-weight: 700; color: var(--blue-deep); font-size: 0.95rem; }
        .comment-date { font-size: 0.8rem; color: var(--text-4); }
        .comment-body { color: var(--text-2); font-size: 0.95rem; margin-bottom: 10px; }
        .comment-actions button { background: transparent; border: none; color: var(--text-3); font-weight: 600; cursor: pointer; font-size: 0.85rem; margin-right: 15px; transition: 0.2s; }
        .comment-actions button:hover { color: var(--blue-deep); }
        .comment-actions button.del-btn:hover { color: #ef4444; }
        
        .comment-input-box { margin-top: 30px; display: flex; flex-direction: column; gap: 15px; }
        .comment-input-box textarea { width: 100%; padding: 18px; border-radius: 16px; border: 2px solid var(--border); font-family: inherit; resize: vertical; min-height: 100px; font-size: 1rem; transition: 0.3s; }
        .comment-input-box textarea:focus { outline: none; border-color: var(--theme-color); }
        .btn-submit { background: var(--blue-deep); color: white; border: none; padding: 12px 24px; border-radius: 12px; font-weight: 700; cursor: pointer; align-self: flex-end; transition: 0.3s; }
        .btn-submit:hover { transform: translateY(-2px); box-shadow: 0 8px 20px rgba(37,99,235,0.2); }
    </style>
</head>
<body>

    <div class="mesh-bg"></div>

    <div class="header-actions">
        <a href="<%= backUrl %>" class="back-link"><i class="fas fa-arrow-left"></i> Back</a>
        <button onclick="downloadPDF()" class="btn-download" id="downloadBtn"><i class="fas fa-file-pdf"></i> Download as PDF</button>
    </div>

    <main class="sheet-container" id="pdf-content">
        <h1 class="page-title"><%= sheet.getTitle() %></h1>
        
        <div class="meta-box" data-html2canvas-ignore="true">
            <div class="meta-item"><i class="fas fa-user-circle"></i> <span>Created by <span class="author-badge"><%= (sheet.getCreatedBy() != null) ? sheet.getCreatedBy() : "Member" %></span></span></div>
            <div class="meta-item"><i class="fas fa-calendar-alt"></i> <span>Published: <%= publishedDate %></span></div>
            <div class="meta-item"><i class="fas fa-history"></i> <span>Updated: <%= lastUpdated %></span></div>
        </div>
        
        <div id="content_render_area" class="markdown-body"></div>

        <div class="community-bar" data-html2canvas-ignore="true">
            <div style="display: flex; gap: 15px; align-items: center;">
                <button class="action-btn" onclick="toggleLike()">
                    <i class="fas fa-thumbs-up" style="color: var(--theme-color);"></i> <%= sheet.getLikeCount() %> Likes
                </button>
                <div style="color: var(--text-3); font-weight: 600; font-size: 1.05rem;">
                    <i class="fas fa-eye"></i> <%= sheet.getViewCount() %> Views
                </div>
            </div>

            <div class="rating-box">
                <span style="font-weight: 800; color: var(--text-1); font-family: 'Clash Display';">
                    <%= String.format("%.1f", sheet.getAverageRating()) %> 
                </span>
                <span class="rating-stars" id="starContainer">
                    <i class="fas fa-star" onclick="rateSheet(1)" onmouseover="highlightStars(1)" onmouseout="resetStars()"></i>
                    <i class="fas fa-star" onclick="rateSheet(2)" onmouseover="highlightStars(2)" onmouseout="resetStars()"></i>
                    <i class="fas fa-star" onclick="rateSheet(3)" onmouseover="highlightStars(3)" onmouseout="resetStars()"></i>
                    <i class="fas fa-star" onclick="rateSheet(4)" onmouseover="highlightStars(4)" onmouseout="resetStars()"></i>
                    <i class="fas fa-star" onclick="rateSheet(5)" onmouseover="highlightStars(5)" onmouseout="resetStars()"></i>
                </span>
            </div>
        </div>

        <div class="comments-section" data-html2canvas-ignore="true">
            <h3><i class="fas fa-comments" style="color: var(--theme-color);"></i> Discussion</h3>
            
            <div class="comment-list">
                <% for(Comment c : comments) { %>
                    <div class="comment-card">
                        <div class="comment-header">
                            <div class="comment-author"><%= c.getUsername() %></div>
                            <div class="comment-date"><%= sdf.format(c.getCreatedAt()) %></div>
                        </div>
                        <div class="comment-body" id="cmt-text-<%= c.getId() %>"><%= c.getCommentText() %></div>
                        
                        <div class="comment-actions">
                            <button onclick="showReplyBox(<%= c.getId() %>)"><i class="fas fa-reply"></i> Reply</button>
                            <% if(isLoggedIn && c.getUserId() == userId) { %>
                                <button onclick="editComment(<%= c.getId() %>)"><i class="fas fa-edit"></i> Edit</button>
                                <button class="del-btn" onclick="deleteComment(<%= c.getId() %>)"><i class="fas fa-trash"></i> Delete</button>
                            <% } %>
                        </div>

                        <div id="reply-box-<%= c.getId() %>" style="display:none; margin-top: 15px;">
                            <textarea id="replyText-<%= c.getId() %>" style="width:100%; padding:10px; border-radius:10px; border:1px solid #cbd5e1;" placeholder="Write a reply..."></textarea>
                            <button onclick="postComment(<%= c.getId() %>)" class="btn-submit" style="padding: 8px 16px; margin-top: 5px; font-size: 0.85rem;">Post Reply</button>
                        </div>

                        <% for (Comment reply : c.getReplies()) { %>
                            <div class="comment-reply-card">
                                <div class="comment-header">
                                    <div class="comment-author" style="font-size: 0.85rem;"><i class="fas fa-reply" style="color: var(--text-4);"></i> <%= reply.getUsername() %></div>
                                    <div class="comment-date"><%= sdf.format(reply.getCreatedAt()) %></div>
                                </div>
                                <div class="comment-body" id="cmt-text-<%= reply.getId() %>"><%= reply.getCommentText() %></div>
                                <% if(isLoggedIn && reply.getUserId() == userId) { %>
                                    <div class="comment-actions">
                                        <button onclick="editComment(<%= reply.getId() %>)"><i class="fas fa-edit"></i> Edit</button>
                                        <button class="del-btn" onclick="deleteComment(<%= reply.getId() %>)"><i class="fas fa-trash"></i> Delete</button>
                                    </div>
                                <% } %>
                            </div>
                        <% } %>
                    </div>
                <% } %>
            </div>

            <div class="comment-input-box">
                <% if(isLoggedIn) { %>
                    <textarea id="commentText" placeholder="Share your thoughts or ask a question..."></textarea>
                    <button class="btn-submit" onclick="postComment(null)"><i class="fas fa-paper-plane"></i> Post Comment</button>
                <% } else { %>
                    <div style="text-align: center; padding: 25px; background: var(--blue-ghost); border-radius: 16px;">
                        <p style="margin-bottom: 10px; font-weight: 500;">You must be logged in to join the discussion.</p>
                        <a href="login.jsp" class="btn-submit" style="display: inline-block; text-decoration: none;">Login Now</a>
                    </div>
                <% } %>
            </div>
        </div>
    </main>

    <script>
        const rawData = `<%= (markdownContent != null) ? markdownContent.replace("`", "\\`").replace("$", "\\$") : "" %>`;
        document.getElementById('content_render_area').innerHTML = (rawData.trim() !== "") ? marked.parse(rawData) : "<p style='text-align:center;'>No content yet.</p>";

        const isLoggedIn = <%= isLoggedIn %>;
        const apiUrl = '<%= request.getContextPath() %>/SheetActionServlet';

        // 🌟 Rating UI Logic 🌟
        const currentRating = <%= currentUserRating %>;
        const stars = document.querySelectorAll('.rating-stars i');
        
        function highlightStars(index) {
            stars.forEach((star, i) => {
                if(i < index) { star.classList.add('active'); star.style.color = '#f59e0b'; }
                else { star.classList.remove('active'); star.style.color = '#cbd5e1'; }
            });
        }
        function resetStars() { highlightStars(currentRating); }
        document.addEventListener('DOMContentLoaded', resetStars);

        function rateSheet(rating) {
            if (!isLoggedIn) { alert("Please login to rate this sheet."); return; }
            fetch(apiUrl, { method: 'POST', headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, body: 'action=rate&sheetId=<%= sheetId %>&rating=' + rating })
            .then(r => r.text()).then(res => { if(res === 'success') location.reload(); });
        }

        function toggleLike() {
            if (!isLoggedIn) { alert("Please login to like this sheet."); return; }
            fetch(apiUrl, { method: 'POST', headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, body: 'action=like&sheetId=<%= sheetId %>' })
            .then(r => r.text()).then(res => { if(res === 'success') location.reload(); });
        }

        function postComment(parentId) {
            if (!isLoggedIn) { alert("Please login to comment."); return; }
            const textId = parentId ? 'replyText-' + parentId : 'commentText';
            const text = document.getElementById(textId).value.trim();
            if (text === '') return;
            
            let bodyData = 'action=comment&sheetId=<%= sheetId %>&text=' + encodeURIComponent(text);
            if(parentId) bodyData += '&parentId=' + parentId;

            fetch(apiUrl, { method: 'POST', headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, body: bodyData })
            .then(r => r.text()).then(res => { if(res === 'success') location.reload(); });
        }

        function showReplyBox(commentId) {
            const box = document.getElementById('reply-box-' + commentId);
            box.style.display = box.style.display === 'none' ? 'block' : 'none';
        }

        function editComment(commentId) {
            const currentText = document.getElementById('cmt-text-' + commentId).innerText;
            const newText = prompt("Edit your comment:", currentText);
            if (newText !== null && newText.trim() !== "" && newText !== currentText) {
                fetch(apiUrl, { method: 'POST', headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, body: 'action=edit_comment&sheetId=<%= sheetId %>&commentId=' + commentId + '&text=' + encodeURIComponent(newText) })
                .then(r => r.text()).then(res => { if(res === 'success') location.reload(); });
            }
        }

        function deleteComment(commentId) {
            if (confirm("Are you sure you want to delete this comment?")) {
                fetch(apiUrl, { method: 'POST', headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, body: 'action=delete_comment&sheetId=<%= sheetId %>&commentId=' + commentId })
                .then(r => r.text()).then(res => { if(res === 'success') location.reload(); });
            }
        }

        function downloadPDF() {
            const element = document.getElementById('pdf-content');
            const btn = document.getElementById('downloadBtn');
            const originalText = btn.innerHTML;
            const sheetTitle = "<%= (sheet.getTitle() != null) ? sheet.getTitle().replaceAll("[^a-zA-Z0-9]", "_") : "Cheat_Sheet" %>";
            const opt = { margin: [0.5, 0.5, 0.5, 0.5], filename: sheetTitle + '.pdf', image: { type: 'jpeg', quality: 0.98 }, html2canvas: { scale: 2, useCORS: true }, jsPDF: { unit: 'in', format: 'a4', orientation: 'portrait' } };
            btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Generating...'; btn.style.opacity = '0.8'; btn.style.pointerEvents = 'none';
            html2pdf().set(opt).from(element).save().then(() => { btn.innerHTML = originalText; btn.style.opacity = '1'; btn.style.pointerEvents = 'auto'; });
        }
    </script>
</body>
</html>