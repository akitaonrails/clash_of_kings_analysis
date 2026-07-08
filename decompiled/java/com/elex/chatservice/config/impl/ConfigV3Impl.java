package com.elex.chatservice.config.impl;

import android.text.TextUtils;
import com.elex.chatservice.chatui.log.LogReportManager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.config.ConfigManager;
import com.elex.chatservice.controller.ChatDot;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.ndk.ECGNativeJniWrapper;
import java.util.HashMap;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
class ConfigV3Impl extends BaseConfigImpl {
    private static final int MAX_RETRY_COUNT = 10;
    private static final int RETRY_TIME = 3;
    private static final String TAG = "ConfigV3Impl";
    private static final int UPLOAD_ERROR_COUNT = 1;
    private int count;
    private String[] urls;

    ConfigV3Impl(String[] strArr) {
        super(null);
        this.count = 1;
        this.urls = strArr == null ? new String[0] : strArr;
    }

    @Override // com.elex.chatservice.config.impl.BaseConfigImpl, com.elex.chatservice.config.impl.ConfigInterface
    public void initConfig() {
        boolean zIsSuccess = false;
        loop0: for (int i = 0; i < 10; i++) {
            for (int i2 = 0; i2 < this.urls.length; i2++) {
                try {
                    StringBuilder sb = new StringBuilder();
                    sb.append("init retryCount:");
                    int i3 = this.count;
                    this.count = i3 + 1;
                    sb.append(i3);
                    sb.append(", url:");
                    sb.append(this.urls[i2]);
                    SDKLog.d(TAG, sb.toString());
                    if (!TextUtils.isEmpty(this.urls[i2])) {
                        setUrl(this.urls[i2]);
                        zIsSuccess = isSuccess(queryConfig());
                        HashMap map = new HashMap();
                        try {
                            map.put(RtspHeaders.Values.TIME, Long.valueOf(TimeManager.getInstance().getCurrentTimeMS()));
                            map.put("isInitSuccess", Boolean.valueOf(zIsSuccess));
                            map.put("configUrl", this.urls[i2]);
                        } catch (Exception unused) {
                        } catch (Throwable th) {
                            ECGNativeJniWrapper.postChatEventToNative(Constant.ECG_CHAT_EVENT_CONFIG_V3_INIT, map);
                            throw th;
                        }
                        ECGNativeJniWrapper.postChatEventToNative(Constant.ECG_CHAT_EVENT_CONFIG_V3_INIT, map);
                        if (zIsSuccess) {
                            break loop0;
                        } else {
                            dot(i, this.urls[i2]);
                        }
                    }
                } catch (Exception e) {
                    SDKLog.e(TAG, "err:", e);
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
        ConfigManager.getInstance().setInitResult(zIsSuccess);
    }

    private boolean isSuccess(JSONObject jSONObject) {
        if (jSONObject == null || jSONObject.length() == 0) {
            return false;
        }
        return parseConfig(jSONObject);
    }

    private void dot(int i, String str) {
        try {
            if (SwitchManager.isEnable(Constant.ECG_CHAT_GOOGLE_TO_ALI)) {
                if (i == 0 && this.urls[0].equals(str)) {
                    ChatDot.chatDotGlobalConfig(this.errCode);
                }
            } else if (i == 0 && ConfigManager.URLS[0].equals(str)) {
                ChatDot.chatDotGlobalConfig(this.errCode);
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
