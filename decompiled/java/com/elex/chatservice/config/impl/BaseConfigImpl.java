package com.elex.chatservice.config.impl;

import android.text.TextUtils;
import com.elex.chatservice.chatui.debug.ChatDebugManager;
import com.elex.chatservice.chatui.helper.MessageLimitHelper;
import com.elex.chatservice.chatui.http.HttpManager;
import com.elex.chatservice.chatui.log.DotLog;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.RedPackageManager;
import com.elex.chatservice.chatui.mamager.model.AllianceConfig;
import com.elex.chatservice.chatui.video.VideoManager;
import com.elex.chatservice.config.AutoTranslateConfig;
import com.elex.chatservice.config.ChatSetting;
import com.elex.chatservice.config.ConfigManager;
import com.elex.chatservice.config.CustomItemManager;
import com.elex.chatservice.config.PresetStatementManager;
import com.elex.chatservice.emoj.EmojiManager;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.chatservice.model.EmojSubscribeManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.net.URLManager;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.net.WebSocketUrlManager;
import com.elex.chatservice.translate.TranslateHelper;
import com.google.android.gms.cast.MediaTrack;
import java.net.SocketTimeoutException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import okhttp3.HttpUrl;
import okhttp3.Request;
import okhttp3.Response;
import org.apache.http.HttpStatus;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
abstract class BaseConfigImpl implements ConfigInterface {
    private static final String CODE = "code";
    private static final String DATA = "data";
    private static final String MESSAGE = "message";
    private static final int RESULT_OK = 1;
    private static final String TAG = "BaseConfigImpl";
    protected int errCode;
    protected HttpUrl httpUrl;
    protected JSONObject uploadParams;
    protected String url;

    BaseConfigImpl(String str) {
        this.url = str;
    }

    @Override // com.elex.chatservice.config.impl.ConfigInterface
    public void initConfig() {
        queryConfig();
    }

    protected JSONObject queryConfig() {
        SDKLog.d(TAG, "queryConfig start.");
        this.uploadParams = new JSONObject();
        try {
            HttpUrl queryUrl = getQueryUrl();
            this.httpUrl = queryUrl;
            this.uploadParams.put("url", queryUrl.getUrl());
            return parseResult(HttpManager.getInstance().getHttpClient().newCall(new Request.Builder().url(this.httpUrl).get().build()).execute());
        } catch (Exception e) {
            SDKLog.e(TAG, "queryConfig error:", e);
            try {
                if (e instanceof SocketTimeoutException) {
                    this.errCode = HttpStatus.SC_REQUEST_TIMEOUT;
                } else {
                    this.errCode = -1;
                }
                this.uploadParams.put("errorCode", -1);
                this.uploadParams.put("message", e.getMessage());
                return null;
            } catch (Exception e2) {
                e2.printStackTrace();
                return null;
            }
        }
    }

    protected HttpUrl getQueryUrl() {
        HttpUrl.Builder builderNewBuilder = HttpUrl.parse(this.url).newBuilder();
        UserInfo currentUser = UserManager.getInstance().getCurrentUser();
        if (currentUser != null) {
            builderNewBuilder.addQueryParameter("appId", WebSocketManager.getAppId());
            builderNewBuilder.addQueryParameter("userId", currentUser.uid);
            String strValueOf = String.valueOf(System.currentTimeMillis());
            builderNewBuilder.addQueryParameter(MediaTrack.ROLE_SIGN, getSign(WebSocketManager.getAppId(), currentUser.uid, strValueOf));
            builderNewBuilder.addQueryParameter(RtspHeaders.Values.TIME, strValueOf);
        }
        return builderNewBuilder.build();
    }

    protected String getUrl() {
        return this.url;
    }

    protected void setUrl(String str) {
        if (SwitchManager.isEnable(Constant.ECG_CHAT_GOOGLE_TO_ALI)) {
            if (!TextUtils.isEmpty(str) && !str.endsWith(URLManager.CONFIG_URL_PATH)) {
                str = str + URLManager.CONFIG_URL_PATH;
            }
            this.url = str;
            return;
        }
        this.url = str;
    }

    private String getSign(String str, String str2, String str3) {
        StringBuffer stringBuffer = new StringBuffer("appId");
        stringBuffer.append(str);
        stringBuffer.append(RtspHeaders.Values.TIME).append(str3);
        stringBuffer.append("userId").append(str2);
        return TranslateHelper.MD5.getMD5Str(stringBuffer.toString());
    }

