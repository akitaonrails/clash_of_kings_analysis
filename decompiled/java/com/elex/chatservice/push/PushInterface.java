package com.elex.chatservice.push;

import android.util.Log;
import com.amazon.identity.auth.map.device.token.Token;
import com.elex.chatservice.chatui.http.HttpManager;
import com.elex.chatservice.config.ConfigManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.net.WebSocketManager;
import java.io.IOException;
import okhttp3.Call;
import okhttp3.Callback;
import okhttp3.MediaType;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public interface PushInterface {
    void uploadAmazonPush(String str, String str2);

    void uploadBaiduPush(String str, String str2, String str3);

    void uploadGoogleFcmPush(String str, String str2);

    void uploadGoogleGcmPush(String str, String str2);

    public static class Factory {
        public static PushInterface create(String str) {
            return new PushV1Impl(str);
        }
    }

    public static class PushV1Impl implements PushInterface {
        private static final MediaType JSON = MediaType.parse("application/json; charset=utf-8");
        private static final String TAG = "PushV1Impl";
        private String url;

        PushV1Impl(String str) {
            this.url = str;
        }

        @Override // com.elex.chatservice.push.PushInterface
        public void uploadBaiduPush(String str, String str2, String str3) {
            upload(getBaiduPushInfo(str, str2, str3));
        }

        @Override // com.elex.chatservice.push.PushInterface
        public void uploadGoogleGcmPush(String str, String str2) {
            upload(getPushInfo(str, PushInfoManager.PLATFORM_GOOGLE_GCM, str2));
        }

        @Override // com.elex.chatservice.push.PushInterface
        public void uploadGoogleFcmPush(String str, String str2) {
            upload(getPushInfo(str, PushInfoManager.PLATFORM_GOOGLE_FCM, str2));
        }

        @Override // com.elex.chatservice.push.PushInterface
        public void uploadAmazonPush(String str, String str2) {
            upload(getPushInfo(str, "amazon", str2));
        }

        private void upload(JSONObject jSONObject) {
            if (jSONObject == null) {
                return;
            }
            try {
                Log.d(TAG, "params:" + jSONObject);
                HttpManager.getInstance().getHttpClient().newCall(new Request.Builder().url(this.url).post(RequestBody.create(JSON, jSONObject.toString())).build()).enqueue(new Callback() { // from class: com.elex.chatservice.push.PushInterface.PushV1Impl.1
                    @Override // okhttp3.Callback
                    public void onFailure(Call call, IOException iOException) {
                        Log.e(PushV1Impl.TAG, "PushInterface#upload:onFailure", iOException);
                    }

                    @Override // okhttp3.Callback
                    public void onResponse(Call call, Response response) {
                        Log.d(PushV1Impl.TAG, "PushInterface#upload:onResponse" + response.code());
                        response.close();
                    }
                });
            } catch (Exception e) {
                Log.e(TAG, "upload push info error:", e);
            }
        }

        private JSONObject getPushInfo(String str, String str2, String str3) {
            JSONObject pushInfo = getPushInfo();
            try {
                pushInfo.put("platForm", str2);
                pushInfo.put(Token.KEY_TOKEN, str);
                pushInfo.put("reason", str3);
                PushInfoCache.getInstance().cache(str2, str, str3);
            } catch (Exception unused) {
            }
            return pushInfo;
        }

        private JSONObject getBaiduPushInfo(String str, String str2, String str3) {
            JSONObject pushInfo = getPushInfo();
            try {
                pushInfo.put("platForm", PushInfoManager.PLATFORM_BAIDU);
                pushInfo.put("baiduUserId", str);
                pushInfo.put("baiduChannelId", str2);
                pushInfo.put("reason", str3);
                PushInfoCache.getInstance().cache(PushInfoManager.PLATFORM_BAIDU, str, str2, str3);
            } catch (Exception unused) {
            }
            return pushInfo;
        }

        private JSONObject getPushInfo() {
            JSONObject jSONObject = new JSONObject();
            try {
                jSONObject.put("appId", WebSocketManager.getAppId());
                UserInfo currentUser = UserManager.getInstance().getCurrentUser();
                if (currentUser != null) {
                    jSONObject.put("serverId", currentUser.serverId);
                    jSONObject.put("userId", currentUser.uid);
                }
                jSONObject.put("isAlliancePush", ConfigManager.getInstance().getUserSetting().isAlliancePush());
            } catch (Exception unused) {
            }
            return jSONObject;
        }
    }
}
