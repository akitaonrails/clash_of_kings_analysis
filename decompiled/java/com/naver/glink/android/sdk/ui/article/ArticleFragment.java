package com.naver.glink.android.sdk.ui.article;

import android.app.Fragment;
import android.app.FragmentManager;
import android.content.DialogInterface;
import android.os.Bundle;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.widget.AbsListView;
import android.widget.ImageView;
import android.widget.Toast;
import androidx.core.content.ContextCompat;
import androidx.swiperefreshlayout.widget.SwipeRefreshLayout;
import com.android.volley.VolleyError;
import com.google.gson.GsonBuilder;
import com.naver.glink.android.sdk.Glink;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.api.CacheRequests;
import com.naver.glink.android.sdk.api.GResponses;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.api.listener.RequestListener;
import com.naver.glink.android.sdk.api.request.CommentRequests;
import com.naver.glink.android.sdk.api.request.GRequests;
import com.naver.glink.android.sdk.api.request.LikeRequests;
import com.naver.glink.android.sdk.api.request.Request;
import com.naver.glink.android.sdk.c;
import com.naver.glink.android.sdk.model.BaseModel;
import com.naver.glink.android.sdk.model.Comment;
import com.naver.glink.android.sdk.ui.ItemsDialogFragment;
import com.naver.glink.android.sdk.ui.a;
import com.naver.glink.android.sdk.ui.article.a.d;
import com.naver.glink.android.sdk.ui.article.c;
import com.naver.glink.android.sdk.ui.write.d;
import com.squareup.otto.Subscribe;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.lang.ref.WeakReference;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

/* JADX INFO: loaded from: classes5.dex */
public class ArticleFragment extends com.naver.glink.android.sdk.ui.a.c {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final String f176a = "com.naver.glink.ARG_ARTICLE_ID";
    private static final String b = "com.naver.glink.ARG_IS_LIKEABLE";
    private static final String c = "com.naver.glink.ARG_IS_COMMENT_WRITABLE";
    private static final String d = "com.naver.glink.ARG_COMMENT_AUTH_DESC";
    private static final String e = "com.naver.glink.ARG_CAFE_MEMBER_LEVEL";
    private static final String f = "com.naver.glink.ARG_PARENT_COMMENT_JSON";
    private static final String g = "com.naver.glink.ARG_SHOW_COMMENT_EDIT";
    private int h;
    private GResponses.ArticleResponse i;
    private boolean j;
    private boolean k;
    private String l;
    private int m;
    private boolean n;
    private CommentRequests.CommentsResponse.CommonComment o;
    private Request<CommentRequests.CommentsResponse> p;
    private com.naver.glink.android.sdk.ui.article.a q;
    private SwipeRefreshLayout r;
    private View s;
    private View t;
    private c u;
    private FragmentManager.OnBackStackChangedListener v;
    private List<CommentRequests.CommentsResponse.CommonComment> w;

    public static ArticleFragment a(int i) {
        return a(i, (GResponses.ArticleResponse) null, (CommentRequests.CommentsResponse.CommonComment) null, false);
    }

    public static ArticleFragment a(int i, GResponses.ArticleResponse articleResponse, CommentRequests.CommentsResponse.CommonComment commonComment, boolean z) {
        ArticleFragment articleFragment = new ArticleFragment();
        Bundle bundle = new Bundle();
        bundle.putInt(f176a, i);
        if (articleResponse != null) {
            bundle.putBoolean(b, articleResponse.isLikeable);
            bundle.putBoolean(c, articleResponse.isCommentWritable);
            bundle.putString(d, articleResponse.commentAuthDesc);
            bundle.putInt(e, articleResponse.cafeMemberLevel);
        }
        if (commonComment != null) {
            bundle.putString(f, commonComment.toJsonString());
        }
        bundle.putBoolean(g, z);
        articleFragment.setArguments(bundle);
        return articleFragment;
    }

    public static void a(ImageView imageView, int i) {
        if (i == 99) {
            imageView.setImageResource(R.drawable.gl_ls_icon_staff_small);
            imageView.setVisibility(0);
        } else if (i == 999) {
            imageView.setImageResource(R.drawable.gl_ls_icon_master_small);
            imageView.setVisibility(0);
        } else {
            imageView.setVisibility(8);
        }
    }

