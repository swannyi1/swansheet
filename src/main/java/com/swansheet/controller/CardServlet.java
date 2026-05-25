package com.swansheet.controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DriverManagerDataSource;

import com.swansheet.repository.CardRepository;

@WebServlet("/card")
public class CardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        // မြန်မာစာ (သို့) Markdown အထူးသင်္ကေတများ မှန်ကန်စွာ ဝင်စေရန် Encoding သတ်မှတ်ပေးခြင်း
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        try {
            // ၁။ Form ထဲကလာတဲ့ Sheet ID နဲ့ Markdown စာသားတွေကို ဖမ်းယူမယ်
            int sheetId = Integer.parseInt(request.getParameter("sheetId"));
            String contentMarkdown = request.getParameter("contentMarkdown");

            // ၂။ Database ချိတ်ဆက်မှု တည်ဆောက်မယ်
            DriverManagerDataSource dataSource = new DriverManagerDataSource();
            dataSource.setDriverClassName("com.mysql.cj.jdbc.Driver");
            
            // ⚠️ မှတ်ချက်: swansheet_db, root, password နေရာတွင် သင့်စက်မှ အချက်အလက်များအတိုင်း ပြင်ပါ ⚠️
            dataSource.setUrl("jdbc:mysql://localhost:3306/swansheet_db"); 
            dataSource.setUsername("root");
            dataSource.setPassword("myanmary");
            
            @SuppressWarnings("unused")
			JdbcTemplate jdbcTemplate = new JdbcTemplate(dataSource);
            CardRepository cardRepo = new CardRepository();

            // ၃။ Database ထဲကို သိမ်းပါမယ် (Upsert လုပ်ပေးမယ့် Method ပါ)
            boolean isSaved = cardRepo.saveCard(sheetId, contentMarkdown);

            // ၄။ သိမ်းတာ အောင်မြင်ရင် Sheet ဖတ်တဲ့ စာမျက်နှာကို တန်းသွားမယ်
            if (isSaved) {
                response.sendRedirect(request.getContextPath() + "/view_sheet.jsp?id=" + sheetId);
            } else {
                // မအောင်မြင်ရင် Manage စာမျက်နှာကိုပဲ Error နဲ့ ပြန်ပို့မယ်
                response.sendRedirect(request.getContextPath() + "/admin/manage_cards.jsp?sheetId=" + sheetId + "&error=true");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            // System Error တစ်ခုခုတက်ခဲ့ရင် Manage Sheets ဆီ ပြန်ပို့မယ်
            response.sendRedirect(request.getContextPath() + "/admin/manage_sheets.jsp?error=exception");
        }
    }
}