package com.swansheet.model;

import lombok.*;
import java.sql.Timestamp;

@Data @NoArgsConstructor @AllArgsConstructor
public class Sheet {
    private int id;
    private int userId;      
    private int categoryId;  
    private String title;    
    private String slug;     
    private String description;
    private String logoUrl;  
    private String status;   
    private Timestamp createdAt;
    private Timestamp updatedAt; 
    private String createdBy; 
    private String color;     

    // 🌟 Community Features အတွက် ထပ်တိုးထားသော Fields များ 🌟
    private int viewCount;
    private int likeCount;
    private double averageRating;
}