    @Override // android.app.Fragment
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        Bundle arguments = getArguments();
        if (arguments != null) {
            this.h = arguments.getInt(f176a);
            String string = arguments.getString(f);
            if (string != null) {
                this.o = (CommentRequests.CommentsResponse.CommonComment) new GsonBuilder().create().fromJson(string, CommentRequests.CommentsResponse.CommonComment.class);
            }
            this.j = arguments.getBoolean(b, false);
            this.k = arguments.getBoolean(c, false);
            this.l = arguments.getString(d, "");
            this.m = arguments.getInt(e, -1);
            this.n = arguments.getBoolean(g, false);
        }
    }

    @Override // android.app.ListFragment, android.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        return layoutInflater.inflate(R.layout.fragment_article, viewGroup, false);
    }

    @Override // com.naver.glink.android.sdk.ui.a.c, android.app.ListFragment, android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        view.setBackgroundColor(ContextCompat.getColor(getActivity(), m() ? R.color.white1 : R.color.white2));
        com.naver.glink.android.sdk.ui.article.a aVar = new com.naver.glink.android.sdk.ui.article.a(getActivity(), this, m());
        this.q = aVar;
        setListAdapter(aVar);
        getListView().setOnTouchListener(new View.OnTouchListener() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.1
            private float b;
            private float c;

            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                if (motionEvent.getAction() == 0) {
                    this.b = motionEvent.getX();
                    this.c = motionEvent.getY();
                    return false;
                }
                if (motionEvent.getAction() != 1) {
                    return false;
                }
                if (Math.abs(this.b - motionEvent.getX()) >= 5.0f && Math.abs(this.c - motionEvent.getY()) >= 5.0f) {
                    return false;
                }
                ArticleFragment.this.c();
                return false;
            }
        });
        getListView().setRecyclerListener(new AbsListView.RecyclerListener() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.9
            @Override // android.widget.AbsListView.RecyclerListener
            public void onMovedToScrapHeap(View view2) {
                if (view2 == null || !(view2.getTag() instanceof d)) {
                    return;
                }
                ((d) view2.getTag()).a();
            }
        });
        SwipeRefreshLayout swipeRefreshLayout = (SwipeRefreshLayout) view.findViewById(R.id.swipe_refresh_layout);
        this.r = swipeRefreshLayout;
        swipeRefreshLayout.setColorSchemeColors(com.naver.glink.android.sdk.c.e().b);
        this.r.setOnRefreshListener(new SwipeRefreshLayout.OnRefreshListener() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.10
            @Override // androidx.swiperefreshlayout.widget.SwipeRefreshLayout.OnRefreshListener
            public void onRefresh() {
                ArticleFragment.this.c();
                ArticleFragment.this.b();
            }
        });
        View viewFindViewById = view.findViewById(R.id.back);
        this.s = viewFindViewById;
        viewFindViewById.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.11
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                com.naver.glink.android.sdk.ui.tabs.b.d();
            }
        });
        this.t = view.findViewById(R.id.comment_write);
        com.naver.glink.android.sdk.c.e().a(this.t, R.drawable.gl_ls_btn_comment_selector);
        this.t.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.12
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ArticleFragment articleFragment = ArticleFragment.this;
                articleFragment.a(Comment.newComment(-1, articleFragment.h, ArticleFragment.this.a(), null));
            }
        });
        this.u = c.a();
        b();
    }

    @Override // com.naver.glink.android.sdk.ui.a.c, android.app.Fragment
    public void onResume() {
        super.onResume();
        this.s.setVisibility(0);
        this.t.setVisibility(m() ? 0 : 8);
        final FragmentManager fragmentManager = getActivity().getFragmentManager();
        FragmentManager.OnBackStackChangedListener onBackStackChangedListener = new FragmentManager.OnBackStackChangedListener() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.13
            @Override // android.app.FragmentManager.OnBackStackChangedListener
            public void onBackStackChanged() {
                boolean z;
                int i = 0;
                while (true) {
                    if (i >= fragmentManager.getBackStackEntryCount()) {
                        z = false;
                        break;
                    } else {
                        if (TextUtils.equals(fragmentManager.getBackStackEntryAt(i).getName(), c.f257a)) {
                            z = true;
                            break;
                        }
                        i++;
                    }
                }
                ArticleFragment.this.s.setVisibility(!z ? 0 : 8);
                ArticleFragment.this.t.setVisibility((!ArticleFragment.this.m() || z) ? 8 : 0);
            }
        };
        this.v = onBackStackChangedListener;
        fragmentManager.addOnBackStackChangedListener(onBackStackChangedListener);
        if (this.n) {
            this.n = false;
            a(Comment.newComment(-1, this.h, a(), null));
        }
    }

    @Override // com.naver.glink.android.sdk.ui.a.c, android.app.Fragment
    public void onPause() {
        super.onPause();
        c();
        getActivity().getFragmentManager().removeOnBackStackChangedListener(this.v);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean l() {
        return this.o != null;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean m() {
        return !l();
    }

    private boolean n() {
        GResponses.ArticleResponse articleResponse = this.i;
        return articleResponse == null ? this.j : articleResponse.isLikeable;
    }

    private boolean o() {
        GResponses.ArticleResponse articleResponse = this.i;
        return articleResponse == null ? this.k : articleResponse.isCommentWritable;
    }

    private int p() {
        GResponses.ArticleResponse articleResponse = this.i;
        return articleResponse == null ? this.m : articleResponse.cafeMemberLevel;
    }

    int a() {
        CommentRequests.CommentsResponse.CommonComment commonComment = this.o;
        if (commonComment == null) {
            return -1;
        }
        return commonComment.commentNo;
    }

    @Override // com.naver.glink.android.sdk.ui.a.c, com.naver.glink.android.sdk.ui.a.e
    public void b() {
        CacheRequests.loadCafeResponse(getActivity(), new RequestListener<Responses.CafeResponse>() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.14
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(Responses.CafeResponse cafeResponse) {
                ArticleFragment articleFragment = ArticleFragment.this;
                articleFragment.a(articleFragment.l(), true, (Runnable) null);
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onFailure(Responses.CafeResponse cafeResponse, VolleyError volleyError) {
                ArticleFragment.this.a((Response) cafeResponse);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(boolean z, boolean z2, final Runnable runnable) {
        Request<CommentRequests.CommentsResponse> request;
        if (z2 && (request = this.p) != null) {
            request.cancel();
            this.p = null;
        }
        if (z) {
            this.q.a(this.o);
            d(this.o.getLastRepliesPage());
        } else {
            GResponses.ArticleResponse articleResponse = this.i;
            if (articleResponse == null || z2) {
                GRequests.articleRequest(this.h).execute(getActivity(), new RequestListener<GResponses.ArticleResponse>() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.15
                    @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                    /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                    public void onSuccess(GResponses.ArticleResponse articleResponse2) {
                        ArticleFragment.this.h();
                        ArticleFragment.this.i = articleResponse2;
                        ArticleFragment.this.a(false, false, runnable);
                    }

                    @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                    /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                    public void onFailure(GResponses.ArticleResponse articleResponse2, VolleyError volleyError) {
                        ArticleFragment.this.a((Response) articleResponse2);
                    }
                });
                return;
            } else {
                this.q.a(articleResponse);
                c(-1);
                q();
            }
        }
        if (runnable != null) {
            runnable.run();
        }
        this.r.setRefreshing(false);
    }

    @Subscribe
    public void a(d.a aVar) {
        b();
    }

    private void c(int i) {
        a(CommentRequests.commentsRequest(this.h, i));
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void d(int i) {
        a(CommentRequests.repliesRequest(this.h, a(), i));
    }

    private void a(Request<CommentRequests.CommentsResponse> request) {
        if (this.p != null) {
            return;
        }
        this.p = request;
        request.execute(getActivity(), new RequestListener<CommentRequests.CommentsResponse>() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.16
            /* JADX WARN: Multi-variable type inference failed */
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(CommentRequests.CommentsResponse commentsResponse) {
                if (commentsResponse.success || commentsResponse.result != 0) {
                    CommentRequests.CommentsResponse.Result result = (CommentRequests.CommentsResponse.Result) commentsResponse.result;
                    if (!ArticleFragment.this.l() || result.isLastRequest() || result.commentList.size() >= 10) {
                        if (ArticleFragment.this.w != null) {
                            result.commentList.addAll(ArticleFragment.this.w);
                            ArticleFragment.this.w = null;
                        }
                        ArticleFragment.this.q.a(result);
                        ArticleFragment.this.p = null;
                        return;
                    }
                    ArticleFragment.this.w = ((CommentRequests.CommentsResponse.Result) commentsResponse.result).commentList;
                    ArticleFragment.this.p = null;
                    ArticleFragment.this.d(((CommentRequests.CommentsResponse.Result) commentsResponse.result).pageModel.prevPage);
                }
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onFailure(CommentRequests.CommentsResponse commentsResponse, VolleyError volleyError) {
                ArticleFragment.this.p = null;
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(Comment comment) {
        if (m() && this.i == null) {
            return;
        }
        if (!com.naver.glink.android.sdk.login.a.a()) {
            com.naver.glink.android.sdk.login.a.b(getActivity(), LoggedInListener.b(this, comment)).a(getResources().getString(R.string.need_login), null).a();
            return;
        }
        if (!o()) {
            String string = m() ? this.i.commentAuthDesc : this.l;
            if (TextUtils.isEmpty(string)) {
                string = getString(R.string.comment_write_permission_error);
            }
            com.naver.glink.android.sdk.ui.a.a(getFragmentManager(), string);
            return;
        }
        this.u.a(getActivity(), comment, p());
    }

    public void c() {
        if (this.u.isVisible()) {
            this.u.b();
        }
    }

    public void a(CommentRequests.CommentsResponse.CommonComment commonComment, boolean z) {
        if (l()) {
            if (commonComment.commentNo == a()) {
                a(Comment.newComment(-1, this.h, a(), null, null));
                return;
            } else {
                a(Comment.newComment(-1, this.h, a(), commonComment.userIdNo, commonComment.userName));
                return;
            }
        }
        if (z && !o() && com.naver.glink.android.sdk.login.a.a()) {
            com.naver.glink.android.sdk.ui.a.a(getFragmentManager(), TextUtils.isEmpty(this.i.commentAuthDesc) ? getString(R.string.comment_write_permission_error) : this.i.commentAuthDesc);
        } else {
            c();
            com.naver.glink.android.sdk.ui.tabs.b.a(this.h, this.i, commonComment, z);
        }
    }

    void a(int i, int i2) {
        c();
        if (m()) {
            c(i);
        } else {
            d(i2);
        }
    }

    public void a(CommentRequests.CommentsResponse.CommonComment commonComment) {
        Comment commentNewComment = Comment.newComment(commonComment.commentNo, this.h, a(), commonComment.getMentionId(), commonComment.getMentionNickname());
        commentNewComment.content = commonComment.getContentsForEditing();
        a(commentNewComment);
    }

    /* JADX WARN: Multi-variable type inference failed */
    @Subscribe
    public void a(c.b bVar) {
        if (bVar.f266a.articleId == this.h && bVar.c != null && bVar.c.success) {
            this.q.a(bVar.c);
            if (bVar.f266a.id == -1) {
                this.q.b(((CommentRequests.CommentPostResponse.Result) bVar.c.result).comment);
                getListView().setSelection(getListView().getCount() - 1);
            }
        }
    }

    @Subscribe
    public void a(c.a aVar) {
        c();
        s();
    }

    public void b(final CommentRequests.CommentsResponse.CommonComment commonComment) {
        c();
        com.naver.glink.android.sdk.ui.a.a(getFragmentManager(), getString(R.string.delete_confirm_message), new a.AbstractDialogInterfaceOnClickListenerC0079a() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.2
            @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a
            public void a(DialogInterface dialogInterface, int i) {
                ArticleFragment.this.c(commonComment);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void c(CommentRequests.CommentsResponse.CommonComment commonComment) {
        CommentRequests.deleteRequest(this.h, commonComment).execute(getActivity(), new RequestListener<CommentRequests.CommentPostResponse>() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.3
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(CommentRequests.CommentPostResponse commentPostResponse) {
                if (commentPostResponse.success) {
                    ArticleFragment articleFragment = ArticleFragment.this;
                    articleFragment.a((Object) new c.a(articleFragment.h, commentPostResponse));
                } else {
                    Toast.makeText(ArticleFragment.this.getActivity(), commentPostResponse.getMessage(), 1).show();
                }
            }
        });
    }

    @Subscribe
    public void a(c.a aVar) {
        this.q.a(aVar.b);
    }

    public void d() {
        List listSingletonList;
        c();
        if (this.i.isWriter) {
            listSingletonList = Arrays.asList(getString(R.string.edit), getString(R.string.delete));
        } else {
            listSingletonList = Collections.singletonList(getString(R.string.article_report_menu));
        }
        ItemsDialogFragment.newInstance(getString(R.string.more_actions), listSingletonList, -1).show(getFragmentManager(), ItemsDialogFragment.ARTICLE_MORE_DIALOG_TAG);
    }

    @Subscribe
    public void a(ItemsDialogFragment.ItemClickedEvent itemClickedEvent) {
        if (TextUtils.equals(itemClickedEvent.tag, ItemsDialogFragment.ARTICLE_MORE_DIALOG_TAG)) {
            if (TextUtils.equals(itemClickedEvent.item, getString(R.string.edit))) {
                b.a(this, this.i.articleId);
            } else if (TextUtils.equals(itemClickedEvent.item, getString(R.string.delete))) {
                b.a((Fragment) this, this.i.articleId, false);
            } else if (TextUtils.equals(itemClickedEvent.item, getString(R.string.article_report_menu))) {
                a(false);
            }
        }
    }

    void a(boolean z) {
        if (!com.naver.glink.android.sdk.login.a.a()) {
            com.naver.glink.android.sdk.login.a.b(getActivity(), LoggedInListener.d(this)).a(getString(R.string.need_login), null).a();
        } else if (!z) {
            com.naver.glink.android.sdk.ui.a.a(getFragmentManager(), getString(R.string.article_report_alert_message), new a.AbstractDialogInterfaceOnClickListenerC0079a() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.4
                @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a
                public void a(DialogInterface dialogInterface, int i) {
                    ArticleFragment.this.a(true);
                }
            });
        } else {
            GRequests.reportArticleRequest(this.h).execute(getActivity(), new RequestListener<Responses.SuccessResponse>() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.5
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onSuccess(Responses.SuccessResponse successResponse) {
                    if (successResponse.success) {
                        Toast.makeText(ArticleFragment.this.getActivity(), ArticleFragment.this.getString(R.string.article_report_completed), 1).show();
                    }
                }

                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onFailure(Responses.SuccessResponse successResponse, VolleyError volleyError) {
                    Toast.makeText(ArticleFragment.this.getActivity(), Response.getErrorMessage(ArticleFragment.this.getActivity(), successResponse), 1).show();
                }
            });
        }
    }

    public void a(String str, boolean z) {
        c();
        b(str, z);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void b(String str, boolean z) {
        if (!com.naver.glink.android.sdk.login.a.a()) {
            com.naver.glink.android.sdk.login.a.b(getActivity(), LoggedInListener.b(this, str, z)).a(getString(R.string.need_login), null).a();
        } else {
            com.naver.glink.android.sdk.ui.tabs.b.a(str, z);
        }
    }

    private void q() {
        LikeRequests.likeCountRequest(this.h).execute(getActivity(), new RequestListener<GResponses.LikeCountResponse>() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.6
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(GResponses.LikeCountResponse likeCountResponse) {
                ArticleFragment.this.a((Object) new a(likeCountResponse));
            }
        });
    }

    public void e() {
        c();
        r();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void r() {
        if (!com.naver.glink.android.sdk.login.a.a()) {
            com.naver.glink.android.sdk.login.a.b(getActivity(), LoggedInListener.c(this)).a(getString(R.string.need_login), null).a();
        } else if (!n()) {
            com.naver.glink.android.sdk.ui.a.a(getFragmentManager(), TextUtils.isEmpty(this.i.likeAuthDesc) ? getString(R.string.no_permissions) : this.i.likeAuthDesc);
        } else {
            LikeRequests.likeCountRequest(this.h).execute(getActivity(), new RequestListener<GResponses.LikeCountResponse>() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.7
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onSuccess(GResponses.LikeCountResponse likeCountResponse) {
                    if (likeCountResponse.isLike()) {
                        LikeRequests.deleteLikeRequest(ArticleFragment.this.h, likeCountResponse).execute(ArticleFragment.this.getActivity(), new RequestListener<GResponses.LikeResponse>() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.7.1
                            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                            public void onSuccess(GResponses.LikeResponse likeResponse) {
                                ArticleFragment.this.a((Object) new a(likeResponse));
                            }
                        });
                    } else {
                        LikeRequests.likeRequest(ArticleFragment.this.h, likeCountResponse).execute(ArticleFragment.this.getActivity(), new RequestListener<GResponses.LikeResponse>() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.7.2
                            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                            public void onSuccess(GResponses.LikeResponse likeResponse) {
                                ArticleFragment.this.a((Object) new a(likeResponse));
                            }
                        });
                    }
                }
            });
        }
    }

    @Subscribe
    public void a(a aVar) {
        if (aVar.f197a == this.h) {
            this.q.a(aVar);
        }
    }

    private void s() {
        com.naver.glink.android.sdk.ui.article.a aVar = this.q;
        if (aVar == null) {
            return;
        }
        aVar.a(getListView(), getListView().getFirstVisiblePosition(), getListView().getLastVisiblePosition());
    }

    public static class a extends BaseModel {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        public final int f197a;
        public final int b;
        public final boolean c;

        a(GResponses.LikeResponse likeResponse) {
            this.f197a = a(likeResponse.contentsId);
            this.b = likeResponse.count;
            this.c = likeResponse.isReacted;
        }

        a(GResponses.LikeCountResponse likeCountResponse) {
            this.f197a = a(likeCountResponse.contentsId);
            this.b = likeCountResponse.getLikeReaction().count;
            this.c = likeCountResponse.getLikeReaction().isReacted;
        }

        int a(String str) {
            String[] strArrSplit = TextUtils.split(str, EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR);
            if (strArrSplit.length < 3) {
                return -1;
            }
            return Integer.valueOf(strArrSplit[2]).intValue();
        }
    }

    private static class LoggedInListener implements Glink.OnLoggedInListener {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        private final After f195a;
        private final WeakReference<ArticleFragment> b;
        private final Comment c;
        private final String d;
        private final boolean e;

        enum After {
            COMMENT,
            LIKE,
            PROFILE,
            REPORT
        }

        private LoggedInListener(After after, ArticleFragment articleFragment, Comment comment, String str, boolean z) {
            this.f195a = after;
            this.b = new WeakReference<>(articleFragment);
            this.c = comment;
            this.d = str;
            this.e = z;
        }

        /* JADX INFO: Access modifiers changed from: private */
        public static LoggedInListener c(ArticleFragment articleFragment) {
            return new LoggedInListener(After.LIKE, articleFragment, null, null, false);
        }

        /* JADX INFO: Access modifiers changed from: private */
        public static LoggedInListener b(ArticleFragment articleFragment, Comment comment) {
            return new LoggedInListener(After.COMMENT, articleFragment, comment, null, false);
        }

        /* JADX INFO: Access modifiers changed from: private */
        public static LoggedInListener b(ArticleFragment articleFragment, String str, boolean z) {
            return new LoggedInListener(After.PROFILE, articleFragment, null, str, z);
        }

        /* JADX INFO: Access modifiers changed from: private */
        public static LoggedInListener d(ArticleFragment articleFragment) {
            return new LoggedInListener(After.REPORT, articleFragment, null, null, false);
        }

        @Override // com.naver.glink.android.sdk.Glink.OnLoggedInListener
        public void onLoggedIn(boolean z) {
            ArticleFragment articleFragment;
            if (z && (articleFragment = this.b.get()) != null) {
                articleFragment.a(false, true, new Runnable() { // from class: com.naver.glink.android.sdk.ui.article.ArticleFragment.LoggedInListener.1
                    @Override // java.lang.Runnable
                    public void run() {
                        ArticleFragment articleFragment2 = (ArticleFragment) LoggedInListener.this.b.get();
                        if (articleFragment2 == null) {
                            return;
                        }
                        int i = AnonymousClass8.f193a[LoggedInListener.this.f195a.ordinal()];
                        if (i == 1) {
                            articleFragment2.a(LoggedInListener.this.c);
                            return;
                        }
                        if (i == 2) {
                            articleFragment2.r();
                        } else if (i == 3) {
                            articleFragment2.b(LoggedInListener.this.d, LoggedInListener.this.e);
                        } else {
                            if (i != 4) {
                                return;
                            }
                            articleFragment2.a(false);
                        }
                    }
                });
            }
        }
    }

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.article.ArticleFragment$8, reason: invalid class name */
    static /* synthetic */ class AnonymousClass8 {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        static final /* synthetic */ int[] f193a;

        static {
            int[] iArr = new int[LoggedInListener.After.values().length];
            f193a = iArr;
            try {
                iArr[LoggedInListener.After.COMMENT.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                f193a[LoggedInListener.After.LIKE.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
            try {
                f193a[LoggedInListener.After.PROFILE.ordinal()] = 3;
            } catch (NoSuchFieldError unused3) {
            }
            try {
                f193a[LoggedInListener.After.REPORT.ordinal()] = 4;
            } catch (NoSuchFieldError unused4) {
            }
        }
    }
}
