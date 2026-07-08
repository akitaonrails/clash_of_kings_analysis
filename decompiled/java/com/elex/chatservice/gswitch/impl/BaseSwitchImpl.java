package com.elex.chatservice.gswitch.impl;

import android.os.Build;
import android.text.TextUtils;
import com.elex.chatservice.chatui.http.HttpManager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.controller.ChatDot;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.ndk.ECGNativeJniAdapter;
import com.elex.chatservice.ndk.ECGNativeJniWrapper;
import com.elex.chatservice.net.URLManager;
import com.elex.chatservice.net.WebSocketManager;
import com.sina.weibo.sdk.auth.Oauth2AccessToken;
import com.vk.api.sdk.exceptions.VKApiCodes;
import java.net.SocketTimeoutException;
import java.util.HashMap;
import java.util.Locale;
import okhttp3.MediaType;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;
import org.apache.http.HttpStatus;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public class BaseSwitchImpl implements SwitchInterface {
    private static final String CODE = "code";
    private static final String DATA = "data";
    private static final MediaType JSON = MediaType.parse("application/json; charset=utf-8");
    private static final String MESSAGE = "message";
    private static final int RESULT_OK = 1;
    private static final String TAG = "BaseSwitchImpl";
    protected int errCode;
    protected JSONObject params;
    protected JSONObject uploadParams;
    protected String url;

    BaseSwitchImpl(String str) {
        this.url = str;
    }

    @Override // com.elex.chatservice.gswitch.impl.SwitchInterface
    public void init() {
        querySwitch();
    }

    protected JSONObject querySwitch() {
        SDKLog.d(TAG, "querySwitch start.");
        try {
            this.uploadParams = new JSONObject();
            JSONObject params = getParams();
            this.params = params;
            this.uploadParams.put("param", params);
            RequestBody requestBodyCreate = RequestBody.create(JSON, this.params.toString());
            this.uploadParams.put("url", this.url);
            return parseResult(HttpManager.getInstance().getHttpClient().newCall(new Request.Builder().url(this.url).post(requestBodyCreate).build()).execute());
        } catch (Exception e) {
            SDKLog.e(TAG, "querySwitch error:", e);
            try {
                if (e instanceof SocketTimeoutException) {
                    this.errCode = HttpStatus.SC_REQUEST_TIMEOUT;
                } else {
                    this.errCode = -1;
                }
                this.uploadParams.put("errorCode", -1);
                return null;
            } catch (Exception unused) {
                return null;
            }
        }
    }

    protected String getUrl() {
        return this.url;
    }

    protected void setUrl(String str) {
        if (SwitchManager.isEnable(Constant.ECG_CHAT_GOOGLE_TO_ALI)) {
            if (!TextUtils.isEmpty(str) && !str.endsWith(URLManager.SWITCH_URL_PATH)) {
                str = str + URLManager.SWITCH_URL_PATH;
            }
            this.url = str;
            return;
        }
        this.url = str;
    }

    private JSONObject parseResult(Response response) throws Exception {
        String strMessage;
        if (response == null) {
            this.errCode = -2;
            this.uploadParams.put("errorCode", -2);
            strMessage = "response is null";
        } else if (response.isSuccessful()) {
            if (response.body() == null) {
                this.errCode = 1;
                this.uploadParams.put("dataIsNull", 1);
                strMessage = "response.body is null";
            } else {
                String strString = response.body().string();
                if (TextUtils.isEmpty(strString)) {
                    this.errCode = 1;
                    this.uploadParams.put("dataIsNull", 1);
                    strMessage = "response.body().string() is empty";
                } else {
                    SDKLog.d(TAG, "result:" + strString);
                    JSONObject jSONObject = new JSONObject(strString);
                    if (jSONObject.getInt("code") != 1) {
                        this.errCode = 1;
                        this.uploadParams.put("dataIsNull", 1);
                        strMessage = "body code is not RESULT_OK";
                    } else {
                        this.errCode = response.code();
                        return jSONObject.getJSONObject("data");
                    }
                }
            }
        } else {
            int iCode = response.code();
            this.errCode = iCode;
            this.uploadParams.put("httpStatusCode", iCode);
            strMessage = response.message();
        }
        try {
            HashMap map = new HashMap();
            map.put(RtspHeaders.Values.TIME, Long.valueOf(TimeManager.getInstance().getCurrentTimeMS()));
            map.put("url", getUrl());
            map.put("errorCode", Integer.valueOf(this.errCode));
            map.put("error", strMessage);
            ECGNativeJniWrapper.postChatEventToNative(Constant.ECG_CHAT_EVENT_SWITCH_INIT_RESULT, map);
            return null;
        } catch (Exception unused) {
            return null;
        }
    }

    public static JSONObject getParams() {
        JSONObject jSONObject = new JSONObject();
        try {
            UserInfo currentUser = UserManager.getInstance().getCurrentUser();
            String str = TextUtils.isEmpty(currentUser.lang) ? ConfigManager.getInstance().gameLang : currentUser.lang;
            SDKLog.d(TAG, "allianceId:" + currentUser.allianceId);
            jSONObject.put("appInfo", getAppInfo());
            jSONObject.put("deviceInfo", getDeviceInfo());
            jSONObject.put("userInfo", getUserInfo(currentUser, str));
            jSONObject.put("version", 1);
            if (TextUtils.isEmpty(str)) {
                ChatDot.userLanguageEmpty(jSONObject);
            }
        } catch (Exception unused) {
        }
        return jSONObject;
    }

    public static JSONObject getAppInfo() {
        JSONObject jSONObject = new JSONObject();
        try {
            jSONObject.put("appId", WebSocketManager.getAppId());
            jSONObject.put("appName", ChatServiceController.getApplicationName());
            jSONObject.put("appVersion", ChatServiceController.getApplicationVersionName());
            jSONObject.put("appPackageName", ChatServiceController.getPackageName());
            jSONObject.put("buildVersion", String.valueOf(ChatServiceController.getApplicationVersionCode()));
        } catch (Exception unused) {
        }
        return jSONObject;
    }

    public static JSONObject getDeviceInfo() {
        JSONObject jSONObject = new JSONObject();
        try {
            jSONObject.put("systemLang", Locale.getDefault().getLanguage());
            jSONObject.put("systemArea", Locale.getDefault().getCountry());
            jSONObject.put("deviceId", MailManager.getInstance().getDeviceId());
            jSONObject.put("deviceName", Build.MODEL);
            jSONObject.put("deviceType", "android");
            jSONObject.put("systemVersion", Build.VERSION.RELEASE);
            jSONObject.put("screenWidth", UIManager.getScreenWidth());
            jSONObject.put("screenHeight", UIManager.getScreenHeight());
        } catch (Exception unused) {
        }
        return jSONObject;
    }

    public static JSONObject getUserInfo(UserInfo userInfo, String str) {
        JSONObject jSONObject = new JSONObject();
        if (userInfo != null) {
            try {
                jSONObject.put("allianceId", userInfo.allianceId);
                jSONObject.put("allianceRank", userInfo.allianceRank);
                jSONObject.put("cityLevel", userInfo.cityLevel);
                jSONObject.put("crossFightSrcServerId", userInfo.crossFightSrcServerId);
                jSONObject.put("flagCountry", userInfo.flagCountry);
                jSONObject.put(VKApiCodes.PARAM_LANG, str);
                jSONObject.put("lordLevel", userInfo.lordLevel);
                jSONObject.put("mGmod", userInfo.mGmod);
                jSONObject.put("officer", userInfo.officer);
                jSONObject.put("serverId", userInfo.serverId);
                jSONObject.put("svipLevel", userInfo.svipLevel);
                jSONObject.put("uid", userInfo.uid);
                jSONObject.put("vipLevel", userInfo.vipLevel);
                jSONObject.put("worldId", userInfo.worldId);
                jSONObject.put("vipEndTime", userInfo.vipEndTime);
                jSONObject.put(Oauth2AccessToken.KEY_SCREEN_NAME, userInfo.userName);
                jSONObject.put("knightLevel", userInfo.knightLevel);
                jSONObject.put("knightSubLevel", userInfo.knightSubLevel);
                jSONObject.put("originalRegisterTime", TimeManager.getTimeInMS((long) ECGNativeJniWrapper.getRegTime()));
                jSONObject.put("isTestServer", ECGNativeJniAdapter.isTestServer());
            } catch (Exception unused) {
            }
        }
        return jSONObject;
    }
}
