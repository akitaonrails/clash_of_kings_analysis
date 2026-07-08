package com.clash.of.publish;

import android.app.Application;
import android.content.Context;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.gamelumi.sdk.GameSdkEntry;
import com.gamelumi.sdk.config.GameConfig;
import com.gamelumi.sdk.config.GameConst;
import com.gamelumi.sdk.config.StatusCode;
import com.gamelumi.sdk.interf.OnSdkInitListener;
import com.gamelumi.sdk.interf.OnSdkLoginListener;
import com.gamelumi.sdk.mvp.model.MemberInfo;
import com.sina.weibo.sdk.auth.Oauth2AccessToken;
import org.cocos2dx.ext.Native;
import org.hcg.util.Constants;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class VnttSDKManager {
    private static final String APP_KEY = "E8_Sd%daKl9*439_dMQa0";
    private static final String APP_SECRET = "Ldl9sLa0$9&2%dNm";
    private static final String TAG = "VnttSDKManager";

    public interface Listener {
        void onSDKInitFailed();

        void onSDKInitSuccess();
    }

    public static void init(Application application) {
        initSDK(application, null);
    }

    public static void login(final Context context) {
        try {
            if (GameSdkEntry.hasInitialized()) {
                loginInner(context);
            } else {
                initSDK((Application) context.getApplicationContext(), new Listener() { // from class: com.clash.of.publish.VnttSDKManager.1
                    @Override // com.clash.of.publish.VnttSDKManager.Listener
                    public void onSDKInitFailed() {
                    }

                    @Override // com.clash.of.publish.VnttSDKManager.Listener
                    public void onSDKInitSuccess() {
                        VnttSDKManager.loginInner(context);
                    }
                });
            }
        } catch (Exception e) {
            SDKLog.d(TAG, "login err:", e);
        }
    }

    public static void logout() {
        try {
            SDKLog.d(TAG, "logout result：" + GameSdkEntry.logout());
        } catch (Exception e) {
            SDKLog.d(TAG, "logout err:", e);
        }
    }

    private static void initSDK(Application application, final Listener listener) {
        try {
            GameSdkEntry.init(application, new GameConfig.Builder().setAppKey(APP_KEY).setAppSecret(APP_SECRET).setDebug(false).authorizedEnabled(false).setOrientation(GameConst.PORTRAIT).build(), new OnSdkInitListener() { // from class: com.clash.of.publish.VnttSDKManager.2
                @Override // com.gamelumi.sdk.interf.OnSdkInitListener
                public void onSdkInit(String str) {
                    if (StatusCode.STATUS_CODE_SUCCESS.equals(str)) {
                        SDKLog.d(VnttSDKManager.TAG, "onSdkInit: success >>>");
                        Listener listener2 = listener;
                        if (listener2 != null) {
                            listener2.onSDKInitSuccess();
                            return;
                        }
                        return;
                    }
                    SDKLog.d(VnttSDKManager.TAG, "onSdkInit: failure >>>");
                    Listener listener3 = listener;
                    if (listener3 != null) {
                        listener3.onSDKInitFailed();
                    }
                }
            });
        } catch (Exception e) {
            SDKLog.e(TAG, "initSDK err:", e);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void loginInner(Context context) {
        try {
            GameSdkEntry.login(context, new OnSdkLoginListener() { // from class: com.clash.of.publish.VnttSDKManager.3
                @Override // com.gamelumi.sdk.interf.OnSdkLoginListener
                public void onSuccess(String str, MemberInfo memberInfo) {
                    SDKLog.d(VnttSDKManager.TAG, "登录成功" + str);
                    VnttSDKManager.notifyGame(memberInfo);
                }

                @Override // com.gamelumi.sdk.interf.OnSdkLoginListener
                public void onFailure(String str, String str2) {
                    SDKLog.d(VnttSDKManager.TAG, "登录失败");
                }
            });
        } catch (Exception e) {
            SDKLog.d(TAG, "loginInner err:", e);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void notifyGame(MemberInfo memberInfo) {
        if (memberInfo != null) {
            try {
                if (TextUtils.isEmpty(memberInfo.getMemberNo())) {
                    return;
                }
                JSONObject jSONObject = new JSONObject();
                jSONObject.put("msgId", "login_sucess_other");
                jSONObject.put("platform", Constants.Platform.VNTT);
                jSONObject.put("userId", "vntt:" + memberInfo.getMemberNo());
                jSONObject.put(Oauth2AccessToken.KEY_SCREEN_NAME, memberInfo.getFullName());
                String string = jSONObject.toString();
                SDKLog.d(TAG, "notifyGame json : " + string);
                Native.postNotification("onResponsed3rdPlatform", string);
            } catch (Exception e) {
                SDKLog.d(TAG, "notifyGame err:", e);
            }
        }
    }
}
