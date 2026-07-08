package com.clash.of.webview;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.text.TextUtils;
import android.util.Log;
import android.view.ViewGroup;
import android.webkit.MimeTypeMap;
import android.webkit.ValueCallback;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import com.amazon.identity.auth.device.api.authorization.AuthorizationManager;
import com.amazon.identity.auth.device.api.authorization.AuthorizeRequest;
import com.amazon.identity.auth.device.api.authorization.ProfileScope;
import com.amazon.identity.auth.device.api.authorization.ScopeFactory;
import com.amazonaws.services.s3.internal.Constants;
import com.clash.of.share.IShare;
import com.clash.of.share.ShareContent;
import com.clash.of.share.ShareManager;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.ndk.ECGNativeJniAdapter;
import com.elex.ecg.chatui.helper.GameAction;
import java.io.IOException;
import net.sf.json.util.JSONUtils;
import org.cocos2dx.ext.Native;
import org.hcg.IF.AmazonSignOutListener;
import org.hcg.IF.IF;
import org.hcg.IF.WebViewAdapter;

/* JADX INFO: loaded from: classes.dex */
public class WebViewHelper {
    private static final String CHAT_UID = "chatUid";
    private static final String CLOSE_URI_SCHEME = "ecgWebviewClose";
    private static final String ECG_CHAT = "ecgchat";
    private static final String H5_CALL_GAME_SCHEME = "cokh5callgame";
    private static final int JS_CHOOSER_RESULT_CODE = 9200;
    private static final String OPEN_SINGLE_CHAT = "webOpenSingleChat";
    private static final String OPEN_URI_SCHEME = "ecgOpenUrl";
    private static final String OPEN_URI_URL = "url";
    private static final String SHARE_METHOD = "shareResult";
    private static final String SHARE_SCHEME = "nativeShare";
    private static final String SURVEY_CLOSE_SCHEME = "https://api-survey.elex.com/action/close";
    private static final String TAG = "WebViewHelper";
    private static final String USER_NAME = "userName";
    private Activity activity;
    private Bundle extraBundle;
    private ValueCallback<Uri> valueCallback;
    private ValueCallback<Uri[]> valueCallbackL;

    public WebViewHelper(Activity activity) {
        this.activity = activity;
    }

    public void openImageChooserActivity() {
        Activity activity = this.activity;
        if (activity == null || activity.isFinishing()) {
            return;
        }
        Intent intent = new Intent("android.intent.action.GET_CONTENT");
        intent.addCategory("android.intent.category.OPENABLE");
        intent.setType(IF.IMAGE_UNSPECIFIED);
        this.activity.startActivityForResult(Intent.createChooser(intent, null), JS_CHOOSER_RESULT_CODE);
    }

    public void setExtraBundle(Bundle bundle) {
        this.extraBundle = bundle;
    }

    public boolean handlerActivityResult(int i, int i2, Intent intent) {
        if (JS_CHOOSER_RESULT_CODE != i) {
            return false;
        }
        if (-1 != i2) {
            return true;
        }
        if (this.valueCallback == null && this.valueCallbackL == null) {
            return true;
        }
        if (this.valueCallbackL != null) {
            return handlerActivityResultL(i, i2, intent);
        }
        Uri data = intent == null ? null : intent.getData();
        ValueCallback<Uri> valueCallback = this.valueCallback;
        if (valueCallback != null) {
            valueCallback.onReceiveValue(data);
            this.valueCallback = null;
        }
        return true;
    }