    private JSONObject parseResult(Response response) throws Exception {
        if (response == null) {
            this.errCode = -2;
            this.uploadParams.put("errorCode", -2);
            return null;
        }
        if (response.isSuccessful()) {
            if (response.body() == null) {
                this.errCode = 1;
                this.uploadParams.put("dataIsNull", 1);
                return null;
            }
            String strString = response.body().string();
            if (TextUtils.isEmpty(strString)) {
                this.errCode = 1;
                this.uploadParams.put("dataIsNull", 1);
                return null;
            }
            SDKLog.d(TAG, "result:" + strString);
            JSONObject jSONObject = new JSONObject(strString);
            if (jSONObject.getInt("code") != 1) {
                this.errCode = 1;
                this.uploadParams.put("dataIsNull", 1);
                return null;
            }
            this.errCode = response.code();
            return jSONObject.getJSONObject("data");
        }
        int iCode = response.code();
        this.errCode = iCode;
        this.uploadParams.put("httpStatusCode", iCode);
        this.uploadParams.put("message", response.message());
        return null;
    }

    public static boolean parseConfig(JSONObject jSONObject) {
        JSONObject jSONObjectOptJSONObject;
        JSONObject jSONObjectOptJSONObject2;
        JSONArray jSONArray;
        JSONArray jSONArray2;
        try {
            if (jSONObject == null) {
                throw new NullPointerException("Json is null!!!");
            }
            WebSocketUrlManager.parse(jSONObject);
            ConfigManager.getInstance().setChatSetting(ChatSetting.parse(jSONObject));
            ConfigManager.getInstance().setAutoTranslateConfig(AutoTranslateConfig.parse(jSONObject));
            PresetStatementManager.setPresetStatement(jSONObject);
            if (jSONObject.has("userSetting")) {
                ConfigManager.getInstance().getUserSetting().setAlliancePush(jSONObject.getJSONObject("userSetting").getBoolean("isAlliancePush"));
            }
            if (jSONObject.has("languageFilter")) {
                JSONObject jSONObject2 = jSONObject.getJSONObject("languageFilter");
                HashMap map = new HashMap();
                if (jSONObject2.has("whiteList") && (jSONArray2 = jSONObject2.getJSONArray("whiteList")) != null) {
                    for (int i = 0; i < jSONArray2.length(); i++) {
                        String string = jSONArray2.getString(i);
                        map.put(string, string);
                    }
                }
                HashMap map2 = new HashMap();
                if (jSONObject2.has("channelType") && (jSONArray = jSONObject2.getJSONArray("channelType")) != null) {
                    for (int i2 = 0; i2 < jSONArray.length(); i2++) {
                        int i3 = jSONArray.getInt(i2);
                        map2.put(Integer.valueOf(i3), Integer.valueOf(i3));
                    }
                }
                MaskWordManager.initMaskWord(map, map2);
            }
            if (jSONObject.has("showOrder")) {
                JSONObject jSONObject3 = jSONObject.getJSONObject("showOrder");
                if (jSONObject3.has("chatMoreCell")) {
                    JSONArray jSONArrayOptJSONArray = jSONObject3.optJSONArray("chatMoreCell");
                    ArrayList arrayList = new ArrayList();
                    if (jSONArrayOptJSONArray != null) {
                        for (int i4 = 0; i4 < jSONArrayOptJSONArray.length(); i4++) {
                            JSONArray jSONArray3 = jSONArrayOptJSONArray.getJSONArray(i4);
                            ArrayList arrayList2 = new ArrayList();
                            if (jSONArray3 != null) {
                                for (int i5 = 0; i5 < jSONArray3.length(); i5++) {
                                    arrayList2.add(jSONArray3.getString(i5));
                                }
                            }
                            arrayList.add(arrayList2);
                        }
                    }
                    CustomItemManager.getInstance().setCustomSort(arrayList);
                }
            }
            if (jSONObject.has("purification") && (jSONObjectOptJSONObject2 = jSONObject.optJSONObject("purification")) != null) {
                MaskWordManager.setDialogConfig(jSONObjectOptJSONObject2.optString("enterChatViewTip"), jSONObjectOptJSONObject2.optInt("frequency", -1));
            }
            if (jSONObject.has("launchVideo") && (jSONObjectOptJSONObject = jSONObject.optJSONObject("launchVideo")) != null) {
                VideoManager.getInstance().getSplashManager().downloadSplashVideo(jSONObjectOptJSONObject.optString("url"), jSONObjectOptJSONObject.optString("md5"));
                VideoManager.getInstance().getSplashManager().setSplashSkipUrl(jSONObjectOptJSONObject.optString("skipIconUrl"));
                VideoManager.getInstance().getSplashManager().setStrategy(jSONObjectOptJSONObject.optInt("intervalType"), jSONObjectOptJSONObject.optInt("intervalValue"));
            }
            if (jSONObject.has("log")) {
                JSONObject jSONObjectOptJSONObject3 = jSONObject.optJSONObject("log");
                int iOptInt = jSONObjectOptJSONObject3.optInt("androidLogLevel", 7);
                SDKLog.d(TAG, "androidLogLevel:" + iOptInt);
                SDKLog.setLevel(iOptInt);
                DotLog.getInstance().setLevel(jSONObjectOptJSONObject3.optInt("androidDotLevel", 7));
                DotLog.getInstance().setTag(jSONObjectOptJSONObject3.optJSONArray("androidDotTagArray"));
                ChatDebugManager.setDBUploadVersion(jSONObjectOptJSONObject3.optInt("androidDebugDBVersion", 0));
            } else {
                SDKLog.setLevel(7);
            }
            if (jSONObject.has("emoji")) {
                JSONObject jSONObjectOptJSONObject4 = jSONObject.optJSONObject("emoji");
                int iOptInt2 = jSONObjectOptJSONObject4.optInt("version");
                int iOptInt3 = jSONObjectOptJSONObject4.optInt("redPointShowTimes");
                if (SwitchManager.isEnable(Constant.CHAT_EMOJI_SUBSCRIBE_OPT)) {
                    EmojSubscribeManager.getInstance().getEmojSubDataByConfig(jSONObjectOptJSONObject4.toString());
                }
                EmojiManager.getInstance().reinstall();
                EmojiManager.getInstance().setConfig(iOptInt2, iOptInt3);
            }
            if (jSONObject.has("redEnvelope")) {
                JSONObject jSONObjectOptJSONObject5 = jSONObject.optJSONObject("redEnvelope");
                RedPackageManager.getInstance().setRedPackage(jSONObjectOptJSONObject5.optInt("minCount", 10), jSONObjectOptJSONObject5.optInt("maxCount", 50), jSONObjectOptJSONObject5.optInt("expireTimeInterval", 24), jSONObjectOptJSONObject5.optString("defaultShowGiftPacketId", null));
                HashSet hashSet = new HashSet();
                int iOptInt4 = jSONObjectOptJSONObject5.optInt("requireAllianceMemberCount", -1);
                int iOptInt5 = jSONObjectOptJSONObject5.optInt("requirePlayerAllianceRank", -1);
                double dOptDouble = jSONObjectOptJSONObject5.optDouble("requireAllianceCreateTime", -1.0d);
                double dOptDouble2 = jSONObjectOptJSONObject5.optDouble("requirePlayerJoinAllianceTime", -1.0d);
                JSONArray jSONArrayOptJSONArray2 = jSONObjectOptJSONObject5.optJSONArray("requireAllianceIdInArray");
                if (jSONArrayOptJSONArray2 != null && jSONArrayOptJSONArray2.length() > 0) {
                    for (int i6 = 0; i6 < jSONArrayOptJSONArray2.length(); i6++) {
                        String strOptString = jSONArrayOptJSONArray2.optString(i6, null);
                        if (strOptString != null) {
                            hashSet.add(strOptString);
                        }
                    }
                }
                RedPackageManager.getInstance().setAllianceConfig(new AllianceConfig(hashSet, iOptInt4, iOptInt5, dOptDouble, dOptDouble2));
            }
            if (jSONObject.has("sendMessageLimit")) {
                MessageLimitHelper.setLimit(jSONObject.optJSONObject("sendMessageLimit").optInt("characterCount", -1));
            }
            if (jSONObject.has("messageMaxLength")) {
                JSONObject jSONObject4 = jSONObject.getJSONObject("messageMaxLength");
                Iterator<String> itKeys = jSONObject4.keys();
                while (itKeys.hasNext()) {
                    String strValueOf = String.valueOf(itKeys.next());
                    MessageLimitHelper.setLimitMap(strValueOf, Integer.valueOf(jSONObject4.getInt(strValueOf)));
                }
            }
            if (!jSONObject.has("check_send_message_timeinterval")) {
                return true;
            }
            JSONObject jSONObject5 = jSONObject.getJSONObject("check_send_message_timeinterval");
            Iterator<String> itKeys2 = jSONObject5.keys();
            while (itKeys2.hasNext()) {
                String strValueOf2 = String.valueOf(itKeys2.next());
                MessageLimitHelper.setSendTimeIntervalLimit(strValueOf2, Integer.valueOf(jSONObject5.getInt(strValueOf2)));
            }
            return true;
        } catch (Exception e) {
            SDKLog.e(TAG, "parse error", e);
            return false;
        }
    }
}
