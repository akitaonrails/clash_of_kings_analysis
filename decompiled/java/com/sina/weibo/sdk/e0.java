package com.sina.weibo.sdk;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import android.text.TextUtils;
import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.amazon.identity.auth.map.device.token.Token;
import com.appcoins.sdk.billing.listeners.PurchaseData;
import com.sina.weibo.sdk.a;
import com.sina.weibo.sdk.api.WeiboMultiMessage;
import com.sina.weibo.sdk.auth.AccessTokenHelper;
import com.sina.weibo.sdk.auth.AuthInfo;
import com.sina.weibo.sdk.auth.Oauth2AccessToken;
import com.sina.weibo.sdk.auth.WbAuthListener;
import com.sina.weibo.sdk.common.UiError;
import com.sina.weibo.sdk.openapi.IWBAPI;
import com.sina.weibo.sdk.openapi.SdkListener;
import com.sina.weibo.sdk.share.ShareTransActivity;
import com.sina.weibo.sdk.share.WbShareCallback;
import com.sina.weibo.sdk.web.WebData;

/* JADX INFO: loaded from: classes5.dex */
public final class e0 implements IWBAPI {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public Context f532a;
    public z b = new z();
    public h0 c = new h0();

    public e0(Context context) {
        this.f532a = context;
    }

    @Override // com.sina.weibo.sdk.openapi.IWBAPI
    public final void authorize(Activity activity, WbAuthListener wbAuthListener) {
        a.C0128a c0128aA;
        z zVar = this.b;
        zVar.getClass();
        n.a(n.f547a, "authorize()");
        if (wbAuthListener == null) {
            throw new RuntimeException("listener can not be null.");
        }
        zVar.f557a = wbAuthListener;
        if (!g0.b(activity) || (c0128aA = a.a(activity)) == null || c0128aA.b < 2055) {
            zVar.b(activity);
        } else {
            zVar.a(activity);
        }
    }

    @Override // com.sina.weibo.sdk.openapi.IWBAPI
    public final void authorizeCallback(Activity activity, int i, int i2, Intent intent) {
        z zVar = this.b;
        zVar.getClass();
        n.a(n.f547a, "authorizeCallback()");
        WbAuthListener wbAuthListener = zVar.f557a;
        if (wbAuthListener == null) {
            return;
        }
        if (32973 != i) {
            wbAuthListener.onError(new UiError(-7, "request code is error", "requestCode is error"));
            return;
        }
        if (i2 != -1) {
            if (i2 == 0) {
                wbAuthListener.onCancel();
                return;
            } else {
                wbAuthListener.onError(new UiError(-6, "result code is error", "result code is error"));
                return;
            }
        }
        if (intent == null) {
            return;
        }
        String stringExtra = intent.getStringExtra("error");
        String stringExtra2 = intent.getStringExtra("error_type");
        String stringExtra3 = intent.getStringExtra("error_description");
        if (!TextUtils.isEmpty(stringExtra) || !TextUtils.isEmpty(stringExtra2) || !TextUtils.isEmpty(stringExtra3)) {
            if (AuthorizationResponseParser.ERROR_ACCESS_DENIED.equals(stringExtra) || "OAuthAccessDeniedException".equals(stringExtra)) {
                zVar.f557a.onCancel();
                return;
            } else {
                zVar.f557a.onError(new UiError(-5, stringExtra2, stringExtra3));
                return;
            }
        }
        Oauth2AccessToken accessToken = Oauth2AccessToken.parseAccessToken(intent.getExtras());
        if (accessToken == null) {
            zVar.f557a.onError(new UiError(-4, "oauth2AccessToken is null", "oauth2AccessToken is null"));
        } else {
            AccessTokenHelper.writeAccessToken(activity, accessToken);
            zVar.f557a.onComplete(accessToken);
        }
    }

    @Override // com.sina.weibo.sdk.openapi.IWBAPI
    public final void authorizeClient(Activity activity, WbAuthListener wbAuthListener) {
        z zVar = this.b;
        zVar.getClass();
        n.a(n.f547a, "authorizeClient()");
        if (wbAuthListener == null) {
            throw new RuntimeException("listener can not be null.");
        }
        zVar.f557a = wbAuthListener;
        zVar.a(activity);
    }

    @Override // com.sina.weibo.sdk.openapi.IWBAPI
    public final void authorizeWeb(Activity activity, WbAuthListener wbAuthListener) {
        z zVar = this.b;
        zVar.getClass();
        n.a(n.f547a, "authorizeWeb()");
        if (wbAuthListener == null) {
            throw new RuntimeException("listener can not be null.");
        }
        zVar.f557a = wbAuthListener;
        zVar.b(activity);
    }

