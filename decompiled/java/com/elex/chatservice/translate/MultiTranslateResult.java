package com.elex.chatservice.translate;

import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes3.dex */
public class MultiTranslateResult {
    private final List<TranslateData> data;
    private Map<String, TranslateData> map;
    private final String targetLang;

    public MultiTranslateResult(String str, List<TranslateData> list) {
        this.targetLang = str;
        this.data = list;
    }

    public List<TranslateData> getData() {
        return this.data;
    }

    public String getTargetLang() {
        return this.targetLang;
    }

    public String toString() {
        return "Result{data='" + this.data + "', targetLang='" + this.targetLang + "'}";
    }
}
