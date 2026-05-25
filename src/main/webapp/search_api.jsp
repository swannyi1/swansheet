<%@ page contentType="application/json;charset=UTF-8" language="java" trimDirectiveWhitespaces="true" %>
<%@ page import="com.swansheet.repository.*, com.swansheet.model.*, java.util.List" %>
<%
    String q = request.getParameter("q");
    
    // Search ရိုက်ထည့်လိုက်တဲ့ စာသားရှိမရှိ စစ်ဆေးပါမည်
    if (q != null && !q.trim().isEmpty()) {
        SheetRepository sheetRepo = new SheetRepository();
        List<Sheet> sheets = sheetRepo.searchSheets(q);
        
        StringBuilder json = new StringBuilder("[");
        if (sheets != null) {
            for(int i = 0; i < sheets.size(); i++) {
                Sheet s = sheets.get(i);
                
                // 🌟 JSON ပျက်မသွားစေရန် အထူးစာလုံးများကို သေချာရှင်းလင်းပါမည် 🌟
                String safeTitle = (s.getTitle() != null) ? s.getTitle().replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", " ").replace("\r", " ") : "";
                String safeCreatedBy = (s.getCreatedBy() != null) ? s.getCreatedBy().replace("\\", "\\\\").replace("\"", "\\\"") : "Member";
                String safeColor = (s.getColor() != null) ? s.getColor().replace("\"", "\\\"") : "#2563eb";

                // 🌟 Frontend (index.jsp) မှ လိုအပ်သော အချက်အလက်အားလုံးကို ပို့ပေးပါမည် 🌟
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
                
                if(i < sheets.size() - 1) {
                    json.append(",");
                }
            }
        }
        json.append("]");
        
        out.print(json.toString()); // JSON Output ထုတ်ပေးသည်
    } else {
        out.print("[]"); 
    }
%>