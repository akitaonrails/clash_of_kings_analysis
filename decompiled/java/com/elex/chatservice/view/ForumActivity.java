package com.elex.chatservice.view;

import android.accounts.Account;
import android.accounts.AccountManager;
import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.Rect;
import android.os.Bundle;
import android.os.Message;
import android.view.LayoutInflater;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.webkit.WebChromeClient;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.Button;
import android.widget.ImageButton;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.RelativeLayout;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.util.CompatibleApiUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.MathUtil;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;
import java.util.Locale;
import java.util.regex.Pattern;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ForumActivity extends MyActionBarActivity {
    public static final int WEBVIEW_TYPE_FORFUM = 0;
    public static final int WEBVIEW_TYPE_SHARE = 2;
    public static final int WEBVIEW_TYPE_TRANSLATION_OPTIMIZATION = 1;
    private static final String homePage = "f.elex.com/forums/1-Clash-of-Kings";
    private static final String homePageHttp = "https://f.elex.com/forums/1-Clash-of-Kings";
    private static int lastScrollX = -1;
    private static int lastScrollY = -1;
    private ImageButton backButton;
    private RelativeLayout bottomButtonBar;
    private Button closeButton;
    private String currentWebUrl;
    private ImageButton forwardButton;
    private Bundle instanceState;
    private MyWebChromeClient myWebChromeClient;
    private LinearLayout navButtonLinearLayout;
    private ProgressBar progressBar;
    private ImageButton refreshButton;
    private Button translateButton;
    private WebView webView;
    private RelativeLayout webViewContainer;
    private int webLoadingProgress = 0;
    public String targetUrl = "";
    public String gmailAccount = "";
    private boolean webPageTranslated = false;
    private boolean isLoadingTranslationPage = true;
    public int webViewType = 0;
    private String loginUrl = "";
    private int usableHeight = -1;
    private boolean isPopupWebviewShowing = false;
    public boolean isFirstLogin = true;
    private boolean needToRecoverLastPosition = false;
    private boolean adjustSizeCompleted = false;

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    public void onCreate(Bundle bundle) {
        Bundle extras = getIntent().getExtras();
        if (extras != null) {
            this.bundle = new Bundle(extras);
            if (extras.getString("forumUrl") != null) {
                this.targetUrl = extras.getString("forumUrl");
            }
            if (extras.getInt("webViewType") != -1) {
                this.webViewType = extras.getInt("webViewType", 0);
            }
        }
        ChatServiceController.toggleFullScreen(false, true, this);
        super.onCreate(bundle);
        ((LayoutInflater) getSystemService("layout_inflater")).inflate(R.layout.cs__forum_fragment, (ViewGroup) this.fragmentLayout, true);
        showRightBtn(null);
        generateWebviewUrl();
        this.bottomButtonBar = (RelativeLayout) findViewById(R.id.bottomButtonBar);
        this.navButtonLinearLayout = (LinearLayout) findViewById(R.id.cs__NavButtonLinearLayout);
        int i = this.webViewType;
        if (i == 0) {
            this.titleLabel.setText(LanguageManager.getLangByKey(LanguageKeys.TITLE_FORUM));
        } else if (i == 1) {
            this.titleLabel.setText(LanguageManager.getLangByKey(LanguageKeys.TITLE_TRANSLATION_OPTIMIZATION));
        } else if (i == 2) {
            this.titleLabel.setText(LanguageManager.getLangByKey(LanguageKeys.MAIL_TABNAME_FIGHT));
            this.navButtonLinearLayout.setVisibility(8);
        }
        this.webViewContainer = (RelativeLayout) findViewById(R.id.messagesListLayout);
        this.webView = (WebView) findViewById(R.id.cs__webView);
        MyWebChromeClient myWebChromeClient = new MyWebChromeClient();
        this.myWebChromeClient = myWebChromeClient;
        this.webView.setWebChromeClient(myWebChromeClient);
        this.webView.getSettings().setJavaScriptEnabled(true);
        this.webView.getSettings().setMixedContentMode(1);
        this.webView.getSettings().setSupportMultipleWindows(true);
        this.webView.getSettings().setJavaScriptCanOpenWindowsAutomatically(true);
        this.webView.setScrollBarStyle(33554432);
        this.webView.removeJavascriptInterface("searchBoxJavaBridge_");
        this.webView.removeJavascriptInterface("accessibility");
        this.webView.removeJavascriptInterface("accessibilityTraversal");
        this.webView.setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.chatservice.view.ForumActivity.1
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view, MotionEvent motionEvent) {
                if (motionEvent.getAction() != 1 || view.hasFocus()) {
                    return false;
                }
                view.requestFocus();
                return false;
            }
        });
        this.backButton = (ImageButton) findViewById(R.id.cs__backButton);
        this.forwardButton = (ImageButton) findViewById(R.id.cs__forwardButton);
        this.refreshButton = (ImageButton) findViewById(R.id.cs__refreshButton);
        this.translateButton = (Button) findViewById(R.id.cs__translateButton);
        this.closeButton = (Button) findViewById(R.id.cs__closeButton);
        this.translateButton.setText(LanguageManager.getLangByKey(LanguageKeys.MENU_TRANSLATE));
        this.backButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ForumActivity.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                ForumActivity.this.webView.goBack();
            }
        });
        this.forwardButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ForumActivity.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                ForumActivity.this.webView.goForward();
            }
        });
        this.refreshButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ForumActivity.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                ForumActivity.this.webView.reload();
            }
        });
        this.translateButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ForumActivity.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                ForumActivity.this.onTranslateButtonClick();
            }
        });
        this.closeButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ForumActivity.6
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                ForumActivity.this.onCloseButtonClick();
            }
        });
        showCloseButton(false);
        refreshButtonState();
        ProgressBar progressBar = (ProgressBar) findViewById(R.id.progressBar);
        this.progressBar = progressBar;
        progressBar.setVisibility(8);
        this.webView.setWebViewClient(new WebViewClient() { // from class: com.elex.chatservice.view.ForumActivity.7
            @Override // android.webkit.WebViewClient
            public void onPageFinished(WebView webView, String str) {
            }

            @Override // android.webkit.WebViewClient
            public boolean shouldOverrideUrlLoading(WebView webView, String str) {
                return false;
            }

            @Override // android.webkit.WebViewClient
            public void onPageStarted(WebView webView, String str, Bitmap bitmap) {
                ForumActivity.this.handlePageStarted();
            }
        });
        this.fragmentLayout.getViewTreeObserver().addOnGlobalLayoutListener(new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.ForumActivity.8
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                ForumActivity.this.checkGlobalLayoutChange();
                ForumActivity.this.adjustHeight();
            }
        });
        loadFirstPage();
    }

    public void saveState() {
        lastScrollX = this.webView.getScrollX();
        lastScrollY = this.webView.getScrollY();
        Bundle bundle = new Bundle();
        this.instanceState = bundle;
        this.webView.saveState(bundle);
    }

    protected int computeUsableHeight() {
        Rect rect = new Rect();
        this.fragmentLayout.getWindowVisibleDisplayFrame(rect);
        return rect.bottom - rect.top;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void checkGlobalLayoutChange() {
        int iComputeUsableHeight = computeUsableHeight();
        int i = this.usableHeight;
        if (i == -1 && iComputeUsableHeight > 0) {
            this.usableHeight = iComputeUsableHeight;
        } else if (i - iComputeUsableHeight > 200) {
            showBottomBar(false);
        } else {
            showBottomBar(true);
            this.usableHeight = iComputeUsableHeight;
        }
    }

    private void showBottomBar(boolean z) {
        this.bottomButtonBar.setVisibility(z ? 0 : 8);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showCloseButton(boolean z) {
        this.translateButton.setVisibility(z ? 8 : 0);
        this.closeButton.setVisibility(z ? 0 : 8);
    }

    private void generateWebviewUrl() {
        int i = this.webViewType;
        if (i != 0) {
            if (i != 1) {
                if (i == 2) {
                    this.loginUrl = this.targetUrl;
                    return;
                }
                return;
            } else if (ChatServiceController.getInstance().isInDummyHost()) {
                this.loginUrl = "https://184.173.82.76/translate/add?sign=f33b1689f9a6532115c201aed977b450&uid=1381424418000001&userLang=en&fromLang=zh-Hans";
                return;
            } else {
                this.loginUrl = this.targetUrl;
                return;
            }
        }
        getGmailAccount(this);
        String strMd5 = MathUtil.md5(UserManager.getInstance().getCurrentUser().uid + "accesstoken");
        if (!UserManager.getInstance().getCurrentUser().userName.equals("") && !UserManager.getInstance().getCurrentUser().uid.equals("")) {
            this.loginUrl = "https://f.elex.com/game_login.php?username=" + UserManager.getInstance().getCurrentUser().userName + "&userid=" + UserManager.getInstance().getCurrentUser().uid + "&useremail=" + this.gmailAccount + "&accesstoken=" + strMd5 + "&lang=" + ConfigManager.getInstance().gameLang;
            return;
        }
        if (ChatServiceController.getInstance().isInDummyHost()) {
            this.loginUrl = "https://f.elex.com/game_login.php?username=ceshi&userid=222&useremail=test@qq.com&accesstoken=b9656cbedd14b59e139bdb14379312f2&lang=" + ConfigManager.getInstance().gameLang;
        } else {
            this.loginUrl = "https://f.elex.com/game_login.php?lang=" + ConfigManager.getInstance().gameLang;
        }
    }

    public static boolean matchEmail(String str) {
        return Pattern.compile("\\w+([-+.]\\w+)*@\\w+([-.]\\w+)*\\.\\w+([-.]\\w+)*").matcher(str).matches();
    }

    public void getGmailAccount(Context context) {
        try {
            for (Account account : AccountManager.get(context).getAccountsByType("com.google")) {
                String str = account.name;
                if (matchEmail(str)) {
                    this.gmailAccount = str;
                    return;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            this.gmailAccount = "";
        }
    }

    private void loadFirstPage() {
        boolean z;
        if (this.isFirstLogin) {
            this.isFirstLogin = false;
            z = false;
        } else {
            z = true;
        }
        Bundle bundle = this.instanceState;
        if (bundle != null) {
            this.webView.restoreState(bundle);
            this.needToRecoverLastPosition = true;
        }
        if (!z) {
            int i = this.webViewType;
            if (i == 0) {
                if (StringUtils.isNotEmpty(this.targetUrl)) {
                    loadUrl(this.loginUrl + "&userurl=" + this.targetUrl);
                } else {
                    loadUrl(this.loginUrl + "&userurl=f.elex.com/forums/1-Clash-of-Kings");
                }
                this.targetUrl = "";
            } else if (i == 1 || i == 2) {
                loadUrl(this.loginUrl);
            }
            this.needToRecoverLastPosition = false;
            return;
        }
        int i2 = this.webViewType;
        if (i2 != 0) {
            if (i2 == 1) {
                loadUrl(this.loginUrl);
            }
        } else {
            if (StringUtils.isNotEmpty(this.targetUrl)) {
                loadUrl(this.targetUrl);
                this.needToRecoverLastPosition = false;
            } else if (this.instanceState == null) {
                loadUrl(homePageHttp);
            }
            this.targetUrl = "";
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Type inference failed for: r0v1, types: [com.elex.chatservice.view.ForumActivity$9] */
    public void handlePageStarted() {
        refreshButtonState();
        this.webLoadingProgress = 5;
        new Thread() { // from class: com.elex.chatservice.view.ForumActivity.9
            @Override // java.lang.Thread, java.lang.Runnable
            public void run() {
                while (ForumActivity.this.webLoadingProgress < 100) {
                    try {
                        if (ChatServiceController.getCurrentActivity() == null) {
                            ForumActivity.this.webLoadingProgress = 100;
                        } else {
                            ChatServiceController.getCurrentActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ForumActivity.9.1
                                @Override // java.lang.Runnable
                                public void run() {
                                    try {
                                        ForumActivity.this.webLoadingProgress = ForumActivity.this.webView.getProgress();
                                        ForumActivity.this.progressBar.setMax(100);
                                        ForumActivity.this.progressBar.setIndeterminate(false);
                                        ForumActivity.this.progressBar.setVisibility(0);
                                        if (ForumActivity.this.webLoadingProgress > 5) {
                                            ForumActivity.this.progressBar.setProgress(ForumActivity.this.webLoadingProgress);
                                        }
                                    } catch (Exception e) {
                                        LogUtil.printException(e);
                                    }
                                }
                            });
                            Thread.sleep(100L);
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                }
                ForumActivity.this.onLoadingFinished();
            }
        }.start();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onLoadingFinished() {
        if (ChatServiceController.getCurrentActivity() != null) {
            ChatServiceController.getCurrentActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ForumActivity.10
                @Override // java.lang.Runnable
                public void run() {
                    ForumActivity.this.progressBar.setVisibility(8);
                    if (ForumActivity.this.isLoadingTranslationPage) {
                        ForumActivity.this.isLoadingTranslationPage = false;
                    }
                    ForumActivity.this.refreshButtonState();
                    if (ForumActivity.this.needToRecoverLastPosition) {
                        ForumActivity.this.needToRecoverLastPosition = false;
                        if (ForumActivity.lastScrollX != -1 && ForumActivity.lastScrollY != -1) {
                            ForumActivity.this.webView.scrollTo(ForumActivity.lastScrollX, ForumActivity.lastScrollY);
                        }
                        int unused = ForumActivity.lastScrollX = -1;
                        int unused2 = ForumActivity.lastScrollY = -1;
                    }
                    ForumActivity.this.calcCurrentWebUrl();
                    if (ForumActivity.this.webView.getUrl().contains("translate.google")) {
                        ForumActivity.this.webPageTranslated = true;
                        ForumActivity.this.translateButton.setText(LanguageManager.getLangByKey(LanguageKeys.MENU_ORIGINALLAN));
                    } else {
                        ForumActivity.this.webPageTranslated = false;
                        ForumActivity.this.translateButton.setText(LanguageManager.getLangByKey(LanguageKeys.MENU_TRANSLATE));
                    }
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void calcCurrentWebUrl() {
        String url = this.webView.getUrl();
        if (url.contains("=https:") && !url.contains("=https://translate.google")) {
            int iIndexOf = url.indexOf("&langpair=");
            int iIndexOf2 = url.indexOf("=http:");
            int iIndexOf3 = url.indexOf("&sandbox=");
            int iIndexOf4 = url.indexOf("&depth=");
            int iIndexOf5 = url.indexOf("&usg=");
            int iIndexOf6 = url.indexOf("%3Fs%3D");
            int length = url.length();
            if (iIndexOf4 > iIndexOf2) {
                if (length < iIndexOf4) {
                    iIndexOf4 = length;
                }
                length = iIndexOf4;
            }
            if (iIndexOf5 > iIndexOf2) {
                if (length < iIndexOf5) {
                    iIndexOf5 = length;
                }
                length = iIndexOf5;
            }
            if (iIndexOf3 > iIndexOf2) {
                if (length < iIndexOf3) {
                    iIndexOf3 = length;
                }
                length = iIndexOf3;
            }
            if (iIndexOf > iIndexOf2) {
                if (length < iIndexOf) {
                    iIndexOf = length;
                }
                length = iIndexOf;
            }
            if (iIndexOf6 > iIndexOf2) {
                if (length < iIndexOf6) {
                    iIndexOf6 = length;
                }
                length = iIndexOf6;
            }
            if (length > iIndexOf2) {
                this.currentWebUrl = url.substring(iIndexOf2 + 1, length);
                return;
            } else {
                this.currentWebUrl = url.substring(iIndexOf2 + 1);
                return;
            }
        }
        if (url.contains("http://") && url.contains("?s=")) {
            this.currentWebUrl = url.substring(url.indexOf("http://"), url.indexOf("?s="));
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onTranslateButtonClick() {
        if (this.isLoadingTranslationPage) {
            return;
        }
        if (!this.webPageTranslated) {
            this.isLoadingTranslationPage = true;
            this.webView.loadUrl("https://translate.google.com/translate?u=" + this.webView.getUrl() + "&langpair=auto|" + Locale.getDefault().getLanguage() + "&complete=1&hl=auto&newwindow=1&ie=UTF-8&oe=UTF-8&prev=/language_tools");
            return;
        }
        this.isLoadingTranslationPage = true;
        this.webView.loadUrl(this.currentWebUrl);
    }

    private void loadUrl(String str) {
        this.webView.loadUrl(str);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void refreshButtonState() {
        if (ChatServiceController.getCurrentActivity() != null) {
            ChatServiceController.getCurrentActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ForumActivity.11
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        CompatibleApiUtil.getInstance().setButtonAlpha(ForumActivity.this.backButton, ForumActivity.this.webView.canGoBack());
                        CompatibleApiUtil.getInstance().setButtonAlpha(ForumActivity.this.forwardButton, ForumActivity.this.webView.canGoForward());
                        ForumActivity.this.backButton.setEnabled(ForumActivity.this.webView.canGoBack());
                        ForumActivity.this.forwardButton.setEnabled(ForumActivity.this.webView.canGoForward());
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    public void adjustHeight() {
        if (!ConfigManager.getInstance().scaleFontandUI) {
            this.adjustSizeCompleted = true;
            return;
        }
        if (this.backButton.getWidth() == 0 || this.adjustSizeCompleted) {
            return;
        }
        this.backButton.setLayoutParams(new LinearLayout.LayoutParams((int) (((double) this.backButton.getWidth()) * ConfigManager.scaleRatio), (int) (((double) this.backButton.getHeight()) * ConfigManager.scaleRatio)));
        this.forwardButton.setLayoutParams(new LinearLayout.LayoutParams((int) (((double) this.forwardButton.getWidth()) * ConfigManager.scaleRatio), (int) (((double) this.forwardButton.getHeight()) * ConfigManager.scaleRatio)));
        this.refreshButton.setLayoutParams(new LinearLayout.LayoutParams((int) (((double) this.refreshButton.getWidth()) * ConfigManager.scaleRatio), (int) (((double) this.refreshButton.getHeight()) * ConfigManager.scaleRatio)));
        ScaleUtil.adjustTextSize(this.translateButton, ConfigManager.scaleRatio);
        this.adjustSizeCompleted = true;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onCloseButtonClick() {
        if (this.isPopupWebviewShowing) {
            MyWebChromeClient myWebChromeClient = this.myWebChromeClient;
            myWebChromeClient.onCloseWindow(myWebChromeClient.popupWebView);
        }
    }

    public class MyWebChromeClient extends WebChromeClient {
        private WebView popupWebView;

        public MyWebChromeClient() {
        }

        @Override // android.webkit.WebChromeClient
        public boolean onCreateWindow(WebView webView, boolean z, boolean z2, Message message) {
            WebView webView2 = new WebView(webView.getContext());
            this.popupWebView = webView2;
            webView2.getSettings().setJavaScriptEnabled(true);
            ForumActivity.this.webView.getSettings().setMixedContentMode(1);
            this.popupWebView.setWebChromeClient(this);
            this.popupWebView.setWebViewClient(new WebViewClient());
            this.popupWebView.setLayoutParams(new LinearLayout.LayoutParams(-1, -1));
            this.popupWebView.removeJavascriptInterface("searchBoxJavaBridge_");
            this.popupWebView.removeJavascriptInterface("accessibility");
            this.popupWebView.removeJavascriptInterface("accessibilityTraversal");
            ForumActivity.this.webViewContainer.addView(this.popupWebView);
            ((WebView.WebViewTransport) message.obj).setWebView(this.popupWebView);
            message.sendToTarget();
            ForumActivity.this.isPopupWebviewShowing = true;
            ForumActivity.this.showCloseButton(true);
            return true;
        }

        @Override // android.webkit.WebChromeClient
        public void onCloseWindow(WebView webView) {
            ForumActivity.this.webViewContainer.removeView(webView);
            ForumActivity.this.isPopupWebviewShowing = false;
            ForumActivity.this.showCloseButton(false);
        }
    }
}
