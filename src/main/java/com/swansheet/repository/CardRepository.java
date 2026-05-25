package com.swansheet.repository;

import com.swansheet.configuring.DbConnection;
import java.sql.*;

public class CardRepository {

    public CardRepository() {}

    // 🌟 ဤနေရာတွင် ORDER BY id DESC ထည့်လိုက်သဖြင့် အသစ်ဆုံးဒေတာကိုသာ ပြပါလိမ့်မည် 🌟
    public String getCardBySheetId(int sheetId) {
        String sql = "SELECT content_markdown FROM cards WHERE sheet_id = ? ORDER BY id DESC LIMIT 1";
        try (Connection con = DbConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, sheetId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String result = rs.getString("content_markdown");
                    return (result != null) ? result : "";
                }
            }
        } catch (Exception e) { 
            e.printStackTrace(); 
        }
        return "";
    }

    public boolean saveCard(int sheetId, String contentMarkdown) {
        // sheet_id သည် UNIQUE ဖြစ်နေမှသာ ON DUPLICATE KEY UPDATE က အလုပ်လုပ်ပါမည်
        String sql = "INSERT INTO cards (sheet_id, content_markdown, title) VALUES (?, ?, 'Shortcuts') " +
                     "ON DUPLICATE KEY UPDATE content_markdown = ?";
        try (Connection con = DbConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, sheetId);
            ps.setString(2, contentMarkdown);
            ps.setString(3, contentMarkdown);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { 
            e.printStackTrace(); 
            return false; 
        }
    }

    public boolean updateCard(int sheetId, String newContentMarkdown) {
        String sql = "UPDATE cards SET content_markdown = ? WHERE sheet_id = ?";
        try (Connection con = DbConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, newContentMarkdown);
            ps.setInt(2, sheetId);
            int rows = ps.executeUpdate();
            return rows > 0;
        } catch (Exception e) { 
            e.printStackTrace(); 
            return false; 
        }
    }
}