    @Override // com.sina.weibo.sdk.openapi.IWBAPI
    public final void doResultIntent(Intent intent, WbShareCallback wbShareCallback) {
        Bundle extras;
        this.c.getClass();
        if (intent == null || wbShareCallback == null || (extras = intent.getExtras()) == null) {
            return;
        }
        try {
            int i = extras.getInt("_weibo_resp_errcode", -1);
            if (i == 0) {
                wbShareCallback.onComplete();
            } else if (i == 1) {
                wbShareCallback.onCancel();
            } else if (i == 2) {
                wbShareCallback.onError(new UiError(i, extras.getString("_weibo_resp_errstr"), "error from weibo client!"));
            }
        } catch (Exception e) {
            wbShareCallback.onError(new UiError(-1, e.getMessage(), e.getMessage()));
        }
    }

    @Override // com.sina.weibo.sdk.openapi.IWBAPI
    public final boolean isAuthorizeResult(int i, int i2, Intent intent) {
        return i == 32973;
    }

    @Override // com.sina.weibo.sdk.openapi.IWBAPI
    public final boolean isShareResult(int i, int i2, Intent intent) {
        Bundle extras;
        return i == 10001 && intent != null && (extras = intent.getExtras()) != null && extras.containsKey("_weibo_resp_errcode");
    }

    @Override // com.sina.weibo.sdk.openapi.IWBAPI
    public final boolean isWBAppInstalled() {
        return g0.b(this.f532a);
    }

    @Override // com.sina.weibo.sdk.openapi.IWBAPI
    public final boolean isWBAppSupportMultipleImage() {
        return g0.a(this.f532a);
    }

    @Override // com.sina.weibo.sdk.openapi.IWBAPI
    public final void registerApp(Context context, AuthInfo authInfo, SdkListener sdkListener) {
        if (g0.f538a) {
            return;
        }
        if (authInfo == null) {
            throw new RuntimeException("authInfo must not be null.");
        }
        g0.b = authInfo;
        g0.f538a = true;
        if (sdkListener != null) {
            sdkListener.onInitSuccess();
        }
    }

    @Override // com.sina.weibo.sdk.openapi.IWBAPI
    public final void setLoggerEnable(boolean z) {
        n.d = z;
    }

    @Override // com.sina.weibo.sdk.openapi.IWBAPI
    public final void shareMessage(Activity activity, WeiboMultiMessage weiboMultiMessage, boolean z) {
        a.C0128a c0128aA;
        h0 h0Var = this.c;
        h0Var.getClass();
        if (activity == null) {
            return;
        }
        if (g0.b(activity) || !z) {
            long jCurrentTimeMillis = System.currentTimeMillis();
            if (jCurrentTimeMillis - h0Var.f539a < 1000) {
                return;
            }
            h0Var.f539a = jCurrentTimeMillis;
            if (z) {
                h0.a(activity, weiboMultiMessage);
                return;
            }
            a.C0128a c0128aA2 = a.a(activity);
            if (g0.b(activity) && c0128aA2 != null && (c0128aA = a.a(activity)) != null && c0128aA.b >= 2055) {
                h0.a(activity, weiboMultiMessage);
                return;
            }
            if (!g0.f538a) {
                throw new RuntimeException("please init sdk before use it. Wb.install()");
            }
            AuthInfo authInfo = g0.b;
            if (authInfo == null) {
                return;
            }
            String str = null;
            WebData webData = new WebData(authInfo, 1, null, null);
            String str2 = System.currentTimeMillis() + "";
            String packageName = activity.getPackageName();
            Oauth2AccessToken accessToken = AccessTokenHelper.readAccessToken(activity);
            if (accessToken != null) {
                String accessToken2 = accessToken.getAccessToken();
                if (!TextUtils.isEmpty(accessToken.getAccessToken())) {
                    str = accessToken2;
                }
            }
            Bundle bundle = new Bundle();
            bundle.putParcelable("web_data", webData);
            int i = webData.b;
            if (i == 1) {
                bundle.putInt("web_type", 1);
            } else if (i == 2) {
                bundle.putInt("web_type", 2);
            } else if (i == 3) {
                bundle.putInt("web_type", 3);
            }
            bundle.putString("_weibo_transaction", str2);
            if (weiboMultiMessage != null) {
                weiboMultiMessage.writeToBundle(bundle);
            }
            bundle.putString(Token.KEY_TOKEN, str);
            bundle.putString(PurchaseData.PACKAGE_NAME, packageName);
            Intent intent = new Intent(activity, (Class<?>) ShareTransActivity.class);
            intent.putExtra("start_flag", 1001);
            intent.putExtra("start_web_activity", "com.sina.weibo.sdk.web.WebActivity");
            intent.putExtras(bundle);
            activity.startActivityForResult(intent, 10001);
        }
    }

    @Override // com.sina.weibo.sdk.openapi.IWBAPI
    public final void registerApp(Context context, AuthInfo authInfo) {
        registerApp(context, authInfo, null);
    }
}
