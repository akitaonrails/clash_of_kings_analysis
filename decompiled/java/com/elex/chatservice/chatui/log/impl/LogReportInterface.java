package com.elex.chatservice.chatui.log.impl;

import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public interface LogReportInterface {
    void reportChat(JSONObject jSONObject);

    void reportError(String str, String str2, JSONObject jSONObject);

    void reportError(JSONObject jSONObject);

    public static class Factory {
        public static LogReportInterface create(String str) {
            return new LogReportV1Impl(str);
        }
    }
}
