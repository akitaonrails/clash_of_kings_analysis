package com.elex.chatservice.chatui.log;

import com.elex.chatservice.chatui.log.impl.LogReportInterface;
import com.elex.chatservice.chatui.webview.WebViewActivity;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.net.URLManager;
import com.elex.chatservice.net.WebSocketManager;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class LogReportManager {
    public static final String KEY_CHAT = "UseNewChatRate";
    public static final String KEY_CLICK = "ECGClickPost3940";
    public static final String KEY_CONFIG = "ecgglobalconfig";
    public static final String KEY_SWITCH = "ecgswitch";
    private static final String TAG = "LogReportManager";
    private static final String URL = "https://cdn-service.middle.elexapp.com/public/client_log";

    public static void reportError(String str, String str2, JSONObject jSONObject) {
        LogReportInterface.Factory.create(URLManager.getInstance().getFuncURL(URLManager.CLIENT_LOG_URL_PATH, URL)).reportError(str, str2, jSONObject);
    }

    public static void reportError(JSONObject jSONObject) {
        LogReportInterface.Factory.create(URLManager.getInstance().getFuncURL(URLManager.CLIENT_LOG_URL_PATH, URL)).reportError(jSONObject);
    }

    public static void reportChat(boolean z) {
        try {
            if (SwitchManager.isDisable(Constant.CHAT_USE_NEW_CHAT)) {
                SDKLog.d(TAG, "reportChat is disable!");
                return;
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("tag", KEY_CHAT);
            jSONObject.put("appId", WebSocketManager.getAppId());
            jSONObject.put("uid", UserManager.getInstance().getCurrentUserId());
            JSONObject jSONObject2 = new JSONObject();
            jSONObject2.put("useNewChat", z ? 1 : 0);
            jSONObject.put(WebViewActivity.EXTRA_KEY, jSONObject2);
            LogReportInterface.Factory.create(URLManager.getInstance().getFuncURL(URLManager.CLIENT_LOG_URL_PATH, URL)).reportChat(jSONObject);
        } catch (Exception e) {
            SDKLog.d(TAG, "reportChat err:", e);
        }
    }

    public static void reportClick(String str) {
        try {
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("tag", KEY_CLICK);
            jSONObject.put("param", str);
            LogReportInterface.Factory.create(URLManager.getInstance().getFuncURL(URLManager.CLIENT_LOG_URL_PATH, URL)).reportChat(jSONObject);
        } catch (Exception e) {
            SDKLog.d(TAG, "reportClick err:", e);
        }
    }
}
