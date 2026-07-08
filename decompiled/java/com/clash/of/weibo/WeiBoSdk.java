package com.clash.of.weibo;

import android.app.Activity;
import android.util.Log;
import com.elex.chatservice.chatui.log.SDKLog;
import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import com.sina.weibo.sdk.auth.AccessTokenHelper;
import com.sina.weibo.sdk.auth.AuthInfo;
import com.sina.weibo.sdk.auth.Oauth2AccessToken;
import com.sina.weibo.sdk.auth.WbAuthListener;
import com.sina.weibo.sdk.common.UiError;
import com.sina.weibo.sdk.openapi.IWBAPI;
import com.sina.weibo.sdk.openapi.WBAPIFactory;
import org.cocos2dx.ext.Native;
import org.hcg.util.Constants;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class WeiBoSdk {
    private static final String TAG = "WeiBoSdk";
    private Activity mActivity;
    private IWBAPI mApi;

    public interface WeiBoCallback {
        void onComplete();

        void onError();
    }

    private static class Instance {
        private static WeiBoSdk instance = new WeiBoSdk();

        private Instance() {
        }
    }

    public static WeiBoSdk getInstance() {
        return Instance.instance;
    }

    private WeiBoSdk() {
    }

    public void init(Activity activity) {
        this.mActivity = activity;
        IWBAPI iwbapiCreateWBAPI = WBAPIFactory.createWBAPI(activity);
        this.mApi = iwbapiCreateWBAPI;
        iwbapiCreateWBAPI.registerApp(activity, new AuthInfo(this.mActivity, Constants.APP_KEY, Constants.REDIRECT_URL, Constants.SCOPE));
    }

    public IWBAPI getApi() {
        return this.mApi;
    }

    public void login() {
        SDKLog.d(TAG, "WeiBo login ....");
        login(new AuthListener());
    }

    private void login(AuthListener authListener) {
        SDKLog.d(TAG, "WeiBo login has listener ....");
        if (this.mApi.isWBAppInstalled()) {
            this.mApi.authorizeClient(this.mActivity, authListener);
        } else {
            this.mApi.authorizeWeb(this.mActivity, authListener);
        }
    }

    public void logout() {
        SDKLog.d(TAG, "WeiBo logout ....");
        AccessTokenHelper.clearAccessToken(this.mActivity);
    }

    public void wakupSession(WeiBoCallback weiBoCallback) {
        if (weiBoCallback == null) {
            return;
        }
        if (isLogin()) {
            weiBoCallback.onComplete();
        } else {
            login(new AuthListener(weiBoCallback));
        }
    }

    public String getToken() {
        Oauth2AccessToken accessToken = AccessTokenHelper.readAccessToken(this.mActivity);
        if (isTokenValid(accessToken)) {
            return accessToken.getAccessToken();
        }
        return null;
    }

    private boolean isLogin() {
        return isTokenValid(AccessTokenHelper.readAccessToken(this.mActivity));
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean isTokenValid(Oauth2AccessToken oauth2AccessToken) {
        return oauth2AccessToken != null && oauth2AccessToken.isSessionValid();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void notifyWeiBoResult(Oauth2AccessToken oauth2AccessToken) {
        SDKLog.d(TAG, "notifyWeiBoResult");
        try {
            JSONObject jSONObject = new JSONObject();
            jSONObject.put("msgId", "login_sucess_weibo");
            jSONObject.put(Oauth2AccessToken.KEY_SCREEN_NAME, oauth2AccessToken.getScreenName());
            jSONObject.put("platform", Constants.Platform.WEIBO);
            jSONObject.put("userId", oauth2AccessToken.getUid());
            jSONObject.put(SDKConstants.PARAM_ACCESS_TOKEN, oauth2AccessToken.getAccessToken());
            Native.postNotification("onResponsed3rdPlatform", jSONObject.toString());
        } catch (JSONException e) {
            Log.e(TAG, "onLoginComplete", e);
        }
    }

    public class AuthListener implements WbAuthListener {
        private WeiBoCallback callback;

        public AuthListener() {
        }

        public AuthListener(WeiBoCallback weiBoCallback) {
            this.callback = weiBoCallback;
        }

        @Override // com.sina.weibo.sdk.auth.WbAuthListener
        public void onComplete(Oauth2AccessToken oauth2AccessToken) {
            SDKLog.d(WeiBoSdk.TAG, "onSuccess");
            if (WeiBoSdk.this.isTokenValid(oauth2AccessToken)) {
                SDKLog.d(WeiBoSdk.TAG, "onLoginComplete uid: " + oauth2AccessToken.getUid());
                AccessTokenHelper.writeAccessToken(WeiBoSdk.this.mActivity, oauth2AccessToken);
                WeiBoSdk.notifyWeiBoResult(oauth2AccessToken);
                WeiBoCallback weiBoCallback = this.callback;
                if (weiBoCallback != null) {
                    weiBoCallback.onComplete();
                    return;
                }
                return;
            }
            WeiBoCallback weiBoCallback2 = this.callback;
            if (weiBoCallback2 != null) {
                weiBoCallback2.onError();
            }
        }

        @Override // com.sina.weibo.sdk.auth.WbAuthListener
        public void onError(UiError uiError) {
            SDKLog.d(WeiBoSdk.TAG, "WeiBo errorCode: " + uiError.errorCode + ", errorMessage: " + uiError.errorMessage);
            WeiBoCallback weiBoCallback = this.callback;
            if (weiBoCallback != null) {
                weiBoCallback.onError();
            }
        }

        @Override // com.sina.weibo.sdk.auth.WbAuthListener
        public void onCancel() {
            SDKLog.d(WeiBoSdk.TAG, "onCancel");
            WeiBoCallback weiBoCallback = this.callback;
            if (weiBoCallback != null) {
                weiBoCallback.onError();
            }
        }
    }
}
