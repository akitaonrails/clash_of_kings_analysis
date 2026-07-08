package com.naver.glink.android.sdk.ui.profile;

import android.content.Context;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.AbsListView;
import android.widget.ArrayAdapter;
import android.widget.ListView;
import android.widget.TextView;
import android.widget.Toast;
import androidx.swiperefreshlayout.widget.SwipeRefreshLayout;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.n;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.api.request.Request;
import com.naver.glink.android.sdk.model.Article;
import com.naver.glink.android.sdk.ui.article.b;
import com.naver.glink.android.sdk.ui.articles.ArticleViewHolder;
import com.naver.glink.android.sdk.ui.tabs.Tab;
import com.naver.glink.android.sdk.ui.write.d;
import com.squareup.otto.Subscribe;
import java.util.ArrayList;

/* JADX INFO: compiled from: ProfileArticlesFragment.java */
/* JADX INFO: loaded from: classes5.dex */
public class b extends com.naver.glink.android.sdk.ui.a.c {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public static final int f405a = -1;
    public static final String b = "-1";
    public static final int c = -1;
    public static final String d = "W";
    public static final String e = "C";
    public static final String f = "L";
    private static final int g = 10;
    private static final int h = 5;
    private static final String i = "com.naver.glink.OTHERPROFILE_ID";
    private static final String j = "com.naver.glink.ISWRITER";
    private static final String k = "com.naver.glink.WRITE_COUNT";
    private static final String l = "com.naver.glink.COMMENT_COUNT";
    private static final String m = "com.naver.glink.LIKE_COUNT";
    private static final String n = "com.naver.glink.TYPE";
    private SwipeRefreshLayout o;
    private C0092b p;
    private int q = 1;
    private int r = 0;
    private int s;
    private int t;
    private int u;
    private String v;
    private String w;
    private boolean x;
    private Request<Responses.MemberArticlesResponse> y;
    private Responses.MemberArticlesResponse z;

    /* JADX INFO: compiled from: ProfileArticlesFragment.java */
    interface a {
        void a();
    }

    static /* synthetic */ int e(b bVar) {
        int i2 = bVar.q;
        bVar.q = i2 + 1;
        return i2;
    }

    public static b a(int i2, int i3, int i4, boolean z, String str) {
        return a("-1", i2, i3, i4, z, str);
    }

    public static b a(String str, int i2, int i3, int i4, boolean z, String str2) {
        Bundle bundle = new Bundle();
        b bVar = new b();
        bundle.putString(i, str);
        bundle.putBoolean(j, z);
        bundle.putInt(k, i2);
        bundle.putInt(l, i3);
        bundle.putInt(m, i4);
        bundle.putString(n, str2);
        bVar.setArguments(bundle);
        return bVar;
    }

