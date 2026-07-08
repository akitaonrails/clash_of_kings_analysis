package com.elex.chatservice.chatui.webview;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import android.text.TextUtils;
import android.webkit.WebChromeClient;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.FrameLayout;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import java.lang.reflect.Method;

/* JADX INFO: loaded from: classes.dex */
public class WebViewActivity extends Activity {
    public static final String EXTRA_KEY = "extra";
    private static final String TAG = "WebViewActivity";
    public static final String WEB_URL = "arg_web_url";
    public Bundle actionBundle = null;
    private String mUrl;
    private WebView mWebView;
    private Object mWebViewHelper;

    @Override // android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        requestWindowFeature(1);
        if (bundle == null) {
            this.mUrl = getIntent().getStringExtra(WEB_URL);
            this.actionBundle = getIntent().getExtras();
        } else {
            this.mUrl = bundle.getString(WEB_URL);
            this.actionBundle = bundle.getBundle(EXTRA_KEY);
        }
        Bundle bundle2 = this.actionBundle;
        if (bundle2 != null) {
            String string = bundle2.getString("actiontype");
            if (!TextUtils.isEmpty(string) && "tencentSurvey".equals(string)) {
                Intent intent = new Intent();
                intent.putExtras(this.actionBundle);
                setResult(0, intent);
            }
        }
        initWebView();
        WebView webView = this.mWebView;
        if (webView != null) {
            webView.loadUrl(this.mUrl);
        }
    }

    @Override // android.app.Activity
    protected void onSaveInstanceState(Bundle bundle) {
        super.onSaveInstanceState(bundle);
        bundle.putString(WEB_URL, this.mUrl);
        bundle.putBundle(EXTRA_KEY, this.actionBundle);
    }

    @Override // android.app.Activity
    protected void onActivityResult(int i, int i2, Intent intent) {
        super.onActivityResult(i, i2, intent);
        try {
            if (this.mWebViewHelper == null) {
                return;
            }
            intent.putExtra(EXTRA_KEY, this.actionBundle);
            Class<?> cls = this.mWebViewHelper.getClass();
            Class<?> cls2 = Integer.TYPE;
            Method method = cls.getMethod("handlerActivityResult", cls2, cls2, Intent.class);
            if (method != null) {
                method.invoke(this.mWebViewHelper, Integer.valueOf(i), Integer.valueOf(i2), intent);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "onActivityResult err:", e);
        }
    }

    @Override // android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
        WebView webView = this.mWebView;
        if (webView != null) {
            webView.destroy();
        }
    }

    private void initWebView() {
        FrameLayout frameLayout = new FrameLayout(this);
        addContentView(frameLayout, new FrameLayout.LayoutParams(-1, -1));
        this.mWebView = new WebView(this);
        this.mWebView.getSettings().setMixedContentMode(1);
        this.mWebView.requestFocus();
        this.mWebView.setBackgroundColor(0);
        this.mWebView.setBackgroundColor(-1711276033);
        initWebViewConfig();
        frameLayout.addView(this.mWebView);
    }

    private void initWebViewConfig() {
        if (SwitchManager.isEnable(Constant.WEBVIEW_LOCAL_CACHE)) {
            this.mWebView.getSettings().setCacheMode(-1);
        } else {
            this.mWebView.getSettings().setCacheMode(2);
        }
        this.mWebView.getSettings().setJavaScriptEnabled(true);
        this.mWebView.removeJavascriptInterface("searchBoxJavaBridge_");
        this.mWebView.removeJavascriptInterface("accessibility");
        this.mWebView.removeJavascriptInterface("accessibilityTraversal");
        this.mWebView.getSettings().setMixedContentMode(1);
        iniWebViewHelper();
        setWebViewExtraBundle(this.actionBundle);
        WebViewClient webViewClient = getWebViewClient();
        if (webViewClient != null) {
            this.mWebView.setWebViewClient(webViewClient);
        }
        WebChromeClient webChromeClient = getWebChromeClient();
        if (webChromeClient != null) {
            this.mWebView.setWebChromeClient(webChromeClient);
        }
    }

    private void iniWebViewHelper() {
        try {
            this.mWebViewHelper = Class.forName("com.clash.of.webview.WebViewHelper").getConstructor(Activity.class).newInstance(this);
        } catch (Exception e) {
            SDKLog.e(TAG, "getWebViewHelper err:", e);
        }
    }

    private void setWebViewExtraBundle(Bundle bundle) {
        Object obj = this.mWebViewHelper;
        if (obj == null) {
            SDKLog.e(TAG, "mWebViewHelper is null, init first!");
            return;
        }
        try {
            obj.getClass().getMethod("setExtraBundle", Bundle.class).invoke(this.mWebViewHelper, bundle);
        } catch (NoSuchMethodException e) {
            SDKLog.e(TAG, "setExtraBundle method not found:", e);
        } catch (Exception e2) {
            SDKLog.e(TAG, "setExtraBundle invoke err:", e2);
        }
    }

    private WebViewClient getWebViewClient() {
        if (this.mWebViewHelper == null) {
            return null;
        }
        try {
            return (WebViewClient) Class.forName("com.clash.of.webview.WebViewHelper$JsWebViewClient").getConstructor(this.mWebViewHelper.getClass()).newInstance(this.mWebViewHelper);
        } catch (Exception e) {
            SDKLog.e(TAG, "getWebViewClient err:", e);
            return null;
        }
    }

    private WebChromeClient getWebChromeClient() {
        try {
            return (WebChromeClient) Class.forName("com.clash.of.webview.WebViewHelper$JsWebChromeClient").getConstructor(this.mWebViewHelper.getClass()).newInstance(this.mWebViewHelper);
        } catch (Exception e) {
            SDKLog.e(TAG, "getWebChromeClient err:", e);
            return null;
        }
    }

    public static void showActivity(Context context, String str) {
        try {
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("Url is null!");
            }
            if (context instanceof Activity) {
                Activity activity = (Activity) context;
                Intent intent = new Intent(activity, (Class<?>) WebViewActivity.class);
                intent.putExtra(WEB_URL, str);
                activity.startActivity(intent);
                activity.overridePendingTransition(R.anim.in_from_right, R.anim.out_to_left);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "showActivity err:", e);
        }
    }

    public static void showActivityWithType(Context context, String str, Bundle bundle) {
        try {
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("Url is null!");
            }
            if (context instanceof Activity) {
                Activity activity = (Activity) context;
                Intent intent = new Intent(activity, (Class<?>) WebViewActivity.class);
                intent.putExtra(WEB_URL, str);
                intent.putExtras(bundle);
                activity.startActivityForResult(intent, 9201);
                activity.overridePendingTransition(R.anim.in_from_right, R.anim.out_to_left);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "showActivity err:", e);
        }
    }
}
