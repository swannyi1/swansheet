package com.swansheet.repository;

import com.swansheet.configuring.DbConnection;
import com.swansheet.model.Category;
import java.sql.*;
import java.util.*;

public class CategoryRepository {

    public List<Category> getAllCategories() {
        List<Category> list = new ArrayList<>();
        try (Connection con = DbConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery("SELECT * FROM categories")) {
            while(rs.next()) {
                list.add(new Category(rs.getInt("id"), rs.getString("name"), rs.getString("slug"), rs.getString("icon_url")));
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    public Category getCategoryById(int id) {
        try (Connection con = DbConnection.getConnection();
             PreparedStatement ps = con.prepareStatement("SELECT * FROM categories WHERE id = ?")) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return new Category(rs.getInt("id"), rs.getString("name"), rs.getString("slug"), rs.getString("icon_url"));
            }
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }

    public boolean addCategory(String name, String iconUrl) {
        String slug = name.toLowerCase().trim().replaceAll("[^a-z0-9]", "-");
        try (Connection con = DbConnection.getConnection();
             PreparedStatement ps = con.prepareStatement("INSERT INTO categories (name, slug, icon_url) VALUES (?, ?, ?)")) {
            ps.setString(1, name);
            ps.setString(2, slug);
            ps.setString(3, iconUrl);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public boolean updateCategory(int id, String name, String iconUrl) {
        String slug = name.toLowerCase().trim().replaceAll("[^a-z0-9]", "-");
        try (Connection con = DbConnection.getConnection();
             PreparedStatement ps = con.prepareStatement("UPDATE categories SET name=?, slug=?, icon_url=? WHERE id=?")) {
            ps.setString(1, name);
            ps.setString(2, slug);
            ps.setString(3, iconUrl);
            ps.setInt(4, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public boolean deleteCategory(int id) {
        try (Connection con = DbConnection.getConnection();
             PreparedStatement ps = con.prepareStatement("DELETE FROM categories WHERE id = ?")) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }
}