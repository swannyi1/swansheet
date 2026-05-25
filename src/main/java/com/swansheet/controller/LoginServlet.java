package com.swansheet.controller;

import com.swansheet.model.User;
import com.swansheet.repository.UserRepository;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@SuppressWarnings("serial")
@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    
    private UserRepository userRepository;

    @Override
    public void init() {
        userRepository = new UserRepository();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
            
        // 🌟 Form ထဲကနေ username အစား email ကို လှမ်းယူပါမည်
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        
        // 🌟 Email ဖြင့် စစ်ဆေးရန် loginUser သို့ ပို့ပေးမည်
        User user = userRepository.loginUser(email, password);
        
        if (user != null) {
            HttpSession session = request.getSession();
            
            session.setAttribute("loggedInUser", user);
            session.setAttribute("userId", user.getId()); 
            session.setAttribute("username", user.getUsername()); 
            session.setAttribute("role", user.getRole());

            if ("Admin".equalsIgnoreCase(user.getRole())) {
                response.sendRedirect(request.getContextPath() + "/admin/admin_dashboard.jsp");
            } 
            else {
                response.sendRedirect(request.getContextPath() + "/index.jsp");
            }
            
        } else {
            request.setAttribute("error", "Email သို့မဟုတ် Password မှားနေပါသည်။");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }
}