package com.elex.chatservice.view;

import android.R;
import android.accounts.Account;
import android.accounts.AccountManager;
import android.content.Context;
import android.graphics.Bitmap;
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
import android.widget.FrameLayout;
import android.widget.ImageButton;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.RelativeLayout;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.util.CompatibleApiUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.MathUtil;
import com.elex.chatservice.util.ResUtil;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.view.actionbar.ActionBarFragment;
import java.util.Locale;
import java.util.regex.Pattern;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ForumFragment extends ActionBarFragment {
    public static final int WEBVIEW_TYPE_FORFUM = 0;
    public static final int WEBVIEW_TYPE_SHARE = 2;
    public static final int WEBVIEW_TYPE_TRANSLATION_OPTIMIZATION = 1;
    public static String gmailAccount = "";
    private static final String homePage = "f.elex.com/forums/1-Clash-of-Kings";
    private static final String homePageHttp = "http://f.elex.com/forums/1-Clash-of-Kings";
    private static Bundle instanceState = null;
    public static boolean isFirstLogin = true;
    private static int lastScrollX = -1;
    private static int lastScrollY = -1;
    public static String targetUrl;
    public static int webViewType;
    private ImageButton backButton;
    private RelativeLayout bottomButtonBar;
    private Button closeButton;
    private String currentWebUrl;
    private ImageButton forwardButton;
    private MyWebChromeClient myWebChromeClient;
    private LinearLayout navButtonLinearLayout;
    private ProgressBar progressBar;
    private ImageButton refreshButton;
    private Button translateButton;
    private WebView webView;
    private RelativeLayout webViewContainer;
    private int webLoadingProgress = 0;
    private boolean webPageTranslated = false;
    private boolean isLoadingTranslationPage = true;
    private String loginUrl = "";
    private boolean isPopupWebviewShowing = false;
    private boolean needToRecoverLastPosition = false;

    @Override // androidx.fragment.app.Fragment
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        ((ForumActivity) getActivity()).fragment = this;
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment
    public void saveState() {
        lastScrollX = this.webView.getScrollX();
        lastScrollY = this.webView.getScrollY();
        Bundle bundle = new Bundle();
        instanceState = bundle;
        this.webView.saveState(bundle);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void checkGlobalLayoutChange() {
        int iComputeUsableHeight = computeUsableHeight();
        if (this.usableHeight == -1 && iComputeUsableHeight > 0) {
            this.usableHeight = iComputeUsableHeight;
        } else if (this.usableHeight - iComputeUsableHeight > 200) {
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
        this.navButtonLinearLayout.setVisibility(z ? 8 : 0);
        this.translateButton.setVisibility(z ? 8 : 0);
        this.closeButton.setVisibility(z ? 0 : 8);
    }

    @Override // androidx.fragment.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        this.activity = (ForumActivity) getActivity();
        return layoutInflater.inflate(ResUtil.getId(this, "layout", "cs__forum_fragment"), viewGroup, false);
    }

    private void generateWebviewUrl() {
        int i = webViewType;
        if (i != 0) {
            if (i != 1) {
                if (i == 2) {
                    this.loginUrl = targetUrl;
                    return;
                }
                return;
            } else if (ChatServiceController.getInstance().isInDummyHost()) {
                this.loginUrl = "http://184.173.82.76/translate/add?sign=f33b1689f9a6532115c201aed977b450&uid=1381424418000001&userLang=en&fromLang=zh-Hans";
                return;
            } else {
                this.loginUrl = targetUrl;
                return;
            }
        }
        getGmailAccount(this.activity);
        String strMd5 = MathUtil.md5(UserManager.getInstance().getCurrentUser().uid + "accesstoken");
        if (!UserManager.getInstance().getCurrentUser().userName.equals("") && !UserManager.getInstance().getCurrentUser().uid.equals("")) {
            this.loginUrl = "http://f.elex.com/game_login.php?username=" + UserManager.getInstance().getCurrentUser().userName + "&userid=" + UserManager.getInstance().getCurrentUser().uid + "&useremail=" + gmailAccount + "&accesstoken=" + strMd5 + "&lang=" + ConfigManager.getInstance().gameLang;
            return;
        }
        if (ChatServiceController.getInstance().isInDummyHost()) {
            this.loginUrl = "http://f.elex.com/game_login.php?username=ceshi&userid=222&useremail=test@qq.com&accesstoken=b9656cbedd14b59e139bdb14379312f2&lang=" + ConfigManager.getInstance().gameLang;
        } else {
            this.loginUrl = "http://f.elex.com/game_login.php?lang=" + ConfigManager.getInstance().gameLang;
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
                    gmailAccount = str;
                    return;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            gmailAccount = "";
        }
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment, androidx.fragment.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        generateWebviewUrl();
        super.onViewCreated(view, bundle);
        this.bottomButtonBar = (RelativeLayout) view.findViewById(ResUtil.getId(this.activity, "id", "bottomButtonBar"));
        this.navButtonLinearLayout = (LinearLayout) view.findViewById(ResUtil.getId(this.activity, "id", "cs__NavButtonLinearLayout"));
        int i = webViewType;
        if (i == 0) {
            getTitleLabel().setText(LanguageManager.getLangByKey(LanguageKeys.TITLE_FORUM));
        } else if (i == 1) {
            getTitleLabel().setText(LanguageManager.getLangByKey(LanguageKeys.TITLE_TRANSLATION_OPTIMIZATION));
        } else if (i == 2) {
            getTitleLabel().setText(LanguageManager.getLangByKey(LanguageKeys.MAIL_TABNAME_FIGHT));
        }
        this.webViewContainer = (RelativeLayout) view.findViewById(ResUtil.getId(this.activity, "id", "messagesListLayout"));
        this.webView = (WebView) view.findViewById(ResUtil.getId(this.activity, "id", "cs__webView"));
        MyWebChromeClient myWebChromeClient = new MyWebChromeClient();
        this.myWebChromeClient = myWebChromeClient;
        this.webView.setWebChromeClient(myWebChromeClient);
        this.webView.getSettings().setJavaScriptEnabled(true);
        this.webView.getSettings().setSupportMultipleWindows(true);
        this.webView.getSettings().setJavaScriptCanOpenWindowsAutomatically(true);
        this.webView.setScrollBarStyle(33554432);
        this.webView.getSettings().setMixedContentMode(1);
        this.webView.setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.chatservice.view.ForumFragment.1
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                if (motionEvent.getAction() != 1 || view2.hasFocus()) {
                    return false;
                }
                view2.requestFocus();
                return false;
            }
        });
        this.backButton = (ImageButton) view.findViewById(ResUtil.getId(this.activity, "id", "cs__backButton"));
        this.forwardButton = (ImageButton) view.findViewById(ResUtil.getId(this.activity, "id", "cs__forwardButton"));
        this.refreshButton = (ImageButton) view.findViewById(ResUtil.getId(this.activity, "id", "cs__refreshButton"));
        this.translateButton = (Button) view.findViewById(ResUtil.getId(this.activity, "id", "cs__translateButton"));
        this.closeButton = (Button) view.findViewById(ResUtil.getId(this.activity, "id", "cs__closeButton"));
        this.translateButton.setText(LanguageManager.getLangByKey(LanguageKeys.MENU_TRANSLATE));
        this.backButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ForumFragment.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ForumFragment.this.webView.goBack();
            }
        });
        this.forwardButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ForumFragment.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ForumFragment.this.webView.goForward();
            }
        });
        this.refreshButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ForumFragment.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ForumFragment.this.webView.reload();
            }
        });
        this.translateButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ForumFragment.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ForumFragment.this.onTranslateButtonClick();
            }
        });
        this.closeButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ForumFragment.6
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ForumFragment.this.onCloseButtonClick();
            }
        });
        showCloseButton(false);
        refreshButtonState();
        ProgressBar progressBar = (ProgressBar) view.findViewById(ResUtil.getId(this.activity, "id", "progressBar"));
        this.progressBar = progressBar;
        progressBar.setVisibility(8);
        this.webView.setWebViewClient(new WebViewClient() { // from class: com.elex.chatservice.view.ForumFragment.7
            @Override // android.webkit.WebViewClient
            public void onPageFinished(WebView webView, String str) {
            }

            @Override // android.webkit.WebViewClient
            public boolean shouldOverrideUrlLoading(WebView webView, String str) {
                return false;
            }

            @Override // android.webkit.WebViewClient
            public void onPageStarted(WebView webView, String str, Bitmap bitmap) {
                ForumFragment.this.handlePageStarted();
            }
        });
        ConfigManager.calcScale(this.activity);
        ((FrameLayout) this.activity.findViewById(R.id.content)).getChildAt(0).getViewTreeObserver().addOnGlobalLayoutListener(new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.ForumFragment.8
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                ForumFragment.this.checkGlobalLayoutChange();
                ForumFragment.this.adjustHeight();
            }
        });
        loadFirstPage();
    }

    private void loadFirstPage() {
        boolean z;
        if (isFirstLogin) {
            isFirstLogin = false;
            z = false;
        } else {
            z = true;
        }
        Bundle bundle = instanceState;
        if (bundle != null) {
            this.webView.restoreState(bundle);
            this.needToRecoverLastPosition = true;
        }
        if (!z) {
            int i = webViewType;
            if (i == 0) {
                if (StringUtils.isNotEmpty(targetUrl)) {
                    loadUrl(this.loginUrl + "&userurl=" + targetUrl);
                } else {
                    loadUrl(this.loginUrl + "&userurl=f.elex.com/forums/1-Clash-of-Kings");
                }
                targetUrl = "";
            } else if (i == 1 || i == 2) {
                loadUrl(this.loginUrl);
            }
            this.needToRecoverLastPosition = false;
            return;
        }
        int i2 = webViewType;
        if (i2 != 0) {
            if (i2 == 1) {
                loadUrl(this.loginUrl);
            }
        } else {
            if (StringUtils.isNotEmpty(targetUrl)) {
                loadUrl(targetUrl);
                this.needToRecoverLastPosition = false;
            } else if (instanceState == null) {
                loadUrl(homePageHttp);
            }
            targetUrl = "";
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Type inference failed for: r0v1, types: [com.elex.chatservice.view.ForumFragment$9] */
    public void handlePageStarted() {
        refreshButtonState();
        this.webLoadingProgress = 5;
        new Thread() { // from class: com.elex.chatservice.view.ForumFragment.9
            @Override // java.lang.Thread, java.lang.Runnable
            public void run() {
                while (ForumFragment.this.webLoadingProgress < 100) {
                    try {
                        if (ForumFragment.this.activity == null) {
                            ForumFragment.this.webLoadingProgress = 100;
                        } else {
                            ForumFragment.this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ForumFragment.9.1
                                @Override // java.lang.Runnable
                                public void run() {
                                    try {
                                        ForumFragment.this.webLoadingProgress = ForumFragment.this.webView.getProgress();
                                        ForumFragment.this.progressBar.setMax(100);
                                        ForumFragment.this.progressBar.setIndeterminate(false);
                                        ForumFragment.this.progressBar.setVisibility(0);
                                        if (ForumFragment.this.webLoadingProgress > 5) {
                                            ForumFragment.this.progressBar.setProgress(ForumFragment.this.webLoadingProgress);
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
                ForumFragment.this.onLoadingFinished();
            }
        }.start();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onLoadingFinished() {
        if (this.activity == null) {
            return;
        }
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ForumFragment.10
            @Override // java.lang.Runnable
            public void run() {
                ForumFragment.this.progressBar.setVisibility(8);
                if (ForumFragment.this.isLoadingTranslationPage) {
                    ForumFragment.this.isLoadingTranslationPage = false;
                }
                ForumFragment.this.refreshButtonState();
                if (ForumFragment.this.needToRecoverLastPosition) {
                    ForumFragment.this.needToRecoverLastPosition = false;
                    if (ForumFragment.lastScrollX != -1 && ForumFragment.lastScrollY != -1) {
                        ForumFragment.this.webView.scrollTo(ForumFragment.lastScrollX, ForumFragment.lastScrollY);
                    }
                    int unused = ForumFragment.lastScrollX = -1;
                    int unused2 = ForumFragment.lastScrollY = -1;
                }
                ForumFragment.this.calcCurrentWebUrl();
                if (ForumFragment.this.webView.getUrl().contains("translate.google")) {
                    ForumFragment.this.webPageTranslated = true;
                    ForumFragment.this.translateButton.setText(LanguageManager.getLangByKey(LanguageKeys.MENU_ORIGINALLAN));
                } else {
                    ForumFragment.this.webPageTranslated = false;
                    ForumFragment.this.translateButton.setText(LanguageManager.getLangByKey(LanguageKeys.MENU_TRANSLATE));
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void calcCurrentWebUrl() {
        String url = this.webView.getUrl();
        if (url.contains("=http:") && !url.contains("=http://translate.google")) {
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
            this.webView.loadUrl("http://translate.google.com/translate?u=" + this.webView.getUrl() + "&langpair=auto|" + Locale.getDefault().getLanguage() + "&complete=1&hl=auto&newwindow=1&ie=UTF-8&oe=UTF-8&prev=/language_tools");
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
        if (this.activity == null) {
            return;
        }
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ForumFragment.11
            @Override // java.lang.Runnable
            public void run() {
                try {
                    CompatibleApiUtil.getInstance().setButtonAlpha(ForumFragment.this.backButton, ForumFragment.this.webView.canGoBack());
                    CompatibleApiUtil.getInstance().setButtonAlpha(ForumFragment.this.forwardButton, ForumFragment.this.webView.canGoForward());
                    ForumFragment.this.backButton.setEnabled(ForumFragment.this.webView.canGoBack());
                    ForumFragment.this.forwardButton.setEnabled(ForumFragment.this.webView.canGoForward());
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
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
            ForumFragment.this.webView.getSettings().setMixedContentMode(1);
            this.popupWebView.setWebChromeClient(this);
            this.popupWebView.setWebViewClient(new WebViewClient());
            this.popupWebView.setLayoutParams(new LinearLayout.LayoutParams(-1, -1));
            ForumFragment.this.webViewContainer.addView(this.popupWebView);
            ((WebView.WebViewTransport) message.obj).setWebView(this.popupWebView);
            message.sendToTarget();
            ForumFragment.this.isPopupWebviewShowing = true;
            ForumFragment.this.showCloseButton(true);
            return true;
        }

        @Override // android.webkit.WebChromeClient
        public void onCloseWindow(WebView webView) {
            ForumFragment.this.webViewContainer.removeView(webView);
            ForumFragment.this.isPopupWebviewShowing = false;
            ForumFragment.this.showCloseButton(false);
        }
    }
}
