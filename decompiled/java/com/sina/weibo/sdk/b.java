package com.sina.weibo.sdk;

import android.app.Activity;
import android.graphics.Bitmap;
import android.os.Bundle;
import android.text.TextUtils;
import android.webkit.WebResourceRequest;
import android.webkit.WebView;
import com.sina.weibo.sdk.auth.AccessTokenHelper;
import com.sina.weibo.sdk.auth.AuthInfo;
import com.sina.weibo.sdk.auth.Oauth2AccessToken;
import com.sina.weibo.sdk.auth.WbAuthListener;
import com.sina.weibo.sdk.common.UiError;
import com.sina.weibo.sdk.web.WebActivity;
import java.net.MalformedURLException;
import java.net.URL;

/* JADX INFO: loaded from: classes5.dex */
public final class b extends d {
    public b(Activity activity, l0 l0Var, e eVar) {
        super(activity, l0Var, eVar);
    }

    @Override // com.sina.weibo.sdk.d
    public final boolean a() {
        b();
        return true;
    }

    @Override // com.sina.weibo.sdk.d
    public final void b() {
        WbAuthListener wbAuthListener;
        String str = this.d.f531a.d;
        if (!TextUtils.isEmpty(str)) {
            f0 f0Var = this.f529a;
            synchronized (f0Var) {
                if (TextUtils.isEmpty(str)) {
                    wbAuthListener = null;
                } else {
                    wbAuthListener = (WbAuthListener) f0Var.f534a.get(str);
                }
            }
            this.e = wbAuthListener;
            if (wbAuthListener != null) {
                wbAuthListener.onCancel();
            }
            f0 f0Var2 = this.f529a;
            synchronized (f0Var2) {
                if (!TextUtils.isEmpty(str)) {
                    f0Var2.f534a.remove(str);
                }
            }
        }
        l0 l0Var = this.c;
        if (l0Var != null) {
            ((WebActivity) l0Var).finish();
        }
    }

    @Override // com.sina.weibo.sdk.d, android.webkit.WebViewClient
    public final void onPageFinished(WebView webView, String str) {
        Bundle bundleA;
        WbAuthListener wbAuthListener;
        super.onPageFinished(webView, str);
        AuthInfo authInfo = this.d.f531a.f556a;
        if (authInfo == null || !str.startsWith(authInfo.getRedirectUrl())) {
            return;
        }
        String str2 = this.d.f531a.d;
        if (!TextUtils.isEmpty(str2)) {
            f0 f0Var = this.f529a;
            synchronized (f0Var) {
                bundleA = null;
                wbAuthListener = TextUtils.isEmpty(str2) ? null : (WbAuthListener) f0Var.f534a.get(str2);
            }
            this.e = wbAuthListener;
            if (wbAuthListener != null) {
                char[] cArr = d0.f530a;
                try {
                    bundleA = d0.a(new URL(str).getQuery());
                } catch (MalformedURLException e) {
                    e.printStackTrace();
                }
                if (bundleA != null) {
                    String string = bundleA.getString("error");
                    String string2 = bundleA.getString("error_code");
                    String string3 = bundleA.getString("error_description");
                    if (TextUtils.isEmpty(string) && TextUtils.isEmpty(string2)) {
                        Oauth2AccessToken accessToken = Oauth2AccessToken.parseAccessToken(bundleA);
                        AccessTokenHelper.writeAccessToken(this.b, accessToken);
                        this.e.onComplete(accessToken);
                    } else {
                        this.e.onError(new UiError(-1, string2, string3));
                    }
                } else {
                    this.e.onError(new UiError(-1, "bundle is null", "parse url error"));
                }
                f0 f0Var2 = this.f529a;
                synchronized (f0Var2) {
                    if (!TextUtils.isEmpty(str2)) {
                        f0Var2.f534a.remove(str2);
                    }
                }
            }
        }
        l0 l0Var = this.c;
        if (l0Var != null) {
            ((WebActivity) l0Var).finish();
        }
    }

    @Override // com.sina.weibo.sdk.d, android.webkit.WebViewClient
    public final void onPageStarted(WebView webView, String str, Bitmap bitmap) {
        super.onPageStarted(webView, str, bitmap);
    }

    @Override // com.sina.weibo.sdk.d, android.webkit.WebViewClient
    public final boolean shouldOverrideUrlLoading(WebView webView, WebResourceRequest webResourceRequest) {
        Bundle bundleA;
        String string = webResourceRequest.getUrl().toString();
        AuthInfo authInfo = this.d.f531a.f556a;
        if (authInfo != null && string.startsWith(authInfo.getRedirectUrl())) {
            char[] cArr = d0.f530a;
            try {
                bundleA = d0.a(new URL(string).getQuery());
            } catch (MalformedURLException e) {
                e.printStackTrace();
                bundleA = null;
            }
            if (bundleA != null) {
                return !TextUtils.isEmpty(bundleA.getString("access_token"));
            }
        }
        return false;
    }

    @Override // android.webkit.WebViewClient
    public final boolean shouldOverrideUrlLoading(WebView webView, String str) {
        Bundle bundleA;
        AuthInfo authInfo = this.d.f531a.f556a;
        if (authInfo != null && str.startsWith(authInfo.getRedirectUrl())) {
            char[] cArr = d0.f530a;
            try {
                bundleA = d0.a(new URL(str).getQuery());
            } catch (MalformedURLException e) {
                e.printStackTrace();
                bundleA = null;
            }
            if (bundleA != null) {
                return !TextUtils.isEmpty(bundleA.getString("access_token"));
            }
        }
        return false;
    }
}
