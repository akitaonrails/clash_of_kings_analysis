package com.sina.weibo.sdk;

import android.app.Activity;
import android.graphics.Bitmap;
import android.os.Bundle;
import android.text.TextUtils;
import android.webkit.WebResourceRequest;
import android.webkit.WebView;
import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.sina.weibo.sdk.web.WebActivity;
import java.net.URI;
import java.net.URISyntaxException;

/* JADX INFO: loaded from: classes5.dex */
public final class x extends d {
    public x(Activity activity, l0 l0Var, e eVar) {
        super(activity, l0Var, eVar);
    }

    @Override // com.sina.weibo.sdk.d
    public final boolean a() {
        b();
        return true;
    }

    @Override // com.sina.weibo.sdk.d
    public final void b() {
        a(1, "cancel share!!!");
        l0 l0Var = this.c;
        if (l0Var != null) {
            ((WebActivity) l0Var).finish();
        }
    }

    @Override // com.sina.weibo.sdk.d, android.webkit.WebViewClient
    public final void onPageFinished(WebView webView, String str) {
        super.onPageFinished(webView, str);
    }

    @Override // com.sina.weibo.sdk.d, android.webkit.WebViewClient
    public final void onPageStarted(WebView webView, String str, Bitmap bitmap) {
        super.onPageStarted(webView, str, bitmap);
    }

    @Override // android.webkit.WebViewClient
    public final boolean shouldOverrideUrlLoading(WebView webView, String str) {
        Bundle bundleA;
        if (TextUtils.isEmpty(str) || !str.startsWith("sinaweibo://browser/close")) {
            return false;
        }
        char[] cArr = d0.f530a;
        try {
            bundleA = d0.a(new URI(str).getQuery());
        } catch (URISyntaxException e) {
            e.printStackTrace();
            bundleA = null;
        }
        if (bundleA != null) {
            String string = bundleA.getString(AuthorizationResponseParser.CODE);
            String string2 = bundleA.getString("msg");
            if ("0".equals(string)) {
                a(0, string2);
            } else {
                a(2, string2);
            }
        } else {
            a(2, "bundle is null!!!");
        }
        l0 l0Var = this.c;
        if (l0Var == null) {
            return true;
        }
        ((WebActivity) l0Var).finish();
        return true;
    }

    @Override // com.sina.weibo.sdk.d, android.webkit.WebViewClient
    public final boolean shouldOverrideUrlLoading(WebView webView, WebResourceRequest webResourceRequest) {
        Bundle bundleA;
        String string = webResourceRequest.getUrl().toString();
        if (TextUtils.isEmpty(string) || !string.startsWith("sinaweibo://browser/close")) {
            return false;
        }
        char[] cArr = d0.f530a;
        try {
            bundleA = d0.a(new URI(string).getQuery());
        } catch (URISyntaxException e) {
            e.printStackTrace();
            bundleA = null;
        }
        if (bundleA != null) {
            String string2 = bundleA.getString(AuthorizationResponseParser.CODE);
            String string3 = bundleA.getString("msg");
            if (TextUtils.isEmpty(string2)) {
                a(1, "code is null!!!");
            } else if ("0".equals(string2)) {
                a(0, string3);
            } else {
                a(2, string3);
            }
        } else {
            a(2, "bundle is null!!!");
        }
        l0 l0Var = this.c;
        if (l0Var != null) {
            ((WebActivity) l0Var).finish();
        }
        return true;
    }
}
