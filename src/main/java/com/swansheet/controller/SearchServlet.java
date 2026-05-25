package com.swansheet.controller;

import com.swansheet.model.Sheet;
import com.swansheet.repository.SheetRepository;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@SuppressWarnings("serial")
// 🌟 index.jsp ကနေ အလွယ်တကူ လှမ်းခေါ်လို့ရအောင် လမ်းကြောင်းကို ပြင်ပေးထားသည် 🌟
@WebServlet("/SearchServlet")
public class SearchServlet extends HttpServlet {
    
    private SheetRepository repo;

    @Override
    public void init() {
        repo = new SheetRepository();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        request.setCharacterEncoding("UTF-8"); 

        String keyword = request.getParameter("q");
        PrintWriter out = response.getWriter();

        if (keyword == null || keyword.trim().isEmpty()) {
            out.print("[]"); 
            out.flush();
            return;
        }

        List<Sheet> results = repo.searchSheets(keyword.trim());

        StringBuilder json = new StringBuilder("[");
        if (results != null) {
            for (int i = 0; i < results.size(); i++) {
                Sheet s = results.get(i);
                
                String safeTitle = (s.getTitle() != null) ? s.getTitle().replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ").replace("\r", " ") : "";
                String safeCreatedBy = (s.getCreatedBy() != null) ? s.getCreatedBy().replace("\\", "\\\\").replace("\"", "\\\"") : "Member";
                String safeColor = (s.getColor() != null) ? s.getColor().replace("\"", "\\\"") : "#2563eb";

                json.append("{")
                    .append("\"id\":").append(s.getId()).append(",")
                    .append("\"title\":\"").append(safeTitle).append("\",")
                    .append("\"userId\":").append(s.getUserId()).append(",")
                    .append("\"createdBy\":\"").append(safeCreatedBy).append("\",")
                    .append("\"color\":\"").append(safeColor).append("\",")
                    .append("\"viewCount\":").append(s.getViewCount()).append(",")
                    .append("\"likeCount\":").append(s.getLikeCount()).append(",")
                    .append("\"averageRating\":").append(s.getAverageRating())
                    .append("}");
                
                if (i < results.size() - 1) {
                    json.append(",");
                }
            }
        }
        json.append("]");

        out.print(json.toString());
        out.flush();
    }
}