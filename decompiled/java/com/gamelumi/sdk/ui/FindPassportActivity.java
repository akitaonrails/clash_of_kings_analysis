package com.gamelumi.sdk.ui;

import android.graphics.Bitmap;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewParent;
import android.webkit.WebChromeClient;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.ProgressBar;
import android.widget.TextView;
import com.gamelumi.sdk.R;
import com.gamelumi.sdk.base.BaseActivity;
import com.gamelumi.sdk.config.HttpUrlConstants;

/* JADX INFO: loaded from: classes3.dex */
public class FindPassportActivity extends BaseActivity {
    private ProgressBar mPageLoading;
    private WebView mWebView;

    @Override // com.gamelumi.sdk.base.BaseActivity
    public int getActivityLayoutId() {
        return R.layout.game100d_activity_find_passport;
    }

    @Override // com.gamelumi.sdk.base.BaseActivity
    public void initView() {
        ((TextView) findViewById(R.id.game100d_tv_back_login)).setOnClickListener(new View.OnClickListener() { // from class: com.gamelumi.sdk.ui.FindPassportActivity.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                FindPassportActivity.this.finish();
            }
        });
        this.mPageLoading = (ProgressBar) findViewById(R.id.game100d_page_loading);
        this.mWebView = (WebView) findViewById(R.id.game100d_web_page);
        setWebSetting();
        this.mWebView.loadUrl(HttpUrlConstants.findPassword());
    }

    private void setWebSetting() {
        WebSettings settings = this.mWebView.getSettings();
        settings.setLoadWithOverviewMode(true);
        settings.setJavaScriptCanOpenWindowsAutomatically(true);
        this.mWebView.setVerticalScrollBarEnabled(false);
        this.mWebView.setHorizontalScrollBarEnabled(false);
        this.mWebView.setWebViewClient(new WebViewClient() { // from class: com.gamelumi.sdk.ui.FindPassportActivity.2
            @Override // android.webkit.WebViewClient
            public void onPageStarted(WebView webView, String str, Bitmap bitmap) {
                super.onPageStarted(webView, str, bitmap);
                FindPassportActivity.this.mPageLoading.setVisibility(0);
            }

            @Override // android.webkit.WebViewClient
            public void onPageFinished(WebView webView, String str) {
                super.onPageFinished(webView, str);
                FindPassportActivity.this.mPageLoading.setVisibility(4);
            }

            @Override // android.webkit.WebViewClient
            public boolean shouldOverrideUrlLoading(WebView webView, String str) {
                webView.loadUrl(str);
                return super.shouldOverrideUrlLoading(webView, str);
            }
        });
        this.mWebView.setWebChromeClient(new WebChromeClient() { // from class: com.gamelumi.sdk.ui.FindPassportActivity.3
            @Override // android.webkit.WebChromeClient
            public void onProgressChanged(WebView webView, int i) {
                super.onProgressChanged(webView, i);
                FindPassportActivity.this.mPageLoading.setProgress(i);
            }
        });
    }

    @Override // com.gamelumi.sdk.base.BaseActivity, android.app.Activity
    protected void onDestroy() {
        WebView webView = this.mWebView;
        if (webView != null) {
            ViewParent parent = webView.getParent();
            if (parent != null) {
                ((ViewGroup) parent).removeView(this.mWebView);
            }
            this.mWebView.stopLoading();
            this.mWebView.getSettings().setJavaScriptEnabled(false);
            this.mWebView.clearHistory();
            this.mWebView.clearView();
            this.mWebView.removeAllViews();
            this.mWebView.destroy();
        }
        super.onDestroy();
    }
}
