package com.lee.pullrefresh;

import android.app.Activity;
import android.os.Bundle;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import com.lee.pullrefresh.ui.PullToRefreshBase;
import com.lee.pullrefresh.ui.PullToRefreshWebView;
import java.text.SimpleDateFormat;
import java.util.Date;

/* JADX INFO: loaded from: classes5.dex */
public class PullRefreshWebViewActivity extends Activity {
    private static final String[] sUrls = {"http://www.baidu.com", "http://www.google.com", "http://www.163.com"};
    private SimpleDateFormat mDateFormat = new SimpleDateFormat("MM-dd HH:mm");
    int mIndex = 0;
    private PullToRefreshWebView mPullWebView;
    private WebView mWebView;

    @Override // android.app.Activity
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        setContentView(R.layout.pull_refresh_webview);
        PullToRefreshWebView pullToRefreshWebView = (PullToRefreshWebView) findViewById(R.id.pull_webview);
        this.mPullWebView = pullToRefreshWebView;
        pullToRefreshWebView.setOnRefreshListener(new PullToRefreshBase.OnRefreshListener<WebView>() { // from class: com.lee.pullrefresh.PullRefreshWebViewActivity.1
            @Override // com.lee.pullrefresh.ui.PullToRefreshBase.OnRefreshListener
            public void onPullUpToRefresh(PullToRefreshBase<WebView> pullToRefreshBase) {
            }

            @Override // com.lee.pullrefresh.ui.PullToRefreshBase.OnRefreshListener
            public void onPullDownToRefresh(PullToRefreshBase<WebView> pullToRefreshBase) {
                PullRefreshWebViewActivity.this.loadUrl();
            }
        });
        WebView refreshableView = this.mPullWebView.getRefreshableView();
        this.mWebView = refreshableView;
        refreshableView.setWebViewClient(new WebViewClient() { // from class: com.lee.pullrefresh.PullRefreshWebViewActivity.2
            @Override // android.webkit.WebViewClient
            public boolean shouldOverrideUrlLoading(WebView webView, String str) {
                return false;
            }

            @Override // android.webkit.WebViewClient
            public void onPageFinished(WebView webView, String str) {
                PullRefreshWebViewActivity.this.mPullWebView.onPullDownRefreshComplete();
                PullRefreshWebViewActivity.this.setLastUpdateTime();
            }
        });
        loadUrl();
        setLastUpdateTime();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void setLastUpdateTime() {
        this.mPullWebView.setLastUpdatedLabel(formatDateTime(System.currentTimeMillis()));
    }

    private String formatDateTime(long j) {
        if (0 == j) {
            return "";
        }
        return this.mDateFormat.format(new Date(j));
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void loadUrl() {
        String[] strArr = sUrls;
        int length = this.mIndex % strArr.length;
        this.mIndex = length;
        String str = strArr[length];
        this.mIndex = length + 1;
        this.mWebView.loadUrl(str);
    }

    static class JSInterface {
        public void getClass2() {
        }

        JSInterface() {
        }
    }
}