    @Override // android.app.Fragment
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        if (getArguments() != null) {
            this.v = getArguments().getString(i);
            this.x = getArguments().getBoolean(j);
            this.s = getArguments().getInt(k);
            this.t = getArguments().getInt(l);
            this.u = getArguments().getInt(m);
            this.w = getArguments().getString(n);
        }
    }

    @Override // android.app.ListFragment, android.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        return layoutInflater.inflate(R.layout.fragment_profile, viewGroup, false);
    }

    @Override // com.naver.glink.android.sdk.ui.a.c, android.app.ListFragment, android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        if (bundle != null) {
            return;
        }
        SwipeRefreshLayout swipeRefreshLayout = (SwipeRefreshLayout) view.findViewById(R.id.swipe_refresh_layout);
        this.o = swipeRefreshLayout;
        swipeRefreshLayout.setColorSchemeColors(com.naver.glink.android.sdk.c.e().b);
        this.o.setOnRefreshListener(new SwipeRefreshLayout.OnRefreshListener() { // from class: com.naver.glink.android.sdk.ui.profile.b.1
            @Override // androidx.swiperefreshlayout.widget.SwipeRefreshLayout.OnRefreshListener
            public void onRefresh() {
                b.this.getListView().clearChoices();
                b.this.b();
            }
        });
        C0092b c0092b = new C0092b(getActivity());
        this.p = c0092b;
        setListAdapter(c0092b);
        getListView().setOnScrollListener(new AbsListView.OnScrollListener() { // from class: com.naver.glink.android.sdk.ui.profile.b.2
            @Override // android.widget.AbsListView.OnScrollListener
            public void onScrollStateChanged(AbsListView absListView, int i2) {
            }

            @Override // android.widget.AbsListView.OnScrollListener
            public void onScroll(AbsListView absListView, int i2, int i3, int i4) {
                if (b.this.r == 0 || absListView.getLastVisiblePosition() + 5 <= i4 || b.this.q == -1) {
                    return;
                }
                b.this.a();
            }
        });
        view.findViewById(R.id.back).setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.profile.b.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                com.naver.glink.android.sdk.ui.tabs.b.d();
            }
        });
        this.p.b();
        this.p.a(false, true, true);
    }

    @Override // com.naver.glink.android.sdk.ui.a.c, com.naver.glink.android.sdk.ui.a.e
    public void b() {
        C0092b c0092b = this.p;
        if (c0092b != null) {
            c0092b.a(true, true, false);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Removed duplicated region for block: B:12:0x003c  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void a() {
        /*
            r4 = this;
            com.naver.glink.android.sdk.api.request.Request<com.naver.glink.android.sdk.api.Responses$MemberArticlesResponse> r0 = r4.y
            if (r0 == 0) goto L5
            return
        L5:
            r0 = -1
            java.lang.String r0 = java.lang.String.valueOf(r0)
            com.naver.glink.android.sdk.ui.profile.b$b r1 = r4.p
            if (r1 == 0) goto L3c
            int r1 = r1.getCount()
            r2 = 3
            if (r1 <= r2) goto L3c
            com.naver.glink.android.sdk.ui.profile.b$b r1 = r4.p
            int r2 = r1.getCount()
            int r2 = r2 + (-1)
            java.lang.Object r1 = r1.getItem(r2)
            boolean r1 = r1 instanceof com.naver.glink.android.sdk.model.Article
            if (r1 == 0) goto L3c
            com.naver.glink.android.sdk.ui.profile.b$b r0 = r4.p
            int r1 = r0.getCount()
            int r1 = r1 + (-1)
            java.lang.Object r0 = r0.getItem(r1)
            com.naver.glink.android.sdk.model.Article r0 = (com.naver.glink.android.sdk.model.Article) r0
            java.lang.String r0 = r4.a(r0)
            java.lang.String r1 = r4.c()
            goto L3e
        L3c:
            java.lang.String r1 = "lastArticleId"
        L3e:
            com.naver.glink.android.sdk.ui.profile.b$b r2 = r4.p
            r2.e()
            boolean r2 = com.naver.glink.android.sdk.c.f()
            if (r2 == 0) goto L58
            com.naver.glink.android.sdk.ui.profile.b$b r2 = r4.p
            java.lang.String r2 = r2.a()
            java.lang.String r3 = r4.v
            com.naver.glink.android.sdk.api.request.Request r0 = com.naver.glink.android.sdk.api.request.Requests.otherMemberArticleRequest(r2, r0, r1, r3)
            r4.y = r0
            goto L6c
        L58:
            boolean r2 = com.naver.glink.android.sdk.c.g()
            if (r2 == 0) goto L6c
            com.naver.glink.android.sdk.ui.profile.b$b r2 = r4.p
            java.lang.String r2 = r2.a()
            java.lang.String r3 = r4.v
            com.naver.glink.android.sdk.api.request.Request r0 = com.naver.glink.android.sdk.api.request.GRequests.memberArticleRequest(r2, r0, r1, r3)
            r4.y = r0
        L6c:
            com.naver.glink.android.sdk.api.request.Request<com.naver.glink.android.sdk.api.Responses$MemberArticlesResponse> r0 = r4.y
            android.app.Activity r1 = r4.getActivity()
            com.naver.glink.android.sdk.ui.profile.b$4 r2 = new com.naver.glink.android.sdk.ui.profile.b$4
            r2.<init>()
            r0.execute(r1, r2)
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: com.naver.glink.android.sdk.ui.profile.b.a():void");
    }

    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    /* JADX WARN: Removed duplicated region for block: B:4:0x0011  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private java.lang.String a(com.naver.glink.android.sdk.model.Article r4) {
        /*
            r3 = this;
            com.naver.glink.android.sdk.ui.profile.b$b r0 = r3.p
            java.lang.String r0 = r0.a()
            r0.hashCode()
            int r1 = r0.hashCode()
            r2 = -1
            switch(r1) {
                case 67: goto L29;
                case 76: goto L1e;
                case 87: goto L13;
                default: goto L11;
            }
        L11:
            r0 = -1
            goto L33
        L13:
            java.lang.String r1 = "W"
            boolean r0 = r0.equals(r1)
            if (r0 != 0) goto L1c
            goto L11
        L1c:
            r0 = 2
            goto L33
        L1e:
            java.lang.String r1 = "L"
            boolean r0 = r0.equals(r1)
            if (r0 != 0) goto L27
            goto L11
        L27:
            r0 = 1
            goto L33
        L29:
            java.lang.String r1 = "C"
            boolean r0 = r0.equals(r1)
            if (r0 != 0) goto L32
            goto L11
        L32:
            r0 = 0
        L33:
            switch(r0) {
                case 0: goto L58;
                case 1: goto L42;
                case 2: goto L3b;
                default: goto L36;
            }
        L36:
            java.lang.String r4 = java.lang.String.valueOf(r2)
            return r4
        L3b:
            int r4 = r4.articleId
            java.lang.String r4 = java.lang.String.valueOf(r4)
            return r4
        L42:
            boolean r0 = com.naver.glink.android.sdk.c.g()
            if (r0 == 0) goto L55
            com.naver.glink.android.sdk.api.Responses$MemberArticlesResponse r0 = r3.z
            if (r0 == 0) goto L55
            com.naver.glink.android.sdk.api.Responses$MemberArticlesResponse$MetaData r4 = r0.metadata
            int r4 = r4.nextOffset
            java.lang.String r4 = java.lang.String.valueOf(r4)
            return r4
        L55:
            java.lang.String r4 = r4.likedItDateTime
            return r4
        L58:
            int r4 = r3.q
            java.lang.String r4 = java.lang.String.valueOf(r4)
            return r4
        */
        throw new UnsupportedOperationException("Method not decompiled: com.naver.glink.android.sdk.ui.profile.b.a(com.naver.glink.android.sdk.model.Article):java.lang.String");
    }

    private String c() {
        String strA = this.p.a();
        strA.hashCode();
        if (strA.equals(e)) {
            return "page";
        }
        if (strA.equals(f)) {
            if (com.naver.glink.android.sdk.c.g()) {
                return "offset";
            }
            return "lastLikedItDateTime";
        }
        return "lastArticleId";
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    /* JADX WARN: Removed duplicated region for block: B:4:0x0013  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public boolean a(com.naver.glink.android.sdk.api.Responses.MemberArticlesResponse r6) {
        /*
            r5 = this;
            com.naver.glink.android.sdk.ui.profile.b$b r0 = r5.p
            java.lang.String r0 = r0.a()
            r0.hashCode()
            int r1 = r0.hashCode()
            r2 = 1
            r3 = 0
            r4 = -1
            switch(r1) {
                case 67: goto L2b;
                case 76: goto L20;
                case 87: goto L15;
                default: goto L13;
            }
        L13:
            r0 = -1
            goto L35
        L15:
            java.lang.String r1 = "W"
            boolean r0 = r0.equals(r1)
            if (r0 != 0) goto L1e
            goto L13
        L1e:
            r0 = 2
            goto L35
        L20:
            java.lang.String r1 = "L"
            boolean r0 = r0.equals(r1)
            if (r0 != 0) goto L29
            goto L13
        L29:
            r0 = 1
            goto L35
        L2b:
            java.lang.String r1 = "C"
            boolean r0 = r0.equals(r1)
            if (r0 != 0) goto L34
            goto L13
        L34:
            r0 = 0
        L35:
            r1 = 10
            switch(r0) {
                case 0: goto L66;
                case 1: goto L46;
                case 2: goto L3b;
                default: goto L3a;
            }
        L3a:
            return r3
        L3b:
            java.util.List<com.naver.glink.android.sdk.model.Article> r6 = r6.articles
            int r6 = r6.size()
            if (r6 >= r1) goto L44
            goto L45
        L44:
            r2 = 0
        L45:
            return r2
        L46:
            boolean r0 = com.naver.glink.android.sdk.c.g()
            if (r0 == 0) goto L5b
            com.naver.glink.android.sdk.api.Responses$MemberArticlesResponse$MetaData r0 = r6.metadata
            boolean r0 = r0.lastPage
            if (r0 != 0) goto L5a
            com.naver.glink.android.sdk.api.Responses$MemberArticlesResponse$MetaData r6 = r6.metadata
            int r6 = r6.nextOffset
            if (r6 != r4) goto L59
            goto L5a
        L59:
            r2 = 0
        L5a:
            return r2
        L5b:
            java.util.List<com.naver.glink.android.sdk.model.Article> r6 = r6.articles
            int r6 = r6.size()
            if (r6 >= r1) goto L64
            goto L65
        L64:
            r2 = 0
        L65:
            return r2
        L66:
            com.naver.glink.android.sdk.api.Responses$MemberArticlesResponse$MetaData r6 = r6.metadata
            boolean r6 = r6.isLastPage
            return r6
        */
        throw new UnsupportedOperationException("Method not decompiled: com.naver.glink.android.sdk.ui.profile.b.a(com.naver.glink.android.sdk.api.Responses$MemberArticlesResponse):boolean");
    }

    private boolean a(Responses.MemberResponse memberResponse) {
        String strA = this.p.a();
        strA.hashCode();
        switch (strA) {
            case "C":
                return memberResponse.articles.size() < 10;
            case "L":
                return memberResponse.articles.size() < 10;
            case "W":
                return memberResponse.articles.size() < 10;
            default:
                return false;
        }
    }

    @Override // android.app.ListFragment
    public void onListItemClick(ListView listView, View view, int i2, long j2) {
        if (listView.getItemAtPosition(i2) instanceof Article) {
            com.naver.glink.android.sdk.ui.tabs.b.a(((Article) listView.getItemAtPosition(i2)).articleId);
        }
    }

    @Subscribe
    public void a(b.a aVar) {
        if (com.naver.glink.android.sdk.ui.tabs.b.h() == Tab.Type.PROFILE) {
            b();
        }
    }

    @Subscribe
    public void a(d.a aVar) {
        if (com.naver.glink.android.sdk.ui.tabs.b.h() == Tab.Type.PROFILE) {
            b();
        }
    }

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.profile.b$b, reason: collision with other inner class name */
    /* JADX INFO: compiled from: ProfileArticlesFragment.java */
    private class C0092b extends ArrayAdapter<Object> {
        private static final int b = 0;
        private static final int c = 1;
        private static final int d = 2;
        private static final int e = 3;
        private static final int f = 4;
        private static final int g = 5;
        private static final int h = 6;
        private static final int i = 7;
        private static final String j = "lastArticleId";
        private static final String k = "page";
        private static final String l = "lastLikedItDateTime";
        private static final String m = "offset";
        private String n;

        @Override // android.widget.BaseAdapter, android.widget.Adapter
        public int getViewTypeCount() {
            return 8;
        }

        public C0092b(Context context) {
            super(context, 0, new ArrayList());
            String str = b.this.w;
            this.n = str;
            if ("W".equals(str) || b.e.equals(this.n) || b.f.equals(this.n)) {
                return;
            }
            this.n = "W";
        }

        private boolean a(Article article) {
            return com.naver.glink.android.sdk.c.h().h < article.getMeasureInfosWidth(getContext()) + n.a(article.thumbnailImage == null ? 84.0f : 146.0f);
        }

        @Override // android.widget.BaseAdapter, android.widget.Adapter
        public int getItemViewType(int i2) {
            if (getItem(i2) instanceof Article) {
                Article article = (Article) getItem(i2);
                if (article.thumbnailImage == null) {
                    return a(article) ? 3 : 1;
                }
                if (article.articleId == -1) {
                    return 7;
                }
                return a(article) ? 4 : 2;
            }
            return ((Integer) getItem(i2)).intValue();
        }

        @Override // android.widget.ArrayAdapter, android.widget.Adapter
        public View getView(int i2, View view, ViewGroup viewGroup) {
            switch (getItemViewType(i2)) {
                case 0:
                    return b(view, viewGroup);
                case 1:
                case 2:
                case 3:
                case 4:
                    return a(i2, view, viewGroup);
                case 5:
                    return a(view, viewGroup);
                case 6:
                    return view == null ? LayoutInflater.from(getContext()).inflate(R.layout.item_profile_pending_message, viewGroup, false) : view;
                case 7:
                    return b(i2, view, viewGroup);
                default:
                    throw new IllegalStateException("지원하지 않는 view type 입니다.");
            }
        }

        private View a(View view, ViewGroup viewGroup) {
            TextView textView;
            if (view == null) {
                view = LayoutInflater.from(getContext()).inflate(R.layout.item_profile_articles_empty, viewGroup, false);
            }
            textView = (TextView) view.findViewById(R.id.tv_no_article_error);
            String strA = a();
            strA.hashCode();
            switch (strA) {
                case "C":
                    textView.setText(b.this.getString(R.string.error_no_article_comment));
                    break;
                case "L":
                    textView.setText(b.this.getString(R.string.error_no_article_like));
                    break;
                case "W":
                    textView.setText(b.this.getString(R.string.error_no_article_wirte));
                    break;
            }
            view.setPadding(0, (int) (n.a(com.naver.glink.android.sdk.c.b() ? 40 : 65) * com.naver.glink.android.sdk.c.h().e), 0, 0);
            return view;
        }

        private View a(int i2, View view, ViewGroup viewGroup) {
            Article article = (Article) getItem(i2);
            int itemViewType = getItemViewType(i2);
            if (view == null) {
                view = LayoutInflater.from(getContext()).inflate(R.layout.item_articles_article, viewGroup, false);
                if (com.naver.glink.android.sdk.c.c()) {
                    view.findViewById(R.id.right_thumbnail_view_stub).setVisibility(0);
                } else {
                    view.findViewById(R.id.left_thumbnail_view_stub).setVisibility(0);
                }
                if (itemViewType == 1 || itemViewType == 2) {
                    view.findViewById(R.id.infos_view_stub).setVisibility(0);
                } else if (itemViewType == 3 || itemViewType == 4) {
                    view.findViewById(R.id.two_line_infos_view_stub).setVisibility(0);
                }
                int iA = n.a(24.0f, 18.0f);
                view.setPadding(iA, 0, iA, 0);
            }
            ArticleViewHolder articleViewHolder = (ArticleViewHolder) view.getTag();
            if (articleViewHolder == null) {
                articleViewHolder = new ArticleViewHolder(view);
                view.setTag(articleViewHolder);
            }
            articleViewHolder.a(getContext(), article, ArticleViewHolder.Type.PROFILE);
            a(i2, view);
            return view;
        }

        private View b(View view, ViewGroup viewGroup) {
            View viewInflate;
            int i2;
            if (view == null) {
                viewInflate = LayoutInflater.from(getContext()).inflate(R.layout.item_profile_articles_header, viewGroup, false);
                View viewFindViewById = viewInflate.findViewById(R.id.article_count_btn);
                TextView textView = (TextView) viewInflate.findViewById(R.id.article_count);
                TextView textView2 = (TextView) viewInflate.findViewById(R.id.article_count_txt);
                View viewFindViewById2 = viewInflate.findViewById(R.id.written_comment_count_btn);
                TextView textView3 = (TextView) viewInflate.findViewById(R.id.written_comment_count);
                TextView textView4 = (TextView) viewInflate.findViewById(R.id.written_comment_count_txt);
                View viewFindViewById3 = viewInflate.findViewById(R.id.like_article_count_btn);
                TextView textView5 = (TextView) viewInflate.findViewById(R.id.like_article_count);
                TextView textView6 = (TextView) viewInflate.findViewById(R.id.like_article_count_txt);
                View viewFindViewById4 = viewInflate.findViewById(R.id.total_article_layout);
                com.naver.glink.android.sdk.c.e().b(viewFindViewById);
                com.naver.glink.android.sdk.c.e().b(viewFindViewById2);
                com.naver.glink.android.sdk.c.e().b(viewFindViewById3);
                final a aVar = new a(textView, textView3, textView5, textView2, textView4, textView6, viewFindViewById, viewFindViewById2, viewFindViewById3, viewFindViewById4);
                aVar.a();
                viewInflate.setTag(R.layout.item_profile_articles_header, aVar);
                viewFindViewById.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.profile.b.b.1
                    @Override // android.view.View.OnClickListener
                    public void onClick(View view2) {
                        C0092b.this.n = "W";
                        aVar.a();
                        C0092b.this.a(true, true, true);
                    }
                });
                viewFindViewById2.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.profile.b.b.2
                    @Override // android.view.View.OnClickListener
                    public void onClick(View view2) {
                        if (!com.naver.glink.android.sdk.c.g() || b.this.t >= 0) {
                            C0092b.this.n = b.e;
                            aVar.a();
                            C0092b.this.a(true, true, true);
                            return;
                        }
                        Toast.makeText(b.this.getActivity(), b.this.getString(R.string.under_construction), 0).show();
                    }
                });
                viewFindViewById3.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.profile.b.b.3
                    @Override // android.view.View.OnClickListener
                    public void onClick(View view2) {
                        C0092b.this.n = b.f;
                        aVar.a();
                        C0092b.this.a(true, true, true);
                    }
                });
                if (!b.this.x) {
                    viewFindViewById3.setVisibility(8);
                    i2 = 0;
                } else {
                    i2 = 0;
                    viewFindViewById3.setVisibility(0);
                }
                if (com.naver.glink.android.sdk.c.g() && b.this.t < 0) {
                    viewFindViewById2.setVisibility(8);
                } else {
                    viewFindViewById2.setVisibility(i2);
                }
            } else {
                viewInflate = view;
            }
            a aVar2 = (a) viewInflate.getTag(R.layout.item_profile_articles_header);
            if (aVar2 != null) {
                aVar2.a();
            }
            return viewInflate;
        }

        /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.profile.b$b$a */
        /* JADX INFO: compiled from: ProfileArticlesFragment.java */
        class a implements a {

            /* JADX INFO: renamed from: a, reason: collision with root package name */
            final /* synthetic */ TextView f414a;
            final /* synthetic */ TextView b;
            final /* synthetic */ TextView c;
            final /* synthetic */ TextView d;
            final /* synthetic */ TextView e;
            final /* synthetic */ TextView f;
            final /* synthetic */ View g;
            final /* synthetic */ View h;
            final /* synthetic */ View i;
            final /* synthetic */ View j;

            a(TextView textView, TextView textView2, TextView textView3, TextView textView4, TextView textView5, TextView textView6, View view, View view2, View view3, View view4) {
                this.f414a = textView;
                this.b = textView2;
                this.c = textView3;
                this.d = textView4;
                this.e = textView5;
                this.f = textView6;
                this.g = view;
                this.h = view2;
                this.i = view3;
                this.j = view4;
            }

            @Override // com.naver.glink.android.sdk.ui.profile.b.a
            public void a() {
                this.f414a.setText(String.format("%,d", Integer.valueOf(b.this.s)) + "");
                if (com.naver.glink.android.sdk.c.g() && b.this.t < 0) {
                    this.b.setVisibility(8);
                } else {
                    this.b.setText(String.format("%,d", Integer.valueOf(b.this.t)) + "");
                }
                if (com.naver.glink.android.sdk.c.g()) {
                    this.c.setText(String.format("%,d", Integer.valueOf(b.this.u)) + "");
                }
                String str = C0092b.this.n;
                str.hashCode();
                switch (str) {
                    case "C":
                        this.f414a.setSelected(false);
                        this.b.setSelected(true);
                        this.c.setSelected(false);
                        this.d.setSelected(false);
                        this.e.setSelected(true);
                        this.f.setSelected(false);
                        this.g.setSelected(false);
                        this.h.setSelected(true);
                        this.i.setSelected(false);
                        a(b.this.t, C0092b.this.n);
                        break;
                    case "L":
                        this.f414a.setSelected(false);
                        this.b.setSelected(false);
                        this.c.setSelected(true);
                        this.d.setSelected(false);
                        this.e.setSelected(false);
                        this.f.setSelected(true);
                        this.g.setSelected(false);
                        this.h.setSelected(false);
                        this.i.setSelected(true);
                        a(b.this.u, C0092b.this.n);
                        break;
                    case "W":
                        this.f414a.setSelected(true);
                        this.b.setSelected(false);
                        this.c.setSelected(false);
                        this.d.setSelected(true);
                        this.e.setSelected(false);
                        this.f.setSelected(false);
                        this.g.setSelected(true);
                        this.h.setSelected(false);
                        this.i.setSelected(false);
                        a(b.this.s, C0092b.this.n);
                        break;
                }
            }

            private void a(int i, String str) {
                if (com.naver.glink.android.sdk.c.c()) {
                    if (com.naver.glink.android.sdk.c.f() && b.f.equals(str)) {
                        this.f414a.setText("");
                        this.j.setVisibility(8);
                        return;
                    }
                    this.f414a.setText(String.format("%,d", Integer.valueOf(i)) + "");
                    this.j.setVisibility(0);
                }
            }
        }

        private View b(int i2, View view, ViewGroup viewGroup) {
            if (view == null) {
                view = LayoutInflater.from(getContext()).inflate(R.layout.item_articles_deleted_article, viewGroup, false);
                int iA = n.a(24.0f, 18.0f);
                view.setPadding(iA, 0, iA, 0);
            }
            a(i2, view);
            return view;
        }

        public String a() {
            return this.n;
        }

        public void a(boolean z, boolean z2, boolean z3) {
            if (z) {
                d();
            }
            b.this.r = 0;
            b.this.q = 1;
            if (b.this.y != null) {
                b.this.y.cancel();
                b.this.y = null;
            }
            if (z3) {
                com.naver.glink.android.sdk.ui.tabs.b.i();
            }
            if (z2) {
                b.this.a();
            }
        }

        public void b() {
            add(0);
        }

        public void c() {
            add(5);
        }

        private void a(int i2, View view) {
            view.setPadding(view.getPaddingLeft(), view.getPaddingTop(), view.getPaddingLeft(), i2 == getCount() + (-1) ? n.a(8.0f) : 0);
        }

        public void d() {
            for (int count = getCount() - 1; count >= 0; count--) {
                if (getItem(count) instanceof Article) {
                    remove(getItem(count));
                }
            }
        }

        public void e() {
            for (int count = getCount() - 1; count >= 0; count--) {
                if ((getItem(count) instanceof Integer) && getItem(count) == 5) {
                    remove(5);
                }
            }
        }

        public void f() {
            View childAt;
            int i2 = 0;
            while (i2 < getCount() && getItemViewType(i2) != 0) {
                i2++;
            }
            if (i2 == getCount() || (childAt = b.this.getListView().getChildAt(i2)) == null || b.this.getListView().getFirstVisiblePosition() > i2) {
                return;
            }
            TextView textView = (TextView) childAt.findViewById(R.id.article_count);
            TextView textView2 = (TextView) childAt.findViewById(R.id.written_comment_count);
            TextView textView3 = (TextView) childAt.findViewById(R.id.like_article_count);
            View viewFindViewById = childAt.findViewById(R.id.total_article_layout);
            textView.setText(String.format("%,d", Integer.valueOf(b.this.s)) + "");
            if (com.naver.glink.android.sdk.c.g() && b.this.t < 0) {
                textView2.setVisibility(8);
            } else {
                textView2.setText(String.format("%,d", Integer.valueOf(b.this.t)) + "");
            }
            if (com.naver.glink.android.sdk.c.g()) {
                textView3.setText(String.format("%,d", Integer.valueOf(b.this.u)) + "");
            }
            if (com.naver.glink.android.sdk.c.c()) {
                if (com.naver.glink.android.sdk.c.f() && b.f.equals(a())) {
                    textView.setText("");
                    viewFindViewById.setVisibility(8);
                    return;
                }
                textView.setText(String.format("%,d", Integer.valueOf("W".equals(a()) ? b.this.s : b.this.t)) + "");
                viewFindViewById.setVisibility(0);
            }
        }
    }
}
