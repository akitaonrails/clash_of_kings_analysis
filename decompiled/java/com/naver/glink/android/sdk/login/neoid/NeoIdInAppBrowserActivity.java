package com.naver.glink.android.sdk.login.neoid;

import android.R;
import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.Rect;
import android.net.Uri;
import android.os.Bundle;
import android.os.Message;
import android.text.TextUtils;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.webkit.DownloadListener;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceError;
import android.webkit.WebResourceRequest;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.RelativeLayout;
import com.naver.glink.android.sdk.a.n;
import java.net.URISyntaxException;
import java.util.HashMap;

/* JADX INFO: loaded from: classes5.dex */
public class NeoIdInAppBrowserActivity extends Activity implements View.OnClickListener {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public String f154a;
    final DownloadListener b = new DownloadListener() { // from class: com.naver.glink.android.sdk.login.neoid.NeoIdInAppBrowserActivity.2
        @Override // android.webkit.DownloadListener
        public void onDownloadStart(String str, String str2, String str3, String str4, long j) {
            Intent intent = new Intent("android.intent.action.VIEW");
            intent.setDataAndType(Uri.parse(str), str4);
            try {
                NeoIdInAppBrowserActivity.this.startActivity(intent);
            } catch (Throwable th) {
                th.printStackTrace();
                try {
                    intent.setData(Uri.parse(str));
                    NeoIdInAppBrowserActivity.this.startActivity(intent);
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        }
    };
    private Context c;
    private byte[] d;
    private byte[] e;
    private ImageView f;
    private WebView g;
    private ProgressBar h;
    private RelativeLayout i;
    private LinearLayout j;
    private boolean k;
    private String l;
    private String m;
    private boolean n;

    private boolean a(String str) {
        return false;
    }

    public class c {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        public static final String f159a = "from_token_login";
        public static final String b = "url";
        public static final String c = "finish_url";
        public static final String d = "content";

        public c() {
        }
    }

    public class d {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        public static final String f160a = "url";

        public d() {
        }
    }

    @Override // android.app.Activity
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        a();
        b();
        c();
        if (this.f154a == null) {
            return;
        }
        if (TextUtils.isEmpty(this.m)) {
            this.g.loadUrl(this.f154a);
        } else {
            this.g.loadDataWithBaseURL(this.f154a, this.m, "text/html", null, null);
        }
    }

    private void a() {
        this.c = this;
        if (getIntent() != null) {
            this.k = getIntent().getBooleanExtra(c.f159a, false);
            this.f154a = getIntent().getStringExtra("url");
            this.l = getIntent().getStringExtra(c.c);
            this.m = getIntent().getStringExtra("content");
        }
    }

    @Override // android.app.Activity
    public void onResume() {
        super.onResume();
        WebView webView = this.g;
        if (webView != null) {
            webView.resumeTimers();
            this.g.onResume();
        }
    }

    @Override // android.app.Activity
    public void onPause() {
        super.onPause();
        if (this.g != null) {
            this.g.onPause();
        }
    }

    @Override // android.app.Activity
    public void onDestroy() {
        super.onDestroy();
        this.d = null;
        this.e = null;
        WebView webView = this.g;
        if (webView != null) {
            webView.stopLoading();
            ((ViewGroup) this.g.getParent()).removeView(this.g);
            LinearLayout linearLayout = this.j;
            if (linearLayout != null) {
                linearLayout.removeView(this.g);
            }
            this.g.removeAllViews();
            this.g.destroy();
            this.g = null;
        }
    }

    private void b() {
        requestWindowFeature(1);
        this.d = com.naver.glink.android.sdk.login.neoid.b.a(com.naver.glink.android.sdk.login.neoid.b.f164a);
        this.e = com.naver.glink.android.sdk.login.neoid.b.a(com.naver.glink.android.sdk.login.neoid.b.b);
        ProgressBar progressBar = new ProgressBar(this, null, R.attr.progressBarStyleHorizontal);
        this.h = progressBar;
        progressBar.setLayoutParams(new LinearLayout.LayoutParams(-1, 5));
        this.h.setVisibility(8);
        this.h.setMax(100);
        WebView webView = new WebView(this);
        this.g = webView;
        webView.setLayoutParams(new LinearLayout.LayoutParams(-1, -1, 1.0f));
        this.g.getSettings().setJavaScriptEnabled(true);
        this.g.setVerticalScrollbarOverlay(true);
        this.g.setHorizontalScrollbarOverlay(true);
        this.g.setWebViewClient(new b());
        this.g.setWebChromeClient(new a());
        this.g.setDownloadListener(this.b);
        this.g.getSettings().setUserAgentString(this.g.getSettings().getUserAgentString() + " " + com.naver.glink.android.sdk.login.neoid.a.c(this));
        ImageView imageView = new ImageView(this);
        this.f = imageView;
        imageView.setLayoutParams(new RelativeLayout.LayoutParams(-2, -2));
        this.f.setImageResource(com.naver.glink.android.sdk.R.drawable.gl_ls_btn_login_back);
        this.f.setPadding(n.a(17.0f), n.a(10.0f), 0, 0);
        this.f.setClickable(true);
        this.f.setOnClickListener(this);
        LinearLayout linearLayout = new LinearLayout(this);
        this.j = linearLayout;
        linearLayout.setLayoutParams(new RelativeLayout.LayoutParams(-1, -1));
        this.j.setOrientation(1);
        this.j.addView(this.h);
        this.j.addView(this.g);
        RelativeLayout relativeLayout = new RelativeLayout(this);
        this.i = relativeLayout;
        relativeLayout.setLayoutParams(new RelativeLayout.LayoutParams(-1, -1));
        this.i.addView(this.j);
        this.i.addView(this.f);
        setContentView(this.i);
    }

    private void c() {
        final LinearLayout linearLayout = this.j;
        linearLayout.getViewTreeObserver().addOnGlobalLayoutListener(new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.naver.glink.android.sdk.login.neoid.NeoIdInAppBrowserActivity.1
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                linearLayout.getWindowVisibleDisplayFrame(new Rect());
            }
        });
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        if (view == this.f) {
            d();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void d() {
        try {
            this.g.stopLoading();
        } catch (Exception e) {
            e.printStackTrace();
        }
        finish();
    }

    @Override // android.app.Activity
    public void finish() {
        super.finish();
        if (this.n) {
            return;
        }
        NeoIdSdkManager.a(false);
    }

    private class a extends WebChromeClient {
        private a() {
        }

        @Override // android.webkit.WebChromeClient
        public void onProgressChanged(WebView webView, int i) {
            if (NeoIdInAppBrowserActivity.this.h != null) {
                NeoIdInAppBrowserActivity.this.h.setProgress(i);
            }
        }
    }

    private class b extends WebViewClient {
        private String b = "";

        public b() {
        }

        @Override // android.webkit.WebViewClient
        public void onPageStarted(WebView webView, String str, Bitmap bitmap) {
            if (NeoIdInAppBrowserActivity.this.a(false, this.b, str)) {
                NeoIdInAppBrowserActivity.this.g.stopLoading();
                if (NeoIdInAppBrowserActivity.this.k) {
                    NeoIdInAppBrowserActivity.this.setResult(-1, new Intent().putExtra("url", str));
                } else {
                    NeoIdSdkManager.a(str);
                    NeoIdInAppBrowserActivity.this.n = true;
                }
                NeoIdInAppBrowserActivity.this.d();
                return;
            }
            super.onPageStarted(webView, str, bitmap);
            if (NeoIdInAppBrowserActivity.this.h != null) {
                NeoIdInAppBrowserActivity.this.h.setVisibility(0);
            }
        }

        @Override // android.webkit.WebViewClient
        public boolean shouldOverrideUrlLoading(WebView webView, String str) {
            Uri uri;
            byte b = -1;
            if (NeoIdInAppBrowserActivity.this.a(true, this.b, str)) {
                NeoIdInAppBrowserActivity.this.g.stopLoading();
                if (NeoIdInAppBrowserActivity.this.k) {
                    NeoIdInAppBrowserActivity.this.setResult(-1, new Intent().putExtra("url", str));
                } else {
                    NeoIdSdkManager.a(str);
                    NeoIdInAppBrowserActivity.this.n = true;
                }
                NeoIdInAppBrowserActivity.this.d();
                return true;
            }
            try {
                uri = Uri.parse(str);
                String scheme = uri.getScheme();
                int iHashCode = scheme.hashCode();
                if (iHashCode != -1081306052) {
                    if (iHashCode == 98444513 && scheme.equals("glink")) {
                        b = 1;
                    }
                } else if (scheme.equals("market")) {
                    b = 0;
                }
            } catch (Exception unused) {
            }
            if (b == 0) {
                NeoIdInAppBrowserActivity.this.startActivity(new Intent("android.intent.action.VIEW", Uri.parse(str)));
                return true;
            }
            if (b == 1) {
                if ("join".equals(uri.getHost())) {
                    com.naver.glink.android.sdk.b.c();
                } else {
                    a(uri);
                }
                return true;
            }
            HashMap map = new HashMap();
            map.put("Referer", NeoIdInAppBrowserActivity.this.f154a);
            webView.loadUrl(str, map);
            this.b = str;
            return true;
        }

        @Override // android.webkit.WebViewClient
        public void onPageFinished(WebView webView, String str) {
            super.onPageFinished(webView, str);
            if (NeoIdInAppBrowserActivity.this.h != null) {
                NeoIdInAppBrowserActivity.this.h.setVisibility(8);
            }
        }

        @Override // android.webkit.WebViewClient
        public void onReceivedError(WebView webView, int i, String str, String str2) {
            if (NeoIdInAppBrowserActivity.this.h != null) {
                NeoIdInAppBrowserActivity.this.h.setVisibility(8);
            }
            super.onReceivedError(webView, i, str, str2);
        }

        @Override // android.webkit.WebViewClient
        public void onReceivedError(WebView webView, WebResourceRequest webResourceRequest, WebResourceError webResourceError) {
            if (NeoIdInAppBrowserActivity.this.h != null) {
                NeoIdInAppBrowserActivity.this.h.setVisibility(8);
            }
            super.onReceivedError(webView, webResourceRequest, webResourceError);
        }

        @Override // android.webkit.WebViewClient
        public void onFormResubmission(WebView webView, Message message, Message message2) {
            super.onFormResubmission(webView, message, message2);
        }

        private void a(Uri uri) {
            Intent uri2;
            try {
                String host = uri.getHost();
                if (TextUtils.isEmpty(host) || !"openUrl".equals(host) || (uri2 = Intent.parseUri(String.valueOf(uri.getQueryParameter("url")), 1)) == null) {
                    return;
                }
                NeoIdInAppBrowserActivity.this.startActivity(uri2);
            } catch (URISyntaxException e) {
                e.printStackTrace();
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean a(boolean z, String str, String str2) {
        String str3;
        if (str2 == null || (str3 = this.l) == null) {
            return false;
        }
        return str2.contains(str3);
    }
}
