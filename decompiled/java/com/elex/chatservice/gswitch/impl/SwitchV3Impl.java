package com.elex.chatservice.gswitch.impl;

import android.text.TextUtils;
import com.elex.chatservice.chatui.log.LogReportManager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatDot;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.net.URLManager;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
class SwitchV3Impl extends BaseSwitchImpl {
    private static final int MAX_RETRY_COUNT = 10;
    private static final int RETRY_TIME = 3;
    private static final String TAG = "SwitchV3Impl";
    private static final int UPLOAD_ERROR_COUNT = 1;
    private int count;
    private String[] urls;

    SwitchV3Impl(String[] strArr) {
        super(strArr[0]);
        this.urls = strArr;
    }

    @Override // com.elex.chatservice.gswitch.impl.BaseSwitchImpl, com.elex.chatservice.gswitch.impl.SwitchInterface
    public void init() {
        JSONObject jSONObjectQuerySwitch = null;
        boolean zIsSuccess = false;
        for (int i = 0; i < 10; i++) {
            for (int i2 = 0; i2 < this.urls.length; i2++) {
                try {
                    StringBuilder sb = new StringBuilder();
                    sb.append("init retryCount:");
                    int i3 = this.count + 1;
                    this.count = i3;
                    sb.append(i3);
                    sb.append(", url:");
                    sb.append(this.urls[i2]);
                    SDKLog.d(TAG, sb.toString());
                } catch (Exception e) {
                    SDKLog.e(TAG, "err:", e);
                }
                if (!TextUtils.isEmpty(this.urls[i2])) {
                    setUrl(this.urls[i2]);
                    jSONObjectQuerySwitch = querySwitch();
                    zIsSuccess = isSuccess(jSONObjectQuerySwitch);
                    if (zIsSuccess) {
                        URLManager.getInstance().setCurrentUrlIndex(i2);
                        break;
                    }
                    dot(i, this.urls[i2]);
                }
            }
            if (i == 1) {
                uploadError(false);
            }
            Thread.sleep(3000L);
        }
        if (!zIsSuccess) {
            uploadError(true);
        }
        SwitchManager.initChat(jSONObjectQuerySwitch, zIsSuccess);
    }

    private boolean isSuccess(JSONObject jSONObject) {
        return (jSONObject == null || jSONObject.length() == 0) ? false : true;
    }

    private void dot(int i, String str) {
        try {
            if (SwitchManager.isEnable(Constant.ECG_CHAT_GOOGLE_TO_ALI)) {
                if (i == 0 && this.urls[0].equals(str)) {
                    ChatDot.chatDotSwitch(this.errCode);
                }
            } else if (i == 0 && SwitchManager.URLS[0].equals(str)) {
                ChatDot.chatDotSwitch(this.errCode);
            }
        } catch (Exception unused) {
        }
    }

    private void uploadError(boolean z) {
        try {
            if (this.uploadParams == null) {
                return;
            }
            JSONObject jSONObject = new JSONObject();
            JSONObject jSONObject2 = this.uploadParams;
            jSONObject2.put("url", getUrl());
            if (z) {
                jSONObject2.put("retryEnd", 1);
            }
            jSONObject.put(LogReportManager.KEY_SWITCH, jSONObject2);
            SDKLog.d(TAG, "uploadError:" + jSONObject.toString());
            LogReportManager.reportError(jSONObject);
        } catch (Exception e) {
            SDKLog.e(TAG, "uploadError err:", e);
        }
    }
}
