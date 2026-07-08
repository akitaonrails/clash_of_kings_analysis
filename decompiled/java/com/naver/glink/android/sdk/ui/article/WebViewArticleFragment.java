package com.naver.glink.android.sdk.ui.article;

import android.app.FragmentManager;
import android.content.Context;
import android.content.DialogInterface;
import android.graphics.Bitmap;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.Message;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.webkit.WebChromeClient;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.Toast;
import androidx.swiperefreshlayout.widget.SwipeRefreshLayout;
import com.android.volley.VolleyError;
import com.naver.glink.android.sdk.Glink;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.f;
import com.naver.glink.android.sdk.api.CacheRequests;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.api.listener.RequestListener;
import com.naver.glink.android.sdk.api.request.Request;
import com.naver.glink.android.sdk.api.request.RequestHelper;
import com.naver.glink.android.sdk.api.request.Requests;
import com.naver.glink.android.sdk.c;
import com.naver.glink.android.sdk.model.Comment;
import com.naver.glink.android.sdk.ui.a;
import com.naver.glink.android.sdk.ui.article.c;
import com.naver.glink.android.sdk.ui.tabs.Tab;
import com.naver.glink.android.sdk.ui.write.d;
import com.squareup.otto.Subscribe;
import java.lang.ref.WeakReference;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/* JADX INFO: loaded from: classes5.dex */
public class WebViewArticleFragment extends com.naver.glink.android.sdk.ui.a.a {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final String f198a = "WebViewArticleFragment";
    private static final String b = "com.naver.glink.ARG_ARTICLE_ID";
    private static final long c = 100;
    private int d;
    private Responses.ArticleMetaDataResponse e;
    private WebView f;
    private SwipeRefreshLayout g;
    private View h;
    private View i;
    private com.naver.glink.android.sdk.ui.article.c j;
    private a k = new a(this);
    private FragmentManager.OnBackStackChangedListener l;
    private boolean m;

    public static WebViewArticleFragment a(int i) {
        WebViewArticleFragment webViewArticleFragment = new WebViewArticleFragment();
        Bundle bundle = new Bundle();
        bundle.putInt(b, i);
        webViewArticleFragment.setArguments(bundle);
        return webViewArticleFragment;
    }

