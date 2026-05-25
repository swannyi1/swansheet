package com.swansheet.controller;

import com.swansheet.repository.SheetRepository;
import com.swansheet.repository.UserRepository;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@SuppressWarnings("serial")
@WebServlet("/AdminActionServlet")
public class AdminActionServlet extends HttpServlet {

    private SheetRepository sheetRepo;
    private UserRepository userRepo;

    @Override
    public void init() {
        sheetRepo = new SheetRepository();
        userRepo = new UserRepository();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        
        // 🌟 Security Check 🌟
        String role = (String) session.getAttribute("role");
        if (role == null || (!role.equalsIgnoreCase("Admin") && !role.equalsIgnoreCase("Super Admin") && !role.equalsIgnoreCase("Co_Admin"))) {
            response.sendRedirect("index.jsp?error=Unauthorized Access");
            return;
        }

        String action = request.getParameter("action");

        try {
            if ("hideSheet".equals(action)) {
                // ၁။ Sheet ကို ဖျောက်ရန် (Hide)
                int sheetId = Integer.parseInt(request.getParameter("sheetId"));
                sheetRepo.hideSheet(sheetId);
                // 🌟 FIX: admin/ လမ်းကြောင်းထည့်ပေးထားပါသည် 🌟
                response.sendRedirect("admin/admin_dashboard.jsp?success=Sheet Hidden Successfully");

            } else if ("addAnnouncement".equals(action)) {
                // ၂။ ကြေညာချက် အသစ်တင်ရန် (Announcement)
                String message = request.getParameter("message");
                if (message != null && !message.trim().isEmpty()) {
                    sheetRepo.addAnnouncement(message.trim());
                }
                // 🌟 FIX: admin/ လမ်းကြောင်းထည့်ပေးထားပါသည် 🌟
                response.sendRedirect("admin/admin_dashboard.jsp?success=Announcement Added");

            } else if ("toggleBan".equals(action)) {
                // ၃။ User ကို Ban ရန် သို့မဟုတ် Unban လုပ်ရန်
                int userId = Integer.parseInt(request.getParameter("userId"));
                boolean banStatus = Boolean.parseBoolean(request.getParameter("banStatus")); 
                userRepo.toggleUserBan(userId, banStatus);
                response.sendRedirect("admin/admin_dashboard.jsp?success=User Ban Status Updated");

            } else if ("updateRole".equals(action)) {
                // ၄။ Role ပြောင်းရန်
                if (!role.equalsIgnoreCase("Super Admin")) {
                    response.sendRedirect("admin/admin_dashboard.jsp?error=Only Super Admin can change roles");
                    return;
                }
                int userId = Integer.parseInt(request.getParameter("userId"));
                String newRole = request.getParameter("newRole"); 
                userRepo.updateUserRole(userId, newRole);
                response.sendRedirect("admin/admin_dashboard.jsp?success=User Role Updated");

            } else {
                response.sendRedirect("admin/admin_dashboard.jsp?error=Invalid Action");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("admin/admin_dashboard.jsp?error=An error occurred");
        }
    }
}