    /* JADX WARN: Removed duplicated region for block: B:14:0x0035  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public boolean handlerActivityResultL(int r4, int r5, android.content.Intent r6) {
        /*
            r3 = this;
            r4 = 1
            r5 = 0
            if (r6 == 0) goto L35
            java.lang.String r0 = r6.getDataString()
            r1 = 0
            if (r0 == 0) goto L14
            android.net.Uri[] r6 = new android.net.Uri[r4]
            android.net.Uri r0 = android.net.Uri.parse(r0)
            r6[r1] = r0
            goto L36
        L14:
            android.content.ClipData r6 = r6.getClipData()
            if (r6 == 0) goto L35
            int r0 = r6.getItemCount()
            android.net.Uri[] r0 = new android.net.Uri[r0]
        L20:
            int r2 = r6.getItemCount()
            if (r1 >= r2) goto L33
            android.content.ClipData$Item r2 = r6.getItemAt(r1)
            android.net.Uri r2 = r2.getUri()
            r0[r1] = r2
            int r1 = r1 + 1
            goto L20
        L33:
            r6 = r0
            goto L36
        L35:
            r6 = r5
        L36:
            android.webkit.ValueCallback<android.net.Uri[]> r0 = r3.valueCallbackL
            r0.onReceiveValue(r6)
            r3.valueCallbackL = r5
            return r4
        */
        throw new UnsupportedOperationException("Method not decompiled: com.clash.of.webview.WebViewHelper.handlerActivityResultL(int, int, android.content.Intent):boolean");
    }

    public void openFileChooser(ValueCallback<Uri> valueCallback) {
        Log.d(TAG, "openFileChooser For Android < 3.0");
        this.valueCallback = valueCallback;
        openImageChooserActivity();
    }

    public void openFileChooser(ValueCallback valueCallback, String str) {
        Log.d(TAG, "openFileChooser For Android  >= 3.0");
        this.valueCallback = valueCallback;
        openImageChooserActivity();
    }

    public void openFileChooser(ValueCallback<Uri> valueCallback, String str, String str2) {
        Log.d(TAG, "openFileChooser For Android  >= 4.1");
        this.valueCallback = valueCallback;
        openImageChooserActivity();
    }

    public boolean onShowFileChooser(WebView webView, ValueCallback<Uri[]> valueCallback, WebChromeClient.FileChooserParams fileChooserParams) {
        Log.d(TAG, "openFileChooser For Android >= 5.0");
        this.valueCallbackL = valueCallback;
        openImageChooserActivity();
        return true;
    }

    public boolean onHandlerHell(final WebView webView, String str) {
        if (!str.contains("ecgopenurl://webViewAdpter?url=amazonprime:")) {
            return false;
        }
        Log.d(TAG, "amazon prime activity process.");
        Uri uri = Uri.parse(str);
        if (!isOpenUrl(uri)) {
            return false;
        }
        String queryParameter = uri.getQueryParameter("url");
        if (TextUtils.isEmpty(queryParameter)) {
            Log.d(TAG, "onHandlerHell, openUrl is null!!!");
            return false;
        }
        if (queryParameter.contains("amazonprime:clearcookies")) {
            Log.d(TAG, "onHandlerHell, clear cookies.");
            WebViewAdapter.clearAmazonCookies(this.activity);
            if (IF.isSupportAmazon()) {
                AuthorizationManager.signOut(this.activity, new AmazonSignOutListener());
            }
        } else if (queryParameter.contains("amazonprime:LoginWithAmazon")) {
            Log.d(TAG, "onHandlerHell, LoginWithAmazon.");
            if (IF.isSupportAmazon()) {
                AuthorizationManager.authorize(new AuthorizeRequest.Builder(IF.getInstance().getAmazonRc()).addScopes(ScopeFactory.scopeNamed("profile prime:benefit_status"), ProfileScope.userId()).build());
            }
        } else {
            final String strReplace = queryParameter.replace("amazonprime:", "");
            IF.getInstance().runOnUiThread(new Runnable() { // from class: com.clash.of.webview.WebViewHelper.1
                @Override // java.lang.Runnable
                public void run() {
                    WebViewAdapter.theClosedWebView = webView;
                    WebViewHelper.this.closeWebView(webView);
                    Native.postNotification("onAmazonPrimeActivityProcess", strReplace);
                }
            });
        }
        return true;
    }

    private boolean isShareUrl(Uri uri) {
        if (uri == null) {
            return false;
        }
        return SHARE_SCHEME.equalsIgnoreCase(uri.getScheme());
    }

    public boolean onHandlerShare(final WebView webView, String str) {
        if (TextUtils.isEmpty(str)) {
            return false;
        }
        try {
            Uri uri = Uri.parse(str);
            if (!isShareUrl(uri)) {
                return false;
            }
            ShareContent shareContent = ShareContent.parse(uri);
            if (shareContent == null) {
                throw new IllegalArgumentException("Url parse params error!!!");
            }
            ShareManager.create(shareContent, new IShare.ShareListener() { // from class: com.clash.of.webview.WebViewHelper.2
                @Override // com.clash.of.share.IShare.ShareListener
                public void onShareResult(int i, int i2) {
                    Log.d(WebViewHelper.TAG, "onShareResult shareType:" + i + ", result:" + i2);
                    WebViewHelper.this.notifyShareResult(webView, i, i2);
                }
            }).share(shareContent);
            return true;
        } catch (Exception e) {
            Log.e(TAG, "onHandlerShare", e);
            return false;
        }
    }

    private boolean isOpenUrl(Uri uri) {
        if (uri == null) {
            return false;
        }
        return OPEN_URI_SCHEME.equalsIgnoreCase(uri.getScheme());
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean onHandlerOpenUrl(WebView webView, String str) {
        if (SwitchManager.isDisable(Constant.WEBVIEW_JUMP_BROWSER)) {
            Log.d(TAG, "onHandlerOpenUrl, switch is disable!!!");
            return false;
        }
        if (TextUtils.isEmpty(str)) {
            Log.d(TAG, "onHandlerOpenUrl, url is null!!!");
            return false;
        }
        try {
            Uri uri = Uri.parse(str);
            if (!isOpenUrl(uri)) {
                return false;
            }
            String queryParameter = uri.getQueryParameter("url");
            if (TextUtils.isEmpty(queryParameter)) {
                Log.d(TAG, "onHandlerOpenUrl, openUrl is null!!!");
                return true;
            }
            Log.d(TAG, "onHandlerOpenUrl, openUrl:" + queryParameter);
            Intent intent = new Intent("android.intent.action.VIEW");
            intent.setData(Uri.parse(queryParameter));
            Activity activity = this.activity;
            if (activity != null && !activity.isFinishing()) {
                this.activity.startActivity(intent);
            } else {
                Log.d(TAG, "onHandlerOpenUrl, Activity is null or finish.");
            }
            return true;
        } catch (Exception e) {
            Log.e(TAG, "onHandlerOpenUrl", e);
            return false;
        }
    }

    private boolean isOpenSingleChatUrl(Uri uri) {
        if (uri == null) {
            return false;
        }
        return OPEN_SINGLE_CHAT.equalsIgnoreCase(uri.getScheme());
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean onWebOpenSingleChat(WebView webView, String str) {
        if (TextUtils.isEmpty(str)) {
            Log.d(TAG, "onWebOpenSingleChat, url is null!!!");
            return false;
        }
        try {
            Uri uri = Uri.parse(str);
            if (!isOpenSingleChatUrl(uri)) {
                return false;
            }
            String queryParameter = uri.getQueryParameter(CHAT_UID);
            String queryParameter2 = uri.getQueryParameter("userName");
            if (queryParameter != null && queryParameter2 != null) {
                Class<?> cls = Class.forName("com.elex.chatservice.chatui.webview.WebViewActivity");
                Context context = webView.getContext();
                if ((context instanceof Activity) && cls.isInstance(context)) {
                    Activity activity = (Activity) context;
                    if (activity == null || activity.isFinishing()) {
                        return true;
                    }
                    ServiceInterface.showChatActivity(activity, queryParameter, queryParameter2);
                    return true;
                }
                ServiceInterface.showChatActivity(queryParameter, queryParameter2);
                return true;
            }
            return false;
        } catch (Exception e) {
            Log.e(TAG, "onWebOpenSingleChat", e);
            return false;
        }
    }

    private boolean isCloseUrl(Uri uri) {
        if (uri == null) {
            return false;
        }
        return CLOSE_URI_SCHEME.equalsIgnoreCase(uri.getScheme());
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean onHandlerCloseUrl(WebView webView, String str) {
        if (TextUtils.isEmpty(str)) {
            Log.d(TAG, "onHandlerCloseUrl, url is null!!!");
            return false;
        }
        try {
            if (!isCloseUrl(Uri.parse(str))) {
                return false;
            }
            Class<?> cls = Class.forName("com.elex.chatservice.chatui.webview.WebViewActivity");
            Context context = webView.getContext();
            if ((context instanceof Activity) && cls.isInstance(context)) {
                Activity activity = (Activity) context;
                if (activity == null || activity.isFinishing()) {
                    return true;
                }
                activity.finish();
                return true;
            }
            closeWebViewOnUiThread(webView);
            notifyGameOnGLThread();
            return true;
        } catch (Exception e) {
            Log.e(TAG, "onHandlerCloseUrl", e);
            return false;
        }
    }

    private boolean isEcgChatUrl(Uri uri) {
        if (uri == null) {
            return false;
        }
        return ECG_CHAT.equalsIgnoreCase(uri.getScheme());
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean onHandlerEcgChatUrl(WebView webView, String str) {
        if (TextUtils.isEmpty(str)) {
            Log.d(TAG, "onHandlerEcgChatUrl, url is null!!!");
            return false;
        }
        try {
            Uri uri = Uri.parse(str);
            if (!isEcgChatUrl(uri)) {
                return false;
            }
            String queryParameter = uri.getQueryParameter("param");
            Log.d(TAG, "onHandlerEcgChatUrl param:" + queryParameter);
            Class.forName("com.elex.chatservice.chatui.helper.CommonMessageHelper").getMethod("sendCommonMessage", String.class).invoke(null, queryParameter);
            return true;
        } catch (Exception e) {
            Log.e(TAG, "onHandlerEcgChatUrl", e);
            return false;
        }
    }

    private boolean isH5CallGameUrl(Uri uri) {
        if (uri == null) {
            return false;
        }
        return H5_CALL_GAME_SCHEME.equalsIgnoreCase(uri.getScheme());
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean onHandlerSurveyCLose(WebView webView, String str) {
        String string;
        Bundle bundle;
        boolean z = false;
        if (TextUtils.isEmpty(str)) {
            Log.d(TAG, "onHandlerSurveyCLose, url is null!!!");
            return false;
        }
        if (str.startsWith(SURVEY_CLOSE_SCHEME)) {
            Log.d(TAG, "Survey:" + str);
            Bundle bundle2 = this.extraBundle;
            if (bundle2 == null) {
                string = "";
            } else {
                string = bundle2.getString("actiontype");
            }
            z = true;
            if (!TextUtils.isEmpty(string) && "tencentSurvey".equals(string) && (bundle = this.extraBundle) != null) {
                Native.notifyGameTengXunWenJuanCommitStatus(bundle.getString("appid", "10001"), Native.nativeGetUID(), this.extraBundle.getString("surveyid"), 1);
            }
            Activity activity = this.activity;
            if (activity != null) {
                activity.setResult(-1);
                this.activity.finish();
            }
        }
        return z;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean onHandlerH5CallGameUrl(WebView webView, String str) {
        if (TextUtils.isEmpty(str)) {
            Log.d(TAG, "onHandlerH5CallGameUrl, url is null!!!");
            return false;
        }
        try {
            Uri uri = Uri.parse(str);
            if (!isH5CallGameUrl(uri)) {
                return false;
            }
            String queryParameter = uri.getQueryParameter("param");
            if (TextUtils.isEmpty(queryParameter)) {
                Log.d(TAG, "onHandlerH5CallGameUrl, openUrl is null!!!");
                return true;
            }
            Log.d(TAG, "onHandlerH5CallGameUrl, openUrl:" + queryParameter);
            GameAction.h5CallGame(uri.getLastPathSegment() + "?" + uri.getQuery());
            return true;
        } catch (Exception e) {
            Log.e(TAG, "onHandlerH5CallGameUrl", e);
            return false;
        }
    }

    private void notifyGameOnGLThread() {
        IF.getInstance().runOnGLThread(new Runnable() { // from class: com.clash.of.webview.WebViewHelper.3
            @Override // java.lang.Runnable
            public void run() {
                ECGNativeJniAdapter.webViewCloseNotificationGame();
            }
        });
    }

    private void closeWebViewOnUiThread(final WebView webView) {
        IF.getInstance().runOnUiThread(new Runnable() { // from class: com.clash.of.webview.WebViewHelper.4
            @Override // java.lang.Runnable
            public void run() {
                WebViewHelper.this.closeWebView(webView);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void closeWebView(WebView webView) {
        if (webView == null) {
            return;
        }
        try {
            if (webView.getParent() != null) {
                ((ViewGroup) webView.getParent()).removeView(webView);
            }
            webView.destroy();
            Log.d(TAG, "common close web view. target=" + webView);
        } catch (Exception e) {
            Log.e(TAG, "closeWebView", e);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void notifyShareResult(WebView webView, int i, int i2) {
        if (webView == null) {
            return;
        }
        callJSMethod(webView, SHARE_METHOD, Integer.valueOf(i), Integer.valueOf(i2));
    }

    public static class JsWebViewClient extends WebViewClient {
        private WebViewHelper helper;

        public JsWebViewClient(WebViewHelper webViewHelper) {
            this.helper = webViewHelper;
        }

        @Override // android.webkit.WebViewClient
        public boolean shouldOverrideUrlLoading(WebView webView, String str) {
            StringBuilder sb = new StringBuilder("shouldOverrideUrlLoading url:");
            sb.append(str == null ? Constants.NULL_VERSION_ID : str);
            Log.d(WebViewHelper.TAG, sb.toString());
            if (this.helper.onHandlerHell(webView, str) || this.helper.onHandlerShare(webView, str) || this.helper.onHandlerOpenUrl(webView, str) || this.helper.onHandlerCloseUrl(webView, str) || this.helper.onWebOpenSingleChat(webView, str) || this.helper.onHandlerEcgChatUrl(webView, str) || this.helper.onHandlerH5CallGameUrl(webView, str) || this.helper.onHandlerSurveyCLose(webView, str)) {
                return true;
            }
            Log.d(WebViewHelper.TAG, "loadUrl:" + str);
            webView.loadUrl(str);
            return true;
        }

        @Override // android.webkit.WebViewClient
        public void onPageFinished(WebView webView, String str) {
            webView.setBackgroundColor(-1);
        }

        @Override // android.webkit.WebViewClient
        public void onReceivedError(WebView webView, int i, String str, String str2) {
            Log.d(WebViewHelper.TAG, "onReceivedError " + i);
            webView.loadData(str, "text/html", "UTF-8");
        }

        @Override // android.webkit.WebViewClient
        public WebResourceResponse shouldInterceptRequest(WebView webView, String str) {
            String strSubstring = str.substring(str.lastIndexOf("/") + 1);
            String fileExtensionFromUrl = MimeTypeMap.getFileExtensionFromUrl(str);
            String mimeTypeFromExtension = !TextUtils.isEmpty(fileExtensionFromUrl) ? MimeTypeMap.getSingleton().getMimeTypeFromExtension(fileExtensionFromUrl.toLowerCase()) : null;
            if (str.contains("cokh5cache")) {
                try {
                    return new WebResourceResponse(mimeTypeFromExtension, "utf-8", webView.getContext().getAssets().open("h5/" + strSubstring));
                } catch (IOException e) {
                    e.printStackTrace();
                }
            }
            return super.shouldInterceptRequest(webView, str);
        }

        @Override // android.webkit.WebViewClient
        public WebResourceResponse shouldInterceptRequest(WebView webView, WebResourceRequest webResourceRequest) {
            String string = webResourceRequest.getUrl().toString();
            String strSubstring = string.substring(string.lastIndexOf("/") + 1);
            String fileExtensionFromUrl = MimeTypeMap.getFileExtensionFromUrl(string);
            String mimeTypeFromExtension = !TextUtils.isEmpty(fileExtensionFromUrl) ? MimeTypeMap.getSingleton().getMimeTypeFromExtension(fileExtensionFromUrl.toLowerCase()) : null;
            if (string.contains("cokh5cache")) {
                try {
                    return new WebResourceResponse(mimeTypeFromExtension, "utf-8", webView.getContext().getAssets().open("h5/" + strSubstring));
                } catch (IOException e) {
                    e.printStackTrace();
                }
            }
            return super.shouldInterceptRequest(webView, webResourceRequest);
        }
    }

    public static class JsWebChromeClient extends WebChromeClient {
        private WebViewHelper helper;

        public JsWebChromeClient(WebViewHelper webViewHelper) {
            this.helper = webViewHelper;
        }

        public void openFileChooser(ValueCallback<Uri> valueCallback) {
            this.helper.openFileChooser(valueCallback);
        }

        public void openFileChooser(ValueCallback valueCallback, String str) {
            this.helper.openFileChooser(valueCallback, str);
        }

        public void openFileChooser(ValueCallback<Uri> valueCallback, String str, String str2) {
            this.helper.openFileChooser(valueCallback, str, str2);
        }

        @Override // android.webkit.WebChromeClient
        public boolean onShowFileChooser(WebView webView, ValueCallback<Uri[]> valueCallback, WebChromeClient.FileChooserParams fileChooserParams) {
            return this.helper.onShowFileChooser(webView, valueCallback, fileChooserParams);
        }
    }

    private static void callJSMethod(WebView webView, String str, Object... objArr) {
        try {
            StringBuilder sb = new StringBuilder();
            sb.append("javascript:try{");
            sb.append(str);
            sb.append("(");
            String str2 = "";
            for (Object obj : objArr) {
                sb.append(str2);
                str2 = ",";
                if (obj instanceof String) {
                    sb.append(JSONUtils.SINGLE_QUOTE);
                }
                sb.append(obj);
                if (obj instanceof String) {
                    sb.append(JSONUtils.SINGLE_QUOTE);
                }
            }
            sb.append(")} catch(error) { console.error(error.message );}");
            String string = sb.toString();
            Log.i(TAG, "callJSMethod:" + string);
            webView.evaluateJavascript(string, null);
        } catch (Exception e) {
            Log.e(TAG, "callJSMethod", e);
        }
    }
}
