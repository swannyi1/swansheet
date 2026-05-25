package com.swansheet.repository;

import com.swansheet.configuring.DbConnection;
import com.swansheet.model.User;
import org.mindrot.jbcrypt.BCrypt; 
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class UserRepository {

    /**
     * အသုံးပြုသူအသစ်ကို Database ထဲသို့ ထည့်သွင်းခြင်း (Register)
     */
    @SuppressWarnings("unused")
    public boolean registerUser(String username, String email, String password, String role) {
        // ၁။ Password ကို စာဝှက် (Hash) လုပ်ခြင်း
        String hashedPw = BCrypt.hashpw(password, BCrypt.gensalt());
        
        String sql = "INSERT INTO users (username, email, password_hash, role) VALUES (?, ?, ?, ?)";
        
        try (Connection con = DbConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            if (con == null) return false;

            ps.setString(1, username);
            ps.setString(2, email);      
            ps.setString(3, hashedPw);
            ps.setString(4, role);
            
            return ps.executeUpdate() > 0; 
            
        } catch (Exception e) {
            System.out.println("❌ Register Error: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    /**
     * အသုံးပြုသူ၏ Email နှင့် Password ကို စစ်ဆေးခြင်း (Login)
     */
    @SuppressWarnings("unused")
    public User loginUser(String email, String password) {
        String sql = "SELECT * FROM users WHERE email = ?";
        
        try (Connection con = DbConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            if (con == null) return null;

            ps.setString(1, email);      
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                String storedHash = rs.getString("password_hash");
                
                // ၂။ BCrypt သုံးပြီး Password အမှန်ဟုတ်မဟုတ် တိုက်စစ်ခြင်း
                if (BCrypt.checkpw(password, storedHash)) {
                    
                    // 🌟 Ban ခံထားရသူဆိုရင် Login ဝင်ခွင့်မပေးပါ 🌟
                    boolean isBanned = false;
                    try { isBanned = rs.getBoolean("is_banned"); } catch (Exception ignored) {}
                    if (isBanned) {
                        System.out.println("❌ ဤအကောင့်သည် Ban ခံထားရပါသည်။");
                        return null; // Ban ထားရင် null ပြန်မည်
                    }

                    User user = new User();
                    user.setId(rs.getInt("id"));
                    user.setUsername(rs.getString("username"));
                    user.setPasswordHash(storedHash);
                    
                    try { user.setRole(rs.getString("role")); } catch (Exception e) {}
                    try { user.setEmail(rs.getString("email")); } catch (Exception e) {}

                    return user;
                } else {
                    System.out.println("❌ Password မမှန်ပါ။");
                }
            } else {
                System.out.println("❌ Email မရှိပါ။");
            }
        } catch (Exception e) {
            System.out.println("❌ Login Error: " + e.getMessage());
            e.printStackTrace();
        }
        return null; 
    }

    // ==========================================
    // 🌟 ADMIN & USER MANAGEMENT FEATURES 🌟
    // ==========================================

    /**
     * User အားလုံးကို Database မှ ဆွဲထုတ်ခြင်း (Admin Dashboard အတွက်)
     */
    public List<User> getAllUsers() {
        List<User> users = new ArrayList<>();
        String sql = "SELECT * FROM users ORDER BY id DESC";
        try (Connection con = DbConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                User user = new User();
                user.setId(rs.getInt("id"));
                user.setUsername(rs.getString("username"));
                
                try { user.setEmail(rs.getString("email")); } catch (Exception e) {}
                try { user.setRole(rs.getString("role")); } catch (Exception e) {}
                try { user.setBanned(rs.getBoolean("is_banned")); } catch (Exception e) {}
                
                users.add(user);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return users;
    }

    /**
     * User ကို Ban လုပ်ရန် / Ban ဖြုတ်ပေးရန်
     */
    public boolean toggleUserBan(int userId, boolean banStatus) {
        String sql = "UPDATE users SET is_banned = ? WHERE id = ?";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, banStatus ? 1 : 0);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { 
            e.printStackTrace(); 
            return false; 
        }
    }

    /**
     * Role ပြောင်းရန် (Super Admin က တခြား User ကို Admin / Co_Admin အဖြစ် ရာထူးတိုးပေးရန်)
     */
    public boolean updateUserRole(int userId, String newRole) {
        String sql = "UPDATE users SET role = ? WHERE id = ?";
        try (Connection con = DbConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, newRole);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { 
            e.printStackTrace(); 
            return false; 
        }
    }
}