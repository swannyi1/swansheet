package com.swansheet.controller;

import java.io.IOException;
import java.io.InputStream;
import java.util.Base64;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import com.swansheet.repository.CategoryRepository;

@SuppressWarnings("serial")
@WebServlet("/category")
@MultipartConfig(maxFileSize = 1024 * 1024 * 5) // 5MB limit
public class CategoryServlet extends HttpServlet {
    private CategoryRepository repo = new CategoryRepository();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String action = req.getParameter("action");
        String name = req.getParameter("name");
        String imageBase64 = req.getParameter("existing_image"); // Edit လုပ်ရင် ပုံဟောင်းကို ယူမယ်

        // Photo ကို Base64 Text ပြောင်းတဲ့ Logic
        Part filePart = req.getPart("image_file");
        if (filePart != null && filePart.getSize() > 0) {
            InputStream inputStream = filePart.getInputStream();
            byte[] imageBytes = inputStream.readAllBytes(); // ပုံကို Byte ပြောင်း
            String base64Data = Base64.getEncoder().encodeToString(imageBytes); // Text ပြောင်း
            
            // HTML <img> tag က နားလည်တဲ့ Format ပုံစံ တွဲပေးရတယ်
            String contentType = filePart.getContentType();
            imageBase64 = "data:" + contentType + ";base64," + base64Data;
        }

        if ("add".equals(action)) {
            repo.addCategory(name, imageBase64);
        } else if ("update".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            repo.updateCategory(id, name, imageBase64);
        }
        
        res.sendRedirect("admin/manage_categories.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String action = req.getParameter("action");
        if ("delete".equals(action)) {
            String idStr = req.getParameter("id");
            if (idStr != null) {
                repo.deleteCategory(Integer.parseInt(idStr));
            }
        }
        res.sendRedirect("admin/manage_categories.jsp");
    }
}