package com.sobot.web.activity;

import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Context;
import android.content.Intent;
import android.graphics.Rect;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.text.TextUtils;
import android.util.Log;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.webkit.DownloadListener;
import android.webkit.ValueCallback;
import android.webkit.WebChromeClient;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.content.FileProvider;
import androidx.core.view.OnApplyWindowInsetsListener;
import androidx.core.view.ViewCompat;
import androidx.core.view.WindowInsetsCompat;
import com.facebook.internal.security.CertificateUtil;
import com.facebook.share.internal.MessengerShareContentUtility;
import com.google.android.gms.drive.DriveFile;
import com.sobot.web.R;
import com.sobot.web.utils.CommonUtils;
import com.sobot.web.utils.LogUtils;
import com.sobot.web.utils.StringUtils;
import java.io.File;
import java.io.UnsupportedEncodingException;
import java.net.URL;
import java.net.URLDecoder;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

/* JADX INFO: loaded from: classes5.dex */
public class SobotWebViewActivity extends AppCompatActivity {
    private static final int MAX_URL_LENGTH = 8000;
    private static final int REQUEST_CODE_ALBUM = 273;
    private static final String TAG = "SobotWebViewActivity";
    private TextView btnBackward;
    private TextView btnCopyLink;
    private TextView btnForward;
    private TextView btnRefresh;
    protected File cameraFile;
    private ImageView ivBack;
    private LinearLayout llBottomBar;
    private LinearLayout llTitle;
    private WebView mWebView;
    private TextView tvTitle;
    private ValueCallback<Uri[]> uploadMessageAboveL;
    private String url;
    private boolean isShowNav = true;
    private int navBgColor = -15108398;
    private int navTextColor = -1;
    private boolean isShowBottomBar = true;
    private int bottomBarBgColor = -657931;
    private int bottomBarTextColor = -13421773;
    private boolean isKeyboardShown = false;
    private ViewTreeObserver.OnGlobalLayoutListener keyboardLayoutListener = new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.sobot.web.activity.SobotWebViewActivity.1
        @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
        public void onGlobalLayout() {
            try {
                Rect rect = new Rect();
                SobotWebViewActivity.this.mWebView.getWindowVisibleDisplayFrame(rect);
                int height = SobotWebViewActivity.this.mWebView.getRootView().getHeight();
                int height2 = height - rect.bottom;
                if (SobotWebViewActivity.this.llTitle != null && SobotWebViewActivity.this.llTitle.getVisibility() == 0) {
                    height2 -= SobotWebViewActivity.this.llTitle.getHeight();
                }
                if (height2 < 0) {
                    height2 = 0;
                }
                LogUtils.i("键盘高度===========" + height2);
                boolean z = ((double) height2) > ((double) height) * 0.15d;
                if (!z || SobotWebViewActivity.this.isKeyboardShown) {
                    if (z || !SobotWebViewActivity.this.isKeyboardShown) {
                        return;
                    }
                    SobotWebViewActivity.this.isKeyboardShown = false;
                    SobotWebViewActivity.this.resetWebViewLayout();
                    return;
                }
                SobotWebViewActivity.this.isKeyboardShown = true;
                SobotWebViewActivity.this.adjustWebViewForKeyboard(height2);
            } catch (Exception unused) {
            }
        }
    };

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        setContentView(R.layout.activity_sobot_webview);
        if (getIntent() != null) {
            this.url = getIntent().getStringExtra("url");
            Bundle bundleExtra = getIntent().getBundleExtra("config");
            if (bundleExtra != null) {
                this.isShowNav = bundleExtra.getBoolean("showNav", true);
                this.navBgColor = bundleExtra.getInt("navBgColor", -15108398);
                this.navTextColor = bundleExtra.getInt("navTextColor", -1);
                this.isShowBottomBar = bundleExtra.getBoolean("showBottomBar", true);
                this.bottomBarBgColor = bundleExtra.getInt("bottomBarBgColor", -657931);
                this.bottomBarTextColor = bundleExtra.getInt("bottomBarTextColor", -13421773);
            }
        }
        initView();
        initWebView();
        loadSafeUrl(this.url);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void adjustWebViewForKeyboard(int i) {
        try {
            LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) this.mWebView.getLayoutParams();
            layoutParams.height = this.mWebView.getHeight() - i;
            this.mWebView.setLayoutParams(layoutParams);
        } catch (Exception unused) {
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void resetWebViewLayout() {
        try {
            LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) this.mWebView.getLayoutParams();
            layoutParams.height = -1;
            this.mWebView.setLayoutParams(layoutParams);
        } catch (Exception unused) {
        }
    }

    private void initView() {
        this.mWebView = (WebView) findViewById(R.id.web_view);
        this.tvTitle = (TextView) findViewById(R.id.tv_title);
        this.ivBack = (ImageView) findViewById(R.id.iv_back);
        this.llTitle = (LinearLayout) findViewById(R.id.ll_title);
        this.llBottomBar = (LinearLayout) findViewById(R.id.ll_bottom_bar);
        this.btnBackward = (TextView) findViewById(R.id.btn_backward);
        this.btnForward = (TextView) findViewById(R.id.btn_forward);
        this.btnCopyLink = (TextView) findViewById(R.id.btn_copy_link);
        this.btnRefresh = (TextView) findViewById(R.id.btn_refresh);
        if (this.isShowNav) {
            this.llTitle.setVisibility(0);
            this.llTitle.setBackgroundColor(this.navBgColor);
            this.tvTitle.setTextColor(this.navTextColor);
        } else {
            this.llTitle.setVisibility(8);
        }
        if (this.isShowBottomBar) {
            this.llBottomBar.setVisibility(0);
            this.llBottomBar.setBackgroundColor(this.bottomBarBgColor);
            this.btnBackward.setTextColor(this.bottomBarTextColor);
            this.btnForward.setTextColor(this.bottomBarTextColor);
            this.btnCopyLink.setTextColor(this.bottomBarTextColor);
            this.btnRefresh.setTextColor(this.bottomBarTextColor);
        } else {
            this.llBottomBar.setVisibility(8);
        }
        int targetSdkVersion = CommonUtils.getTargetSdkVersion(this);
        if (Build.VERSION.SDK_INT >= 35 && targetSdkVersion >= 35) {
            try {
                ViewCompat.setOnApplyWindowInsetsListener(getWindow().getDecorView(), new OnApplyWindowInsetsListener() { // from class: com.sobot.web.activity.SobotWebViewActivity.2
                    @Override // androidx.core.view.OnApplyWindowInsetsListener
                    public WindowInsetsCompat onApplyWindowInsets(View view, WindowInsetsCompat windowInsetsCompat) {
                        int i = windowInsetsCompat.getInsets(WindowInsetsCompat.Type.systemBars()).top;
                        int i2 = windowInsetsCompat.getInsets(WindowInsetsCompat.Type.systemBars()).bottom;
                        View viewFindViewById = SobotWebViewActivity.this.findViewById(R.id.view_root);
                        if (viewFindViewById != null) {
                            viewFindViewById.setPadding(0, 0, 0, i2);
                        }
                        LogUtils.d("底部状态栏高度:========" + i2);
                        return windowInsetsCompat;
                    }
                });
            } catch (Exception unused) {
            }
        }
        this.ivBack.setOnClickListener(new View.OnClickListener() { // from class: com.sobot.web.activity.SobotWebViewActivity.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                SobotWebViewActivity.this.onBackPressed();
            }
        });
        this.btnBackward.setOnClickListener(new View.OnClickListener() { // from class: com.sobot.web.activity.SobotWebViewActivity.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (SobotWebViewActivity.this.mWebView.canGoBack()) {
                    SobotWebViewActivity.this.mWebView.goBack();
                }
            }
        });
        this.btnForward.setOnClickListener(new View.OnClickListener() { // from class: com.sobot.web.activity.SobotWebViewActivity.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (SobotWebViewActivity.this.mWebView.canGoForward()) {
                    SobotWebViewActivity.this.mWebView.goForward();
                }
            }
        });
        this.btnCopyLink.setOnClickListener(new View.OnClickListener() { // from class: com.sobot.web.activity.SobotWebViewActivity.6
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                SobotWebViewActivity.this.copyCurrentUrl();
            }
        });
        this.btnRefresh.setOnClickListener(new View.OnClickListener() { // from class: com.sobot.web.activity.SobotWebViewActivity.7
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                SobotWebViewActivity.this.mWebView.reload();
            }
        });
    }

    private void initWebView() {
        try {
            this.mWebView.removeJavascriptInterface("searchBoxJavaBridge_");
        } catch (Exception unused) {
        }
        this.mWebView.setDownloadListener(new DownloadListener() { // from class: com.sobot.web.activity.SobotWebViewActivity.8
            @Override // android.webkit.DownloadListener
            public void onDownloadStart(String str, String str2, String str3, String str4, long j) {
                Intent intent = new Intent();
                intent.setAction("android.intent.action.VIEW");
                intent.addFlags(DriveFile.MODE_READ_ONLY);
                intent.setData(Uri.parse(str));
                SobotWebViewActivity.this.startActivity(intent);
            }
        });
        this.mWebView.getViewTreeObserver().addOnGlobalLayoutListener(this.keyboardLayoutListener);
        this.mWebView.removeJavascriptInterface("searchBoxJavaBridge_");
        this.mWebView.getSettings().setDefaultFontSize(16);
        this.mWebView.getSettings().setTextZoom(100);
        this.mWebView.getSettings().setAllowFileAccess(false);
        this.mWebView.getSettings().setJavaScriptEnabled(true);
        this.mWebView.getSettings().setCacheMode(-1);
        this.mWebView.getSettings().setDomStorageEnabled(true);
        this.mWebView.getSettings().setLoadsImagesAutomatically(true);
        this.mWebView.getSettings().setBlockNetworkImage(false);
        this.mWebView.getSettings().setSavePassword(false);
        this.mWebView.getSettings().setMixedContentMode(2);
        this.mWebView.removeJavascriptInterface("searchBoxJavaBridge_");
        this.mWebView.removeJavascriptInterface("accessibility");
        this.mWebView.removeJavascriptInterface("accessibilityTraversal");
        this.mWebView.getSettings().setDatabaseEnabled(true);
        this.mWebView.setWebViewClient(new WebViewClient() { // from class: com.sobot.web.activity.SobotWebViewActivity.9
            @Override // android.webkit.WebViewClient
            public boolean shouldOverrideUrlLoading(WebView webView, String str) {
                return false;
            }

            @Override // android.webkit.WebViewClient
            public void onReceivedError(WebView webView, int i, String str, String str2) {
                super.onReceivedError(webView, i, str, str2);
            }

            @Override // android.webkit.WebViewClient
            public void onPageFinished(WebView webView, String str) {
                super.onPageFinished(webView, str);
                SobotWebViewActivity.this.updateButtonStates();
            }
        });
        this.mWebView.setWebChromeClient(new WebChromeClient() { // from class: com.sobot.web.activity.SobotWebViewActivity.10
            @Override // android.webkit.WebChromeClient
            public void onProgressChanged(WebView webView, int i) {
            }

            @Override // android.webkit.WebChromeClient
            public void onReceivedTitle(WebView webView, String str) {
                super.onReceivedTitle(webView, str);
                if (TextUtils.isEmpty(str)) {
                    return;
                }
                SobotWebViewActivity.this.tvTitle.setText(str);
            }

            @Override // android.webkit.WebChromeClient
            public boolean onShowFileChooser(WebView webView, ValueCallback<Uri[]> valueCallback, WebChromeClient.FileChooserParams fileChooserParams) {
                SobotWebViewActivity.this.uploadMessageAboveL = valueCallback;
                try {
                    Intent intentCreateIntent = fileChooserParams.createIntent();
                    if (intentCreateIntent != null && intentCreateIntent.hasExtra("capture")) {
                        "camera".equals(intentCreateIntent.getStringExtra("capture"));
                    }
                } catch (Exception e) {
                    LogUtils.e("Error in onShowFileChooser", e);
                }
                SobotWebViewActivity.this.chooseFile(fileChooserParams.getAcceptTypes());
                return true;
            }
        });
    }

    public void loadSafeUrl(String str) {
        if (this.mWebView == null || TextUtils.isEmpty(str)) {
            return;
        }
        String strTrim = str.trim();
        try {
            if (strTrim.startsWith("<") && strTrim.endsWith(">")) {
                this.mWebView.loadDataWithBaseURL(null, strTrim, "text/html", "UTF-8", null);
                Log.d(TAG, "load HTML content");
                return;
            }
            if (!strTrim.startsWith("http://") && !strTrim.startsWith("https://")) {
                strTrim = "http://" + strTrim;
            }
            String strEncodeFullUrl = encodeFullUrl(strTrim);
            this.mWebView.loadUrl(strEncodeFullUrl);
            Log.d(TAG, "loadUrl: " + strEncodeFullUrl);
        } catch (Exception e) {
            Log.e(TAG, "loadSafeUrl exception", e);
            this.mWebView.loadUrl(strTrim);
        }
    }

    private String encodeFullUrl(String str) {
        try {
            URL url = new URL(str);
            StringBuilder sb = new StringBuilder();
            sb.append(url.getProtocol());
            sb.append("://");
            sb.append(url.getHost());
            if (url.getPort() != -1) {
                sb.append(CertificateUtil.DELIMITER);
                sb.append(url.getPort());
            }
            if (url.getPath() != null) {
                sb.append(url.getPath());
            }
            String query = url.getQuery();
            if (query != null) {
                String[] strArrSplit = query.split("&");
                sb.append("?");
                for (int i = 0; i < strArrSplit.length; i++) {
                    int iIndexOf = strArrSplit[i].indexOf(61);
                    if (iIndexOf <= 0) {
                        sb.append(URLEncoder.encode(strArrSplit[i], "UTF-8"));
                    } else {
                        String strSubstring = strArrSplit[i].substring(0, iIndexOf);
                        String strSubstring2 = strArrSplit[i].substring(iIndexOf + 1);
                        sb.append(strSubstring);
                        sb.append("=");
                        sb.append(URLEncoder.encode(strSubstring2, "UTF-8"));
                    }
                    if (i < strArrSplit.length - 1) {
                        sb.append("&");
                    }
                }
            }
            return sb.toString();
        } catch (Exception e) {
            Log.w(TAG, "encodeFullUrl failed", e);
            return str;
        }
    }

    private void postAsBody(String str) {
        try {
            this.mWebView.postUrl("https://yourserver.com/redirect", ("url=" + Uri.encode(str)).getBytes(StandardCharsets.UTF_8));
            Log.d(TAG, "postUrl to proxy, length=" + str.length());
        } catch (Exception e) {
            Log.e(TAG, "postAsBody failed", e);
        }
    }

    private void loadUrl() {
        if (TextUtils.isEmpty(this.url)) {
            return;
        }
        try {
            if (this.url.startsWith("http://") || this.url.startsWith("https://")) {
                String strDecode = URLDecoder.decode(this.url, "UTF-8");
                Log.d(TAG, "=============2=url=" + strDecode);
                this.mWebView.loadUrl(strDecode);
            } else if (this.url.trim().startsWith("<") && this.url.trim().endsWith(">")) {
                this.mWebView.loadDataWithBaseURL(null, this.url, "text/html", "UTF-8", null);
            } else {
                this.url = "http://" + this.url;
                Log.d(TAG, "=============1=url=" + this.url);
                this.mWebView.loadUrl(this.url);
            }
        } catch (UnsupportedEncodingException e) {
            e.printStackTrace();
            Log.d(TAG, "=============3=url=" + this.url);
            this.mWebView.loadUrl(this.url);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateButtonStates() {
        this.btnBackward.setEnabled(this.mWebView.canGoBack());
        this.btnForward.setEnabled(this.mWebView.canGoForward());
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void copyCurrentUrl() {
        String url = this.mWebView.getUrl();
        if (TextUtils.isEmpty(url)) {
            return;
        }
        ((ClipboardManager) getSystemService("clipboard")).setPrimaryClip(ClipData.newPlainText(MessengerShareContentUtility.BUTTON_URL_TYPE, url));
        Toast.makeText(this, "链接已复制", 0).show();
    }

    @Override // androidx.activity.ComponentActivity, android.app.Activity
    public void onBackPressed() {
        if (this.mWebView.canGoBack()) {
            this.mWebView.goBack();
        } else {
            super.onBackPressed();
            finish();
        }
    }

    @Override // androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onResume() {
        super.onResume();
        WebView webView = this.mWebView;
        if (webView != null) {
            webView.onResume();
        }
    }

    @Override // androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onPause() {
        WebView webView = this.mWebView;
        if (webView != null) {
            webView.onPause();
        }
        super.onPause();
    }

    @Override // androidx.appcompat.app.AppCompatActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
        WebView webView = this.mWebView;
        if (webView != null) {
            webView.loadUrl("about:blank");
            this.mWebView.stopLoading();
            this.mWebView.setWebChromeClient(null);
            this.mWebView.setWebViewClient(null);
            this.mWebView.getViewTreeObserver().removeOnGlobalLayoutListener(this.keyboardLayoutListener);
            this.mWebView.removeAllViews();
            ViewGroup viewGroup = (ViewGroup) this.mWebView.getParent();
            if (viewGroup != null) {
                viewGroup.removeView(this.mWebView);
            }
            this.mWebView.destroy();
        }
    }

    @Override // androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onSaveInstanceState(Bundle bundle) {
        bundle.putString("url", this.url);
        super.onSaveInstanceState(bundle);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void chooseFile(String[] strArr) {
        Intent intent = new Intent("android.intent.action.GET_CONTENT");
        intent.addCategory("android.intent.category.OPENABLE");
        if (strArr != null && strArr.length > 0) {
            if (strArr.length == 1) {
                if (StringUtils.isEmpty(strArr[0])) {
                    intent.setType("*/*");
                } else {
                    intent.setType(strArr[0]);
                }
            } else {
                intent.setType("*/*");
                intent.putExtra("android.intent.extra.MIME_TYPES", strArr);
            }
        } else {
            intent.setType("*/*");
        }
        startActivityForResult(intent, 273);
    }

    /* JADX WARN: Removed duplicated region for block: B:21:0x0034  */
    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    protected void onActivityResult(int r5, int r6, android.content.Intent r7) {
        /*
            r4 = this;
            super.onActivityResult(r5, r6, r7)
            r0 = 273(0x111, float:3.83E-43)
            if (r5 == r0) goto Lb
            r1 = 1003(0x3eb, float:1.406E-42)
            if (r5 != r1) goto L4a
        Lb:
            android.webkit.ValueCallback<android.net.Uri[]> r1 = r4.uploadMessageAboveL
            if (r1 != 0) goto L10
            return
        L10:
            r2 = -1
            r3 = 0
            if (r6 == r2) goto L1a
            r1.onReceiveValue(r3)
            r4.uploadMessageAboveL = r3
            return
        L1a:
            if (r5 != r0) goto L23
            if (r7 == 0) goto L34
            android.net.Uri r5 = r7.getData()
            goto L35
        L23:
            java.io.File r5 = r4.cameraFile
            if (r5 == 0) goto L34
            boolean r5 = r5.exists()
            if (r5 == 0) goto L34
            java.io.File r5 = r4.cameraFile
            android.net.Uri r5 = r4.getUri(r4, r5)
            goto L35
        L34:
            r5 = r3
        L35:
            if (r5 == 0) goto L43
            android.webkit.ValueCallback<android.net.Uri[]> r6 = r4.uploadMessageAboveL
            r7 = 1
            android.net.Uri[] r7 = new android.net.Uri[r7]
            r0 = 0
            r7[r0] = r5
            r6.onReceiveValue(r7)
            goto L48
        L43:
            android.webkit.ValueCallback<android.net.Uri[]> r5 = r4.uploadMessageAboveL
            r5.onReceiveValue(r3)
        L48:
            r4.uploadMessageAboveL = r3
        L4a:
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: com.sobot.web.activity.SobotWebViewActivity.onActivityResult(int, int, android.content.Intent):void");
    }

    public Uri getUri(Context context, File file) {
        if (Build.VERSION.SDK_INT >= 24) {
            return FileProvider.getUriForFile(context, context.getPackageName() + ".sobot_fileprovider", file);
        }
        return Uri.fromFile(file);
    }
}
