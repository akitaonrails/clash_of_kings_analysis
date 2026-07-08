package com.elex.chatservice.net;

import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.ndk.ECGNativeJniAdapter;

/* JADX INFO: loaded from: classes3.dex */
public class URLManager {
    public static final String ASSETS_UPLOAD_URL_PATH = "/assets/upload";
    public static final String CLIENT_LOG_URL_PATH = "/public/client_log";
    public static final String CONFIG_URL_PATH = "/api/v1global_config";
    private static final String DEFAULT_URL = "https://cok.middle.elexapp.com";
    public static final String DESTROYED_LIST_URL_PATH = "/player/destroyed_list";
    public static final String EMOJ_SUB_URL_PATH = "/player/expressionlist";
    public static final String MULTI_TRANSLATE_URL_PATH = "/translate/google_cok";
    public static final String NATIVE_TRANSLATE_URL_PATH = "/api/v2";
    public static final String PUSH_TOKEN_URL_PATH = "/mobilePush/bindToken";
    public static final String SERVER_ALL_URL_PATH = "/server/all";
    public static final String SERVER_LINKS_URL_PATH = "/server/links";
    public static final String SKIN_URL_PATH = "/api/v1ui";
    public static final String SWITCH_URL_PATH = "/api/v1";
    private static final String TAG = "URLManager";
    private String[] URLS;
    private volatile int currentUrlIndex = 0;

    private static final class URLManagerHolder {
        static final URLManager instance = new URLManager();

        private URLManagerHolder() {
        }
    }

    public static URLManager getInstance() {
        return URLManagerHolder.instance;
    }

    public String[] getURLS() {
        String[] strArr;
        if (SwitchManager.isEnable(Constant.ECG_CHAT_GOOGLE_TO_ALI) && ((strArr = this.URLS) == null || strArr.length == 0)) {
            String chatConfigUrls = ECGNativeJniAdapter.getChatConfigUrls();
            if (!TextUtils.isEmpty(chatConfigUrls)) {
                try {
                    this.URLS = chatConfigUrls.split(",");
                } catch (Exception e) {
                    SDKLog.e(TAG, "配置初始化：迁移到阿里云发生错误，格式错误:" + e.getMessage());
                }
            }
        }
        String[] strArr2 = this.URLS;
        return (strArr2 == null || strArr2.length == 0) ? new String[]{DEFAULT_URL} : strArr2;
    }

    public void setCurrentUrlIndex(int i) {
        this.currentUrlIndex = i;
    }

    public int getCurrentUrlIndex() {
        return this.currentUrlIndex;
    }

    private String getCurrentUrl() {
        String[] strArr = this.URLS;
        if (strArr == null || strArr.length == 0) {
            return DEFAULT_URL;
        }
        return strArr[this.currentUrlIndex];
    }

    public String getFuncURL(String str, String str2) {
        if (!SwitchManager.isEnable(Constant.ECG_CHAT_GOOGLE_TO_ALI)) {
            return str2;
        }
        String currentUrl = getCurrentUrl();
        if (TextUtils.isEmpty(currentUrl) || currentUrl.endsWith(str)) {
            return currentUrl;
        }
        return currentUrl + str;
    }
}
