package com.swansheet.model;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.Setter;
@Setter
@Getter
@AllArgsConstructor
public class Category {
    private int id;
    private String name;
    private String slug; // URL အတွက် (e.g., programming-cheat-sheets)
    private String iconUrl;
    // Constructor, Getter, Setter (Lombok သုံးရင် @Data)
}