package com.elex.ecg.chatui.language;

/* JADX INFO: loaded from: classes3.dex */
public class LanguageManager {
    public static String getLangKey(String str) {
        return com.elex.chatservice.model.LanguageManager.getLangByKey(str);
    }

    public static String getLangKey(String str, String str2) {
        return com.elex.chatservice.model.LanguageManager.getLangByKey(str, str2);
    }

    public static String getLangKey(String str, String str2, String str3) {
        return com.elex.chatservice.model.LanguageManager.getLangByKey(str, str2, str3);
    }
}
