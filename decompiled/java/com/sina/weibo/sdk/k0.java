package com.sina.weibo.sdk;

import android.webkit.WebChromeClient;
import android.webkit.WebView;
import com.sina.weibo.sdk.web.WebActivity;

/* JADX INFO: loaded from: classes5.dex */
public final class k0 extends WebChromeClient {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public final /* synthetic */ WebActivity f546a;

    public k0(WebActivity webActivity) {
        this.f546a = webActivity;
    }

    @Override // android.webkit.WebChromeClient
    public final void onProgressChanged(WebView webView, int i) {
        super.onProgressChanged(webView, i);
        this.f546a.e.setProgress(i);
        if (i == 100) {
            this.f546a.e.setVisibility(4);
        } else {
            this.f546a.e.setVisibility(0);
        }
    }

    @Override // android.webkit.WebChromeClient
    public final void onReceivedTitle(WebView webView, String str) {
        super.onReceivedTitle(webView, str);
    }
}
