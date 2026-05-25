package com.swansheet.controller;

import com.swansheet.repository.SheetRepository;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@SuppressWarnings("serial")
@WebServlet("/SheetActionServlet")
public class SheetActionServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        if (userId == null) { response.getWriter().write("unauthorized"); return; }
        
        String action = request.getParameter("action");
        int sheetId = Integer.parseInt(request.getParameter("sheetId"));
        SheetRepository repo = new SheetRepository();
        
        try {
            if ("like".equals(action)) {
                repo.toggleLike(sheetId, userId);
                response.getWriter().write("success");
            } else if ("rate".equals(action)) {
                int rating = Integer.parseInt(request.getParameter("rating"));
                repo.addOrUpdateRating(sheetId, userId, rating);
                response.getWriter().write("success");
            } else if ("comment".equals(action)) {
                String text = request.getParameter("text");
                String parentIdStr = request.getParameter("parentId");
                Integer parentId = (parentIdStr != null && !parentIdStr.isEmpty()) ? Integer.parseInt(parentIdStr) : null;
                repo.addComment(sheetId, userId, text, parentId);
                response.getWriter().write("success");
            } else if ("edit_comment".equals(action)) {
                int commentId = Integer.parseInt(request.getParameter("commentId"));
                String text = request.getParameter("text");
                repo.editComment(commentId, userId, text);
                response.getWriter().write("success");
            } else if ("delete_comment".equals(action)) {
                int commentId = Integer.parseInt(request.getParameter("commentId"));
                repo.deleteComment(commentId, userId);
                response.getWriter().write("success");
            }
        } catch (Exception e) {
            e.printStackTrace(); response.getWriter().write("error");
        }
    }
}