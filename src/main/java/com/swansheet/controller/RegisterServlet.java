package com.swansheet.controller;

import com.swansheet.repository.UserRepository;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@SuppressWarnings("serial")
@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {
    
    private UserRepository userRepository;

    @Override
    public void init() {
        userRepository = new UserRepository();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.getRequestDispatcher("/register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String username = request.getParameter("username");
        String email = request.getParameter("email");       // 🌟 Form မှ Email ကို ယူမည်
        String password = request.getParameter("password");
        
        String role = "User"; 

        // 🌟 Repository သို့ username, email, password အားလုံး ပို့ပေးမည်
        boolean isRegistered = userRepository.registerUser(username, email, password, role);

        if (isRegistered) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?success=1");
        } else {
            request.setAttribute("error", "Email (သို့) Username အသုံးပြုပြီးသား ဖြစ်နေနိုင်ပါသည်။");
            doGet(request, response);
        }
    }
}