package com.elex.chatservice.translate;

/* JADX INFO: loaded from: classes3.dex */
public class TranslateData {
    private final String originalLang;
    private final String originalText;
    private final String translateText;

    public TranslateData(String str, String str2, String str3) {
        this.originalLang = str;
        this.originalText = str2;
        this.translateText = str3;
    }

    public String getOriginalLang() {
        return this.originalLang;
    }

    public String getOriginalText() {
        return this.originalText;
    }

    public String getTranslateText() {
        return this.translateText;
    }

    public String toString() {
        return "TranslateData{originalLang='" + this.originalLang + "', originalText='" + this.originalText + "', translateText='" + this.translateText + "'}";
    }
}
