package com.swansheet.repository;

import com.swansheet.configuring.DbConnection;
import com.swansheet.model.Sheet;
import com.swansheet.model.Comment; 
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class SheetRepository {

    public SheetRepository() {}

    public List<Sheet> getAllSheets() {
        List<Sheet> sheets = new ArrayList<>();
        String sql = "SELECT s.*, u.username, " +
                     "(SELECT COUNT(*) FROM sheet_likes WHERE sheet_id = s.id) AS like_count, " +
                     "(SELECT IFNULL(AVG(rating_value), 0) FROM sheet_ratings WHERE sheet_id = s.id) AS avg_rating " +
                     "FROM sheets s JOIN users u ON s.user_id = u.id WHERE s.is_deleted = 0 ORDER BY s.id DESC";
        try (Connection con = DbConnection.getConnection(); Statement st = con.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                Sheet sheet = mapResultSetToSheet(rs);
                sheet.setCreatedBy(rs.getString("username"));
                sheets.add(sheet);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return sheets;
    }

    public List<Sheet> getSheetsByCategory(int categoryId) {
        List<Sheet> sheets = new ArrayList<>();
        String sql = "SELECT s.*, u.username, " +
                     "(SELECT COUNT(*) FROM sheet_likes WHERE sheet_id = s.id) AS like_count, " +
                     "(SELECT IFNULL(AVG(rating_value), 0) FROM sheet_ratings WHERE sheet_id = s.id) AS avg_rating " +
                     "FROM sheets s JOIN users u ON s.user_id = u.id WHERE s.category_id = ? AND s.is_deleted = 0 ORDER BY s.id DESC";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, categoryId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Sheet sheet = mapResultSetToSheet(rs);
                    sheet.setCreatedBy(rs.getString("username"));
                    sheets.add(sheet);
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return sheets;
    }

    public List<Sheet> getUserSheets(int userId) {
        List<Sheet> sheets = new ArrayList<>();
        String sql = "SELECT s.*, " +
                     "(SELECT COUNT(*) FROM sheet_likes WHERE sheet_id = s.id) AS like_count, " +
                     "(SELECT IFNULL(AVG(rating_value), 0) FROM sheet_ratings WHERE sheet_id = s.id) AS avg_rating " +
                     "FROM sheets s WHERE s.user_id = ? AND s.is_deleted = 0 ORDER BY s.id DESC";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) { sheets.add(mapResultSetToSheet(rs)); }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return sheets;
    }

    public int addSheetAndGetId(String title, int userId, int categoryId, String description, String color) {
        String slug = (title != null) ? title.toLowerCase().replaceAll("[^a-z0-9]+", "-") : "";
        String sql = "INSERT INTO sheets (title, user_id, category_id, description, color, slug, status) VALUES (?, ?, ?, ?, ?, ?, 'Active')";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, title); ps.setInt(2, userId); ps.setInt(3, categoryId); ps.setString(4, description); ps.setString(5, color); ps.setString(6, slug);
            if (ps.executeUpdate() > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) { if (rs.next()) return rs.getInt(1); }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return -1;
    }

    public boolean updateUserSheet(int sheetId, int userId, String title, int categoryId, String description) {
        String sql = "UPDATE sheets SET title = ?, category_id = ?, description = ? WHERE id = ? AND user_id = ?";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, title); ps.setInt(2, categoryId); ps.setString(3, description); ps.setInt(4, sheetId); ps.setInt(5, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public Sheet getSheetById(int id) {
        Sheet sheet = null;
        String sql = "SELECT s.*, u.username, " +
                     "(SELECT COUNT(*) FROM sheet_likes WHERE sheet_id = s.id) AS like_count, " +
                     "(SELECT IFNULL(AVG(rating_value), 0) FROM sheet_ratings WHERE sheet_id = s.id) AS avg_rating " +
                     "FROM sheets s JOIN users u ON s.user_id = u.id WHERE s.id = ? AND s.is_deleted = 0";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    sheet = mapResultSetToSheet(rs);
                    sheet.setCreatedBy(rs.getString("username"));
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return sheet;
    }

    public List<Sheet> searchSheets(String keyword) {
        List<Sheet> sheets = new ArrayList<>();
        String sql = "SELECT s.*, u.username, " +
                     "(SELECT COUNT(*) FROM sheet_likes WHERE sheet_id = s.id) AS like_count, " +
                     "(SELECT IFNULL(AVG(rating_value), 0) FROM sheet_ratings WHERE sheet_id = s.id) AS avg_rating " +
                     "FROM sheets s JOIN users u ON s.user_id = u.id WHERE (s.title LIKE ? OR s.description LIKE ?) AND s.is_deleted = 0";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            String searchKey = "%" + keyword + "%";
            ps.setString(1, searchKey); ps.setString(2, searchKey);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) { 
                    Sheet sheet = mapResultSetToSheet(rs);
                    sheet.setCreatedBy(rs.getString("username"));
                    sheets.add(sheet); 
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return sheets;
    }

    public boolean deleteSheet(int sheetId) {
        String sql = "UPDATE sheets SET is_deleted = 1 WHERE id = ?";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, sheetId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public List<Sheet> getTrendingSheets() {
        List<Sheet> sheets = new ArrayList<>();
        String sql = "SELECT s.*, u.username, " +
                     "(SELECT COUNT(*) FROM sheet_likes WHERE sheet_id = s.id) AS like_count, " +
                     "(SELECT IFNULL(AVG(rating_value), 0) FROM sheet_ratings WHERE sheet_id = s.id) AS avg_rating " +
                     "FROM sheets s JOIN users u ON s.user_id = u.id WHERE s.is_deleted = 0 ORDER BY s.view_count DESC, s.id DESC LIMIT 6";
        try (Connection con = DbConnection.getConnection(); Statement st = con.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                Sheet sheet = mapResultSetToSheet(rs);
                sheet.setCreatedBy(rs.getString("username"));
                sheets.add(sheet);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return sheets;
    }

    // ==========================================
    // 🌟 COMMUNITY FEATURES METHODS 🌟
    // ==========================================

    public void incrementViewCount(int sheetId) {
        String sql = "UPDATE sheets SET view_count = view_count + 1 WHERE id = ?";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, sheetId); ps.executeUpdate();
        } catch (Exception e) { e.printStackTrace(); }
    }

    public boolean toggleLike(int sheetId, int userId) {
        String checkSql = "SELECT * FROM sheet_likes WHERE sheet_id = ? AND user_id = ?";
        boolean isLiked = false;
        try (Connection con = DbConnection.getConnection(); PreparedStatement checkPs = con.prepareStatement(checkSql)) {
            checkPs.setInt(1, sheetId); checkPs.setInt(2, userId);
            try (ResultSet rs = checkPs.executeQuery()) { if (rs.next()) isLiked = true; }
            
            String actionSql = isLiked ? "DELETE FROM sheet_likes WHERE sheet_id = ? AND user_id = ?" 
                                       : "INSERT INTO sheet_likes (sheet_id, user_id) VALUES (?, ?)";
            try (PreparedStatement actionPs = con.prepareStatement(actionSql)) {
                actionPs.setInt(1, sheetId); actionPs.setInt(2, userId);
                actionPs.executeUpdate();
                return !isLiked;
            }
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public int getUserRating(int sheetId, int userId) {
        String sql = "SELECT rating_value FROM sheet_ratings WHERE sheet_id = ? AND user_id = ?";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, sheetId); ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt("rating_value");
            }
        } catch (Exception e) { e.printStackTrace(); }
        return 0;
    }

    public boolean addOrUpdateRating(int sheetId, int userId, int rating) {
        String sql = "INSERT INTO sheet_ratings (sheet_id, user_id, rating_value) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE rating_value = ?";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, sheetId); ps.setInt(2, userId); ps.setInt(3, rating); ps.setInt(4, rating);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public boolean addComment(int sheetId, int userId, String text, Integer parentId) {
        String sql = "INSERT INTO sheet_comments (sheet_id, user_id, comment_text, parent_id) VALUES (?, ?, ?, ?)";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, sheetId); ps.setInt(2, userId); ps.setString(3, text);
            if (parentId != null) ps.setInt(4, parentId); else ps.setNull(4, Types.INTEGER);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public List<Comment> getCommentsBySheetId(int sheetId) {
        List<Comment> allComments = new ArrayList<>();
        String sql = "SELECT c.*, u.username FROM sheet_comments c JOIN users u ON c.user_id = u.id WHERE c.sheet_id = ? ORDER BY c.created_at ASC";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, sheetId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Comment c = new Comment();
                    c.setId(rs.getInt("id")); c.setSheetId(rs.getInt("sheet_id"));
                    c.setUserId(rs.getInt("user_id")); c.setCommentText(rs.getString("comment_text"));
                    c.setCreatedAt(rs.getTimestamp("created_at")); c.setUsername(rs.getString("username"));
                    
                    int parentId = rs.getInt("parent_id");
                    c.setParentId(rs.wasNull() ? null : parentId);
                    allComments.add(c);
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        
        List<Comment> parentComments = new ArrayList<>();
        for (Comment c : allComments) {
            if (c.getParentId() == null) {
                parentComments.add(c);
            } else {
                for (Comment parent : allComments) {
                    if (parent.getId() == c.getParentId()) { parent.getReplies().add(c); break; }
                }
            }
        }
        return parentComments;
    }

    public boolean editComment(int commentId, int userId, String newText) {
        String sql = "UPDATE sheet_comments SET comment_text = ? WHERE id = ? AND user_id = ?";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, newText); ps.setInt(2, commentId); ps.setInt(3, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public boolean deleteComment(int commentId, int userId) {
        try (Connection con = DbConnection.getConnection()) {
            String check = "SELECT user_id FROM sheet_comments WHERE id = ?";
            try (PreparedStatement ps = con.prepareStatement(check)) {
                ps.setInt(1, commentId);
                ResultSet rs = ps.executeQuery();
                if (rs.next() && rs.getInt("user_id") == userId) {
                    try (PreparedStatement ps1 = con.prepareStatement("DELETE FROM sheet_comments WHERE parent_id = ?")) {
                        ps1.setInt(1, commentId); ps1.executeUpdate();
                    }
                    try (PreparedStatement ps2 = con.prepareStatement("DELETE FROM sheet_comments WHERE id = ?")) {
                        ps2.setInt(1, commentId); return ps2.executeUpdate() > 0;
                    }
                }
            }
        } catch (Exception e) { e.printStackTrace(); }
        return false;
    }

    private Sheet mapResultSetToSheet(ResultSet rs) throws SQLException {
        Sheet sheet = new Sheet();
        sheet.setId(rs.getInt("id"));
        sheet.setTitle(rs.getString("title"));
        sheet.setUserId(rs.getInt("user_id"));
        sheet.setCategoryId(rs.getInt("category_id"));
        sheet.setDescription(rs.getString("description"));
        sheet.setLogoUrl(rs.getString("logo_url"));
        sheet.setSlug(rs.getString("slug"));
        sheet.setStatus(rs.getString("status"));
        
        try { sheet.setColor(rs.getString("color")); } catch (SQLException e) { sheet.setColor("#2563eb"); }
        try { sheet.setCreatedAt(rs.getTimestamp("created_at")); } catch (SQLException e) {}
        try { sheet.setUpdatedAt(rs.getTimestamp("updated_at")); } catch (SQLException e) {}
        
        try { sheet.setViewCount(rs.getInt("view_count")); } catch (SQLException e) {}
        try { sheet.setLikeCount(rs.getInt("like_count")); } catch (SQLException e) {}
        try { sheet.setAverageRating(rs.getDouble("avg_rating")); } catch (SQLException e) {}
        
        return sheet;
    }

    // ==========================================
    // 🌟 ADMIN & MODERATION FEATURES 🌟
    // ==========================================

    // ၁။ Report Feature (User က Sheet ကို Report လုပ်ရန်)
    public boolean reportSheet(int sheetId, int userId, String reason) {
        String sql = "INSERT INTO sheet_reports (sheet_id, user_id, reason) VALUES (?, ?, ?)";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, sheetId);
            ps.setInt(2, userId);
            ps.setString(3, reason);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { 
            e.printStackTrace(); 
            return false; 
        }
    }

    // ၂။ Hide Feature (Admin က မကောင်းတဲ့ Sheet ကို ဖျောက်ထားရန်)
    public boolean hideSheet(int sheetId) {
        String sql = "UPDATE sheets SET status = 'Hidden' WHERE id = ?";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, sheetId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { 
            e.printStackTrace(); 
            return false; 
        }
    }

    // ၃။ Announcement ထည့်ရန် (Admin က ကြေညာချက် အသစ်တင်ရန်)
    public boolean addAnnouncement(String message) {
        String sql = "INSERT INTO announcements (message) VALUES (?)";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, message);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { 
            e.printStackTrace(); 
            return false; 
        }
    }

    // ၄။ နောက်ဆုံးတင်ထားတဲ့ Announcement ကို ဆွဲထုတ်ရန် (User တွေ Dashboard မှာ ပြဖို့)
    public String getLatestAnnouncement() {
        String sql = "SELECT message FROM announcements WHERE is_active = 1 ORDER BY id DESC LIMIT 1";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getString("message");
            }
        } catch (Exception e) { 
            e.printStackTrace(); 
        }
        return null;
    }
}