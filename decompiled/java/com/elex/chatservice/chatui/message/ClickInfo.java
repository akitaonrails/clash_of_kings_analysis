package com.elex.chatservice.chatui.message;

import android.content.Context;
import android.text.TextUtils;
import com.elex.chatservice.chatui.ChatUIManager;
import com.elex.chatservice.chatui.log.LogReportManager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.webview.WebViewActivity;
import com.elex.chatservice.controller.ChatServiceController;
import java.lang.reflect.Method;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class ClickInfo {
    private static final String TAG = "ClickInfo";
    private static final String WEB_VIEW_PARAM = "{WebActivityManager.getUrlParams}";
    protected int jumpType;
    protected String jumpUrl;
    protected String param;

    public JSONObject toJson() {
        JSONObject jSONObject = new JSONObject();
        try {
            jSONObject.putOpt("jumpType", Integer.valueOf(this.jumpType));
            jSONObject.putOpt("jumpUrl", this.jumpUrl);
            jSONObject.putOpt("param", this.param);
        } catch (Exception e) {
            SDKLog.d(TAG, "toJson err:", e);
        }
        return jSONObject;
    }

    public void gotoWebView(Context context) {
        if (TextUtils.isEmpty(this.jumpUrl)) {
            return;
        }
        String webViewParam = MessageClickManager.getInstance().getWebViewParam();
        String strReplace = this.jumpUrl.replace(WEB_VIEW_PARAM, webViewParam);
        SDKLog.d(TAG, "jump web view url:" + strReplace);
        WebViewActivity.showActivity(context, strReplace);
        LogReportManager.reportClick(webViewParam);
    }

    public void gotoGame(Context context) {
        if (TextUtils.isEmpty(this.param)) {
            return;
        }
        if (ChatUIManager.enableChatUI()) {
            try {
                Method declaredMethod = Class.forName("com.elex.ecg.chatui.helper.GameAction").getDeclaredMethod("commonMessageClick", String.class);
                if (declaredMethod != null) {
                    declaredMethod.invoke(null, this.param);
                }
            } catch (Exception e) {
                SDKLog.d(TAG, "commonMessageClick err:", e);
            }
        } else {
            ChatServiceController.doHostAction("commonMessageClick", "", "", this.param, true);
        }
        LogReportManager.reportClick(this.param);
    }

    public void gotoGameWait(Context context) {
        if (TextUtils.isEmpty(this.param)) {
            return;
        }
        MessageClickManager.getInstance().handlerGameWaitClick(this.param);
    }

    public String toString() {
        return "ClickInfo{jumpType=" + this.jumpType + ", jumpUrl='" + this.jumpUrl + "', param='" + this.param + "'}";
    }

    public static ClickInfo parse(String str) {
        try {
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("Json is null!");
            }
            return parse(new JSONObject(str));
        } catch (Exception e) {
            SDKLog.e(TAG, "parse click err:", e);
            return null;
        }
    }

    public static ClickInfo parse(JSONObject jSONObject) {
        try {
            if (jSONObject == null) {
                throw new IllegalArgumentException("Click Info is null!");
            }
            ClickInfo clickInfo = new ClickInfo();
            clickInfo.jumpType = jSONObject.optInt("jumpType");
            clickInfo.jumpUrl = jSONObject.optString("jumpUrl");
            clickInfo.param = jSONObject.optString("param");
            return clickInfo;
        } catch (Exception unused) {
            return null;
        }
    }
}
