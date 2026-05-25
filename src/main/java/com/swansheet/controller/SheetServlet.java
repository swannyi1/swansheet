package com.swansheet.controller;

import java.io.IOException;
import java.nio.file.Paths;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.swansheet.repository.CardRepository;
import com.swansheet.repository.SheetRepository;

@WebServlet("/sheet")
@MultipartConfig(maxFileSize = 1024 * 1024 * 5)
public class SheetServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        try {
            String title = request.getParameter("title");
            int categoryId = Integer.parseInt(request.getParameter("categoryId"));
            String description = request.getParameter("description");
            String contentMarkdown = request.getParameter("contentMarkdown");
            int userId = 1; // Temporary

            Part filePart = request.getPart("logo_file");
            String logoUrl = "";
            if (filePart != null && filePart.getSize() > 0) {
                logoUrl = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
            }

            SheetRepository sheetRepo = new SheetRepository();
            int newSheetId = sheetRepo.addSheetAndGetId(title, userId, categoryId, description, logoUrl);

            if (newSheetId > 0) {
                // 🌟 Spring Code များ ဖြုတ်ပစ်လိုက်ပါပြီ 🌟
                CardRepository cardRepo = new CardRepository();
                boolean isCardSaved = cardRepo.saveCard(newSheetId, contentMarkdown);

                if (isCardSaved) {
                    response.sendRedirect(request.getContextPath() + "/view_sheet.jsp?id=" + newSheetId);
                } else {
                    response.getWriter().println("Error saving card content.");
                }
            } else {
                response.getWriter().println("Error creating sheet in database.");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("System Error: " + e.getMessage());
        }
    }
}