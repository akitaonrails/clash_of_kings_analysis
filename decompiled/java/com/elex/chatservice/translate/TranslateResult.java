package com.elex.chatservice.translate;

/* JADX INFO: loaded from: classes3.dex */
public class TranslateResult {
    private String message;
    private String originalLang;
    private String targetLang;

    public TranslateResult(String str, String str2, String str3) {
        this.originalLang = str;
        this.targetLang = str2;
        this.message = str3;
    }

    public String getOriginalLang() {
        return this.originalLang;
    }

    public String getTargetLang() {
        return this.targetLang;
    }

    public String getMessage() {
        return this.message;
    }

    public String toString() {
        return "Result{originalLang='" + this.originalLang + "', targetLang='" + this.targetLang + "', message='" + this.message + "'}";
    }
}
