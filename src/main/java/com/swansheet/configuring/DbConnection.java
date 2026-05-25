package com.swansheet.configuring;

import java.sql.Connection;
import java.sql.DriverManager;

public class DbConnection {
    public static Connection getConnection() {
    	System.out.println("good");
        Connection con = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // URL ကို ဒီအတိုင်း အတိအကျ ပြင်လိုက်ပါ
            String url = "jdbc:mysql://localhost:3306/swansheet_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
            
            con = DriverManager.getConnection(url, "root", "myanmary");
            System.out.println("✅ DB Connected Successfully!");
            
        } catch (Exception e) {
            System.out.println("❌ Connection failed: " + e.getMessage());
            e.printStackTrace();
        }
        return con;
    }
}