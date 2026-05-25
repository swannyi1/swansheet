package com.swansheet.repository;

import java.sql.Connection;
import java.sql.PreparedStatement;

import com.swansheet.configuring.DbConnection;
import com.swansheet.model.Category;

public class Snippet {
	public boolean addCategory(Category cat) {
	    // နာမည်ကို slug အဖြစ်ပြောင်းမယ် (e.g. "Home and Health" -> "home-and-health")
	    String slug = cat.getName().toLowerCase().trim().replaceAll("[^a-z0-9]", "-");
	    
	    String sql = "INSERT INTO categories (name, slug, icon_url) VALUES (?, ?, ?)";
	    try (Connection con = DbConnection.getConnection();
	         PreparedStatement ps = con.prepareStatement(sql)) {
	        ps.setString(1, cat.getName());
	        ps.setString(2, slug);
	        ps.setString(3, cat.getIconUrl());
	        return ps.executeUpdate() > 0;
	    } catch (Exception e) { e.printStackTrace(); return false; }
	}
}

