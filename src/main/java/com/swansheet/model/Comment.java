package com.swansheet.model;

import lombok.*;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

@Data @NoArgsConstructor @AllArgsConstructor
public class Comment {
    private int id;
    private int sheetId;
    private int userId;
    private String commentText;
    private Timestamp createdAt;
    private String username; 
    
    // 🌟 Reply feature အတွက် ထပ်တိုးရန် 🌟
    private Integer parentId; 
    private List<Comment> replies = new ArrayList<>();
}