    @Override // android.app.Fragment
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        if (getArguments() != null) {
            this.d = getArguments().getInt(b);
        }
    }

    @Override // android.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        return layoutInflater.inflate(R.layout.fragment_web_view_article, viewGroup, false);
    }

    @Override // com.naver.glink.android.sdk.ui.a.a, android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        this.m = true;
        WebView webView = (WebView) view.findViewById(R.id.web_view);
        this.f = webView;
        webView.getSettings().setJavaScriptEnabled(true);
        this.f.setWebChromeClient(new b());
        this.f.setWebViewClient(new c());
        String userAgent = RequestHelper.getUserAgent();
        if (!TextUtils.isEmpty(userAgent)) {
            this.f.getSettings().setUserAgentString(this.f.getSettings().getUserAgentString() + " " + userAgent);
        }
        this.f.setOnTouchListener(new View.OnTouchListener() { // from class: com.naver.glink.android.sdk.ui.article.WebViewArticleFragment.1

            /* JADX INFO: renamed from: a, reason: collision with root package name */
            float f199a;
            float b;

            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                if (motionEvent.getAction() == 0) {
                    this.f199a = motionEvent.getX();
                    this.b = motionEvent.getY();
                    return false;
                }
                if (motionEvent.getAction() != 1 || !WebViewArticleFragment.this.j.isVisible()) {
                    return false;
                }
                if (Math.abs(this.f199a - motionEvent.getX()) >= 5.0f && Math.abs(this.b - motionEvent.getY()) >= 5.0f) {
                    return false;
                }
                WebViewArticleFragment.this.a(true);
                return false;
            }
        });
        SwipeRefreshLayout swipeRefreshLayout = (SwipeRefreshLayout) view.findViewById(R.id.swipe_refresh_layout);
        this.g = swipeRefreshLayout;
        swipeRefreshLayout.setColorSchemeColors(com.naver.glink.android.sdk.c.e().b);
        this.g.setOnRefreshListener(new SwipeRefreshLayout.OnRefreshListener() { // from class: com.naver.glink.android.sdk.ui.article.WebViewArticleFragment.6
            @Override // androidx.swiperefreshlayout.widget.SwipeRefreshLayout.OnRefreshListener
            public void onRefresh() {
                WebViewArticleFragment.this.a(false);
                WebViewArticleFragment.this.b();
            }
        });
        View viewFindViewById = view.findViewById(R.id.back);
        this.i = viewFindViewById;
        viewFindViewById.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.article.WebViewArticleFragment.7
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                com.naver.glink.android.sdk.ui.tabs.b.d();
            }
        });
        this.h = view.findViewById(R.id.comment_write);
        com.naver.glink.android.sdk.c.e().a(this.h, R.drawable.gl_ls_btn_comment_selector);
        this.h.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.article.WebViewArticleFragment.8
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                WebViewArticleFragment webViewArticleFragment = WebViewArticleFragment.this;
                webViewArticleFragment.a(Comment.newComment(-1, webViewArticleFragment.d), false);
            }
        });
        this.j = com.naver.glink.android.sdk.ui.article.c.a();
        b();
    }

    @Override // com.naver.glink.android.sdk.ui.a.a, android.app.Fragment
    public void onResume() {
        this.f.onResume();
        this.i.setVisibility(0);
        this.h.setVisibility(0);
        final FragmentManager fragmentManager = getActivity().getFragmentManager();
        FragmentManager.OnBackStackChangedListener onBackStackChangedListener = new FragmentManager.OnBackStackChangedListener() { // from class: com.naver.glink.android.sdk.ui.article.WebViewArticleFragment.9
            @Override // android.app.FragmentManager.OnBackStackChangedListener
            public void onBackStackChanged() {
                boolean z;
                int i = 0;
                while (true) {
                    if (i >= fragmentManager.getBackStackEntryCount()) {
                        z = false;
                        break;
                    } else {
                        if (TextUtils.equals(fragmentManager.getBackStackEntryAt(i).getName(), com.naver.glink.android.sdk.ui.article.c.f257a)) {
                            z = true;
                            break;
                        }
                        i++;
                    }
                }
                WebViewArticleFragment.this.i.setVisibility(z ? 8 : 0);
                WebViewArticleFragment.this.h.setVisibility(z ? 8 : 0);
            }
        };
        this.l = onBackStackChangedListener;
        fragmentManager.addOnBackStackChangedListener(onBackStackChangedListener);
        super.onResume();
    }

    @Override // com.naver.glink.android.sdk.ui.a.a, android.app.Fragment
    public void onPause() {
        super.onPause();
        a(false);
        com.naver.glink.android.sdk.c.k(getActivity());
        getActivity().getFragmentManager().removeOnBackStackChangedListener(this.l);
        this.f.onPause();
    }

    @Override // android.app.Fragment
    public void onDestroy() {
        WebView webView = this.f;
        if (webView != null) {
            webView.destroy();
        }
        super.onDestroy();
    }

    @Override // com.naver.glink.android.sdk.ui.a.a, com.naver.glink.android.sdk.ui.a.e
    public void b() {
        if (!f.a(getActivity())) {
            b(R.string.network_error);
        } else if (com.naver.glink.android.sdk.login.a.b(getActivity())) {
            com.naver.glink.android.sdk.login.a.a(getActivity(), LoggedInListener.a(this));
        } else {
            Request<Response> requestA = a();
            this.f.loadUrl(requestA.getUrl(), requestA.getHeaders());
        }
    }

    private Request<Response> a() {
        return Requests.articleRequest(this.d, com.naver.glink.android.sdk.c.c());
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(final Comment comment, boolean z) {
        if (z) {
            this.k.removeMessages(1);
            a aVar = this.k;
            aVar.sendMessageDelayed(Message.obtain(aVar, 1, comment), c);
        } else if (!com.naver.glink.android.sdk.login.a.a((Context) getActivity())) {
            com.naver.glink.android.sdk.login.a.b(getActivity(), LoggedInListener.a(this, comment)).a(getResources().getString(R.string.require_login_message), null).a();
        } else {
            b(new Runnable() { // from class: com.naver.glink.android.sdk.ui.article.WebViewArticleFragment.10
                @Override // java.lang.Runnable
                public void run() {
                    if (!comment.isNewComment() || WebViewArticleFragment.this.e.commentWritable) {
                        WebViewArticleFragment.this.j.a(WebViewArticleFragment.this.getActivity(), comment, -1);
                    } else {
                        com.naver.glink.android.sdk.ui.a.a(WebViewArticleFragment.this.getFragmentManager(), WebViewArticleFragment.this.getString(R.string.comment_write_permission_error));
                    }
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void b(final Runnable runnable) {
        Responses.ArticleMetaDataResponse articleMetaDataResponse = this.e;
        if (articleMetaDataResponse == null) {
            Requests.articleMetaDataRequest(this.d).execute(getActivity(), new RequestListener<Responses.ArticleMetaDataResponse>(true) { // from class: com.naver.glink.android.sdk.ui.article.WebViewArticleFragment.11
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onSuccess(Responses.ArticleMetaDataResponse articleMetaDataResponse2) {
                    WebViewArticleFragment.this.e = articleMetaDataResponse2;
                    WebViewArticleFragment.this.b(runnable);
                }

                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onFailure(Responses.ArticleMetaDataResponse articleMetaDataResponse2, VolleyError volleyError) {
                    if (articleMetaDataResponse2 != null && articleMetaDataResponse2.hasErrorMessage()) {
                        com.naver.glink.android.sdk.ui.a.a(WebViewArticleFragment.this.getActivity().getFragmentManager(), articleMetaDataResponse2.getError().errorMessage);
                    } else {
                        Toast.makeText(WebViewArticleFragment.this.getActivity(), WebViewArticleFragment.this.getActivity().getString(R.string.retry_after_a_while_message), 0).show();
                    }
                }
            });
        } else if (!articleMetaDataResponse.isCafeMember) {
            com.naver.glink.android.sdk.ui.a.a(getActivity().getFragmentManager(), getActivity().getString(R.string.require_join_message), new a.AbstractDialogInterfaceOnClickListenerC0079a() { // from class: com.naver.glink.android.sdk.ui.article.WebViewArticleFragment.12
                @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a
                public void a(DialogInterface dialogInterface, int i) {
                    com.naver.glink.android.sdk.ui.tabs.b.a(Tab.Type.PROFILE);
                }
            });
        } else if (runnable != null) {
            runnable.run();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(boolean z) {
        if (z) {
            this.k.removeMessages(1);
            a aVar = this.k;
            aVar.sendMessageDelayed(Message.obtain(aVar, 1), c);
            return;
        }
        this.j.b();
    }

    @Subscribe
    public void a(c.b bVar) {
        if (bVar.b.success) {
            if (bVar.f266a.id == -1) {
                this.f.loadUrl(String.format("javascript:addComment(%s)", bVar.b.returnValue));
            } else {
                this.f.loadUrl(String.format("javascript:modifyComment(%s)", bVar.b.returnValue));
            }
        }
    }

    @Subscribe
    public void a(c.a aVar) {
        a(false);
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    /* JADX WARN: Removed duplicated region for block: B:12:0x0030  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void a(final android.net.Uri r8) {
        /*
            Method dump skipped, instruction units count: 538
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.naver.glink.android.sdk.ui.article.WebViewArticleFragment.a(android.net.Uri):void");
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void h() {
        if (!com.naver.glink.android.sdk.login.a.a((Context) getActivity())) {
            com.naver.glink.android.sdk.login.a.b(getActivity(), LoggedInListener.b(this)).a(getString(R.string.require_login_message), null).a();
        } else {
            b(new Runnable() { // from class: com.naver.glink.android.sdk.ui.article.WebViewArticleFragment.2
                @Override // java.lang.Runnable
                public void run() {
                    Requests.articleLikesRequest(WebViewArticleFragment.this.d).execute(WebViewArticleFragment.this.getActivity(), new RequestListener<Responses.ArticleLikesResponse>(true) { // from class: com.naver.glink.android.sdk.ui.article.WebViewArticleFragment.2.1
                        @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                        /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                        public void onSuccess(Responses.ArticleLikesResponse articleLikesResponse) {
                            if (articleLikesResponse.success) {
                                WebViewArticleFragment.this.f.loadUrl(String.format("javascript:likeIt(%s)", articleLikesResponse.returnValue));
                            }
                        }

                        @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                        /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                        public void onFailure(Responses.ArticleLikesResponse articleLikesResponse, VolleyError volleyError) {
                            if (articleLikesResponse == null || !articleLikesResponse.hasErrorMessage()) {
                                return;
                            }
                            com.naver.glink.android.sdk.ui.a.a(WebViewArticleFragment.this.getFragmentManager(), articleLikesResponse.getError().errorMessage);
                        }
                    });
                }
            });
        }
    }

    private void c(int i) {
        Requests.commentsRequest(this.d, i).execute(getActivity(), new RequestListener<Responses.CommentsResponse>() { // from class: com.naver.glink.android.sdk.ui.article.WebViewArticleFragment.3
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(Responses.CommentsResponse commentsResponse) {
                if (commentsResponse.success) {
                    WebViewArticleFragment.this.f.loadUrl(String.format("javascript:listComments(%s)", commentsResponse.returnValue));
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(Comment comment) {
        Requests.deleteCommentRequest(comment).execute(getActivity(), new RequestListener<Responses.CommentDeleteResponse>(true) { // from class: com.naver.glink.android.sdk.ui.article.WebViewArticleFragment.4
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(Responses.CommentDeleteResponse commentDeleteResponse) {
                if (commentDeleteResponse.success) {
                    WebViewArticleFragment.this.f.loadUrl(String.format("javascript:removeComment(%s)", commentDeleteResponse.returnValue));
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(String str, boolean z) {
        if (!com.naver.glink.android.sdk.login.a.a((Context) getActivity())) {
            com.naver.glink.android.sdk.login.a.b(getActivity(), LoggedInListener.a(this, str, z)).a(getString(R.string.require_login_message), null).a();
        } else {
            com.naver.glink.android.sdk.ui.tabs.b.a(str, z);
        }
    }

    @Subscribe
    public void a(d.a aVar) {
        b();
    }

    private static class LoggedInListener implements Glink.OnLoggedInListener {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        private final After f213a;
        private final WeakReference<WebViewArticleFragment> b;
        private final Comment c;
        private final String d;
        private final boolean e;

        enum After {
            RELOAD_ARTICLE,
            RETRY_COMMENT,
            LIKE_IT,
            GO_PROFILE
        }

        LoggedInListener(After after, WebViewArticleFragment webViewArticleFragment, Comment comment) {
            this.f213a = after;
            this.b = new WeakReference<>(webViewArticleFragment);
            this.c = comment;
            this.d = null;
            this.e = false;
        }

        LoggedInListener(After after, WebViewArticleFragment webViewArticleFragment, String str, boolean z) {
            this.f213a = after;
            this.b = new WeakReference<>(webViewArticleFragment);
            this.c = null;
            this.d = str;
            this.e = z;
        }

        static LoggedInListener a(WebViewArticleFragment webViewArticleFragment) {
            return new LoggedInListener(After.RELOAD_ARTICLE, webViewArticleFragment, null);
        }

        static LoggedInListener a(WebViewArticleFragment webViewArticleFragment, Comment comment) {
            return new LoggedInListener(After.RETRY_COMMENT, webViewArticleFragment, comment);
        }

        static LoggedInListener b(WebViewArticleFragment webViewArticleFragment) {
            return new LoggedInListener(After.LIKE_IT, webViewArticleFragment, null);
        }

        static LoggedInListener a(WebViewArticleFragment webViewArticleFragment, String str, boolean z) {
            return new LoggedInListener(After.GO_PROFILE, webViewArticleFragment, str, z);
        }

        @Override // com.naver.glink.android.sdk.Glink.OnLoggedInListener
        public void onLoggedIn(boolean z) {
            WebViewArticleFragment webViewArticleFragment;
            if (!z || (webViewArticleFragment = this.b.get()) == null || webViewArticleFragment.getActivity() == null) {
                return;
            }
            int i = AnonymousClass5.f208a[this.f213a.ordinal()];
            if (i == 1) {
                webViewArticleFragment.b();
                return;
            }
            if (i == 2) {
                webViewArticleFragment.b();
                webViewArticleFragment.a(this.c, false);
            } else if (i == 3) {
                webViewArticleFragment.h();
            } else {
                if (i != 4) {
                    return;
                }
                webViewArticleFragment.a(this.d, this.e);
            }
        }
    }

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.article.WebViewArticleFragment$5, reason: invalid class name */
    static /* synthetic */ class AnonymousClass5 {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        static final /* synthetic */ int[] f208a;

        static {
            int[] iArr = new int[LoggedInListener.After.values().length];
            f208a = iArr;
            try {
                iArr[LoggedInListener.After.RELOAD_ARTICLE.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                f208a[LoggedInListener.After.RETRY_COMMENT.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
            try {
                f208a[LoggedInListener.After.LIKE_IT.ordinal()] = 3;
            } catch (NoSuchFieldError unused3) {
            }
            try {
                f208a[LoggedInListener.After.GO_PROFILE.ordinal()] = 4;
            } catch (NoSuchFieldError unused4) {
            }
        }
    }

    private static class a extends Handler {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        public static final int f214a = 1;
        private final WeakReference<WebViewArticleFragment> b;

        a(WebViewArticleFragment webViewArticleFragment) {
            this.b = new WeakReference<>(webViewArticleFragment);
        }

        @Override // android.os.Handler
        public void handleMessage(Message message) {
            WebViewArticleFragment webViewArticleFragment;
            if (message.what == 1 && (webViewArticleFragment = this.b.get()) != null) {
                Comment comment = (Comment) message.obj;
                if (comment == null) {
                    webViewArticleFragment.a(false);
                } else {
                    webViewArticleFragment.a(comment, false);
                }
            }
        }
    }

    private class b extends WebChromeClient {
        private View b;

        private b() {
        }

        @Override // android.webkit.WebChromeClient
        public void onProgressChanged(WebView webView, int i) {
            super.onProgressChanged(webView, i);
            if (i > 50) {
                com.naver.glink.android.sdk.ui.tabs.b.j();
                WebViewArticleFragment.this.m = false;
            }
        }

        @Override // android.webkit.WebChromeClient
        public boolean onCreateWindow(WebView webView, boolean z, boolean z2, Message message) {
            ((WebView.WebViewTransport) message.obj).setWebView(new WebView(webView.getContext()));
            message.sendToTarget();
            return true;
        }

        @Override // android.webkit.WebChromeClient
        public void onShowCustomView(View view, WebChromeClient.CustomViewCallback customViewCallback) {
            WebViewArticleFragment.this.a(false);
            com.naver.glink.android.sdk.c.a(WebViewArticleFragment.this.getActivity(), view, customViewCallback);
        }

        @Override // android.webkit.WebChromeClient
        public void onHideCustomView() {
            com.naver.glink.android.sdk.c.k(WebViewArticleFragment.this.getActivity());
        }

        @Override // android.webkit.WebChromeClient
        public View getVideoLoadingProgressView() {
            if (this.b == null) {
                this.b = LayoutInflater.from(WebViewArticleFragment.this.getActivity()).inflate(R.layout.video_loading_progress, (ViewGroup) null);
            }
            return this.b;
        }
    }

    private class c extends WebViewClient {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        static final String f216a = "\"error_code\":\"024\"";
        int b;
        int c;

        private c() {
            this.b = 0;
            this.c = 0;
        }

        @Override // android.webkit.WebViewClient
        public void onPageStarted(WebView webView, String str, Bitmap bitmap) {
            super.onPageStarted(webView, str, bitmap);
            this.b = 0;
            if (WebViewArticleFragment.this.m) {
                com.naver.glink.android.sdk.ui.tabs.b.i();
            }
        }

        int a(String str) {
            Responses.CafeResponse cafeResponse = CacheRequests.getCafeResponse();
            if (cafeResponse == null) {
                return -1;
            }
            Matcher matcher = Pattern.compile("http://(m.)?cafe.naver.com/" + cafeResponse.cafeUrl + "/(\\d+)").matcher(str);
            if (!matcher.find() || matcher.groupCount() < 2) {
                return -1;
            }
            return Integer.parseInt(matcher.group(2));
        }

        @Override // android.webkit.WebViewClient
        public boolean shouldOverrideUrlLoading(WebView webView, String str) {
            if (str == null) {
                return false;
            }
            if (str.startsWith("glink://")) {
                WebViewArticleFragment.this.a(Uri.parse(str));
                return true;
            }
            if (str.startsWith("http://")) {
                int iA = a(str);
                if (iA == -1) {
                    com.naver.glink.android.sdk.a.c.b(WebViewArticleFragment.this.getActivity(), str);
                } else {
                    com.naver.glink.android.sdk.ui.tabs.b.b(iA);
                }
                return true;
            }
            if (str.startsWith("https://")) {
                com.naver.glink.android.sdk.a.c.b(WebViewArticleFragment.this.getActivity(), str);
                return true;
            }
            if (!str.startsWith("intent://")) {
                return false;
            }
            com.naver.glink.android.sdk.a.c.b(WebViewArticleFragment.this.getActivity(), str);
            return true;
        }

        @Override // android.webkit.WebViewClient
        public void onReceivedError(WebView webView, int i, String str, String str2) {
            super.onReceivedError(webView, i, str, str2);
            this.b = i;
        }

        @Override // android.webkit.WebViewClient
        public void onPageFinished(WebView webView, String str) {
            super.onPageFinished(webView, str);
            com.naver.glink.android.sdk.ui.tabs.b.j();
            WebViewArticleFragment.this.m = false;
            if (this.b == 0) {
                WebViewArticleFragment.this.c();
                WebViewArticleFragment.this.f.setFindListener(new WebView.FindListener() { // from class: com.naver.glink.android.sdk.ui.article.WebViewArticleFragment.c.1
                    @Override // android.webkit.WebView.FindListener
                    public void onFindResultReceived(int i, int i2, boolean z) {
                        if (i2 > 0) {
                            if (c.this.c == 0) {
                                com.naver.glink.android.sdk.login.a.a(WebViewArticleFragment.this.getActivity(), LoggedInListener.a(WebViewArticleFragment.this));
                                c.this.c++;
                            }
                        } else {
                            c.this.c = 0;
                        }
                        WebViewArticleFragment.this.f.setFindListener(null);
                    }
                });
                webView.findAllAsync(f216a);
            } else {
                WebViewArticleFragment.this.b(R.string.network_error);
            }
            WebViewArticleFragment.this.g.setRefreshing(false);
        }
    }
}
