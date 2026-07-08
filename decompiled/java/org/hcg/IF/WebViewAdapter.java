package org.hcg.IF;

import android.content.Context;
import android.util.Log;
import android.view.ViewGroup;
import android.webkit.CookieManager;
import android.webkit.WebSettings;
import android.webkit.WebView;
import com.clash.of.webview.WebViewHelper;

/* JADX INFO: loaded from: classes7.dex */
public class WebViewAdapter {
    private static final String TAG = "COK_IF";
    private static IF activity = null;
    public static WebView amazonTempWV = null;
    private static boolean isLogging = false;
    public static WebView theClosedWebView;

    private static void log(String str) {
        if (isLogging) {
            Log.d(TAG, str);
        }
    }

    public static void checkAndChange(IF r1, WebView webView, String str) {
        activity = r1;
        log("checkAndChange | url=" + str);
        Log.d(TAG, "checkAndChange | common activity.");
        WebSettings settings = webView.getSettings();
        settings.setJavaScriptEnabled(true);
        settings.setDomStorageEnabled(false);
        settings.setSupportMultipleWindows(false);
        settings.setMixedContentMode(1);
        webView.removeJavascriptInterface("searchBoxJavaBridge_");
        webView.removeJavascriptInterface("accessibility");
        webView.removeJavascriptInterface("accessibilityTraversal");
        webView.setWebViewClient(new WebViewHelper.JsWebViewClient(activity.getWebViewHelper()));
        webView.setWebChromeClient(new WebViewHelper.JsWebChromeClient(activity.getWebViewHelper()));
    }

    public static boolean removeAmazonTempWebView() {
        WebView webView = amazonTempWV;
        if (webView == null) {
            return false;
        }
        webView.clearCache(true);
        amazonTempWV.clearHistory();
        ((ViewGroup) amazonTempWV.getParent()).removeView(amazonTempWV);
        amazonTempWV.destroy();
        amazonTempWV = null;
        return true;
    }

    public static boolean preventRemoveAmazonRealWebView(WebView webView) {
        WebView webView2 = theClosedWebView;
        if (webView2 == null || webView2 == webView) {
            return false;
        }
        theClosedWebView = null;
        return true;
    }

    public static void clearAmazonCookies(Context context) {
        CookieManager cookieManager = CookieManager.getInstance();
        cookieManager.setAcceptCookie(true);
        cookieManager.removeSessionCookies(null);
        cookieManager.flush();
    }
}
