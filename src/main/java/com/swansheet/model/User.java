package com.swansheet.model;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class User {
    private int id;
    private String username;
    private String email;         // 🌟 ဤ Email field ကို ထပ်တိုးထားပါသည်
    private String passwordHash;
    private String role;
 // ၁။ Variable ကြေညာသည့် နေရာ (အပေါ်ပိုင်း) တွင် ဒါလေး ထည့်ပါ
    private boolean banned;

    // ၂။ ဖိုင်ရဲ့ အောက်ဆုံးနား (Getter/Setter တွေရှိတဲ့နေရာ) မှာ ဒါလေးတွေ သွားထည့်ပါ
    public boolean isBanned() {
        return banned;
    }

    public void setBanned(boolean banned) {
        this.banned = banned;
    }
}