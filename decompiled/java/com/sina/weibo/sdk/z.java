package com.sina.weibo.sdk;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.text.TextUtils;
import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.facebook.internal.ServerProtocol;
import com.sina.weibo.sdk.a;
import com.sina.weibo.sdk.auth.AccessTokenHelper;
import com.sina.weibo.sdk.auth.AuthInfo;
import com.sina.weibo.sdk.auth.Oauth2AccessToken;
import com.sina.weibo.sdk.auth.WbAuthListener;
import com.sina.weibo.sdk.common.UiError;
import com.sina.weibo.sdk.f0;
import com.sina.weibo.sdk.web.WebActivity;
import com.sina.weibo.sdk.web.WebData;
import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.util.HashMap;

/* JADX INFO: loaded from: classes5.dex */
public final class z {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public WbAuthListener f557a;

    public final void a(Activity activity) {
        String str = n.f547a;
        n.a(str, "startClientAuth()");
        try {
            a.C0128a c0128aA = a.a(activity);
            Intent intent = new Intent();
            if (c0128aA == null) {
                intent.setClassName("com.sina.weibo", "com.sina.weibo.SSOActivity");
            } else {
                intent.setClassName(c0128aA.f525a, "com.sina.weibo.SSOActivity");
            }
            if (!g0.f538a) {
                throw new RuntimeException("please init sdk before use it. Wb.install()");
            }
            AuthInfo authInfo = g0.b;
            intent.putExtra("appKey", authInfo.getAppKey());
            intent.putExtra(AuthorizationResponseParser.REDIRECT_URI_STATE, authInfo.getRedirectUrl());
            intent.putExtra("scope", authInfo.getScope());
            intent.putExtra("packagename", authInfo.getPackageName());
            intent.putExtra("key_hash", authInfo.getHash());
            intent.putExtra("_weibo_command_type", 3);
            intent.putExtra("_weibo_transaction", System.currentTimeMillis() + "");
            if (activity == null) {
                this.f557a.onError(new UiError(-1, "activity is null", ""));
            } else if (!a.a(activity, intent)) {
                this.f557a.onError(new UiError(-2, "your app is illegal", ""));
            } else {
                activity.startActivityForResult(intent, 32973);
                n.a(str, "start SsoActivity ");
            }
        } catch (Exception e) {
            n.a(n.f547a, "", e);
            this.f557a.onError(new UiError(-3, "occur exception", e.getMessage()));
        }
    }

    public final void b(Activity activity) {
        f0 f0Var;
        HashMap map = new HashMap();
        if (!g0.f538a) {
            throw new RuntimeException("please init sdk before use it. Wb.install()");
        }
        AuthInfo authInfo = g0.b;
        if (authInfo == null) {
            return;
        }
        map.put("client_id", authInfo.getAppKey());
        map.put("redirect_uri", authInfo.getRedirectUrl());
        map.put("scope", authInfo.getScope());
        map.put("packagename", authInfo.getPackageName());
        map.put("key_hash", authInfo.getHash());
        map.put(ServerProtocol.DIALOG_PARAM_RESPONSE_TYPE, AuthorizationResponseParser.CODE);
        map.put("version", "0041005000");
        map.put("luicode", "10000360");
        map.put("lfid", "OP_" + authInfo.getAppKey());
        Oauth2AccessToken accessToken = AccessTokenHelper.readAccessToken(activity);
        if (accessToken != null) {
            String accessToken2 = accessToken.getAccessToken();
            if (!TextUtils.isEmpty(accessToken.getAccessToken())) {
                map.put("trans_token", accessToken2);
                map.put("trans_access_token", accessToken2);
            }
        }
        StringBuilder sb = new StringBuilder("https://open.weibo.cn/oauth2/authorize?");
        StringBuilder sb2 = new StringBuilder();
        boolean z = true;
        for (String str : map.keySet()) {
            if (z) {
                z = false;
            } else {
                sb2.append("&");
            }
            String str2 = (String) map.get(str);
            if (!TextUtils.isEmpty(str2)) {
                try {
                    sb2.append(URLEncoder.encode(str, "UTF-8"));
                    sb2.append("=");
                    sb2.append(URLEncoder.encode(str2, "UTF-8"));
                } catch (UnsupportedEncodingException e) {
                    e.printStackTrace();
                }
            }
        }
        sb.append(sb2.toString());
        String string = sb.toString();
        if (this.f557a != null) {
            synchronized (f0.class) {
                f0Var = f0.a.f535a;
            }
            f0Var.getClass();
            String str3 = System.currentTimeMillis() + "";
            WbAuthListener wbAuthListener = this.f557a;
            synchronized (f0Var) {
                if (!TextUtils.isEmpty(str3) && wbAuthListener != null) {
                    f0Var.f534a.put(str3, wbAuthListener);
                }
            }
            Intent intent = new Intent(activity, (Class<?>) WebActivity.class);
            WebData webData = new WebData(authInfo, 2, string, str3);
            String str4 = System.currentTimeMillis() + "";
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
            bundle.putString("_weibo_transaction", str4);
            intent.putExtras(bundle);
            activity.startActivity(intent);
        }
    }
}
