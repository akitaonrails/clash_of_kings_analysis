package com.naver.glink.android.sdk.ui.articles;

import android.app.Activity;
import android.content.Context;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import android.text.style.ForegroundColorSpan;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.AbsListView;
import android.widget.ArrayAdapter;
import android.widget.ListAdapter;
import android.widget.ListView;
import com.android.volley.VolleyError;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.n;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.api.listener.RequestListener;
import com.naver.glink.android.sdk.api.request.CommentRequests;
import com.naver.glink.android.sdk.api.request.GRequests;
import com.naver.glink.android.sdk.api.request.Request;
import com.naver.glink.android.sdk.api.request.Requests;
import com.naver.glink.android.sdk.model.Article;
import com.naver.glink.android.sdk.model.Menu;
import com.naver.glink.android.sdk.ui.article.ArticleFragment;
import com.naver.glink.android.sdk.ui.article.b;
import com.naver.glink.android.sdk.ui.article.c;
import com.naver.glink.android.sdk.ui.articles.ArticleViewHolder;
import com.naver.glink.android.sdk.ui.articles.b;
import com.naver.glink.android.sdk.ui.write.d;
import com.squareup.otto.Subscribe;
import java.util.ArrayList;

/* JADX INFO: compiled from: ArticlesAdapter.java */
/* JADX INFO: loaded from: classes5.dex */
public class a extends ArrayAdapter<Article> {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final int f268a = 20;
    private static final int b = 10;
    private static final int c = -1;
    private static final int d = 0;
    private static final int e = 1;
    private static final int f = 2;
    private static final int g = 3;
    private int h;
    private String i;
    private Menu j;
    private int k;
    private Request<Responses.ArticlesResponse> l;
    private Responses.ArticlesResponse m;
    private InterfaceC0082a n;

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.articles.a$a, reason: collision with other inner class name */
    /* JADX INFO: compiled from: ArticlesAdapter.java */
    interface InterfaceC0082a {
        void a(int i, Responses.ArticlesResponse articlesResponse, VolleyError volleyError);
    }

    @Override // android.widget.BaseAdapter, android.widget.Adapter
    public int getViewTypeCount() {
        return 4;
    }

    public a(Context context) {
        super(context, 0, new ArrayList());
    }

    public static CharSequence a(String str, String str2, int i) {
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(str);
        if (TextUtils.isEmpty(str2)) {
            return spannableStringBuilder;
        }
        String lowerCase = str.toLowerCase();
        for (String str3 : TextUtils.split(str2.toLowerCase(), "\\s")) {
            if (!TextUtils.isEmpty(str3)) {
                for (int iIndexOf = TextUtils.indexOf(lowerCase, str3); iIndexOf != -1; iIndexOf = TextUtils.indexOf(lowerCase, str3, iIndexOf + str3.length())) {
                    spannableStringBuilder.setSpan(new ForegroundColorSpan(i), iIndexOf, str3.length() + iIndexOf, 33);
                }
            }
        }
        return spannableStringBuilder;
    }

    public void a(ListView listView) {
        listView.setAdapter((ListAdapter) this);
        listView.setOnScrollListener(new AbsListView.OnScrollListener() { // from class: com.naver.glink.android.sdk.ui.articles.a.1
            @Override // android.widget.AbsListView.OnScrollListener
            public void onScrollStateChanged(AbsListView absListView, int i) {
            }

            @Override // android.widget.AbsListView.OnScrollListener
            public void onScroll(AbsListView absListView, int i, int i2, int i3) {
                if (a.this.k != 0 && i3 < i + i2 + 10) {
                    a.this.b();
                }
            }
        });
    }

    public void a(int i) {
        Request<Responses.ArticlesResponse> request = this.l;
        if (request != null) {
            request.cancel();
            this.l = null;
        }
        this.h = i;
        this.k = 0;
        this.j = null;
        this.m = null;
        c();
    }

    public void a(Menu menu, String str) {
        this.i = str;
        clear();
        if (!TextUtils.isEmpty(str)) {
            a(menu.getMenuId());
        }
        this.j = menu;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void b() {
        if (this.l != null || this.k == -1) {
            return;
        }
        c();
    }

    private void c() {
        if (this.h == -1) {
            return;
        }
        final int i = this.k + 1;
        Request<Responses.ArticlesResponse> requestB = b(i);
        this.l = requestB;
        requestB.execute((Activity) getContext(), new RequestListener<Responses.ArticlesResponse>() { // from class: com.naver.glink.android.sdk.ui.articles.a.2
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(Responses.ArticlesResponse articlesResponse) {
                if (i == 1) {
                    a.this.clear();
                    if (a.this.j == null) {
                        a.this.j = articlesResponse.menu;
                    }
                }
                a.this.addAll(articlesResponse.articles);
                a.this.m = articlesResponse;
                a aVar = a.this;
                aVar.k = aVar.a(articlesResponse) ? -1 : a.this.k + 1;
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onFinally(Responses.ArticlesResponse articlesResponse, VolleyError volleyError) {
                com.naver.glink.android.sdk.a.a.a().post(new b.a());
                if (a.this.n != null) {
                    a.this.n.a(i, articlesResponse, volleyError);
                }
                a.this.l = null;
            }
        });
    }

    private boolean d() {
        return !TextUtils.isEmpty(this.i);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean a(Responses.ArticlesResponse articlesResponse) {
        if (articlesResponse.articles.isEmpty()) {
            return true;
        }
        boolean zD = d();
        Responses.ArticlesResponse.MetaData metaData = articlesResponse.metadata;
        return zD ? metaData.isLastPage : metaData.isLast;
    }

    private Request<Responses.ArticlesResponse> b(int i) {
        if (d()) {
            if (com.naver.glink.android.sdk.c.f()) {
                return Requests.searchRequest(this.h, this.i, i, 20);
            }
            return GRequests.searchRequest(this.h, this.i, i, 20);
        }
        Responses.ArticlesResponse articlesResponse = this.m;
        int i2 = articlesResponse == null ? -1 : articlesResponse.metadata.lastArticleId;
        if (com.naver.glink.android.sdk.c.f()) {
            return Requests.articlesRequest(this.h, i2, 20);
        }
        return GRequests.articlesRequest(this.h, i2, 20);
    }

    public Menu a() {
        return this.j;
    }

    private boolean a(Article article) {
        return com.naver.glink.android.sdk.c.h().h < article.getMeasureInfosWidth(getContext()) + n.a(article.thumbnailImage == null ? 84.0f : 146.0f);
    }

    @Override // android.widget.BaseAdapter, android.widget.Adapter
    public int getItemViewType(int i) {
        Article item = getItem(i);
        return item.thumbnailImage == null ? a(item) ? 2 : 0 : a(item) ? 3 : 1;
    }

    @Override // android.widget.ArrayAdapter, android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        int itemViewType = getItemViewType(i);
        if (view == null) {
            view = LayoutInflater.from(getContext()).inflate(R.layout.item_articles_article, viewGroup, false);
            if (com.naver.glink.android.sdk.c.c()) {
                view.findViewById(R.id.right_thumbnail_view_stub).setVisibility(0);
            } else {
                view.findViewById(R.id.left_thumbnail_view_stub).setVisibility(0);
            }
            if (itemViewType == 0 || itemViewType == 1) {
                view.findViewById(R.id.infos_view_stub).setVisibility(0);
            } else if (itemViewType == 2 || itemViewType == 3) {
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
        articleViewHolder.a(getContext(), (Article) getItem(i), ArticleViewHolder.Type.ARTICLES, this.i);
        a(i, view);
        return view;
    }

    private void a(int i, View view) {
        view.setPadding(view.getPaddingLeft(), view.getPaddingTop(), view.getPaddingLeft(), i == getCount() + (-1) ? n.a(5.0f) : 0);
    }

    public void a(InterfaceC0082a interfaceC0082a) {
        this.n = interfaceC0082a;
    }

    private Article c(int i) {
        for (int i2 = 0; i2 < getCount(); i2++) {
            Article item = getItem(i2);
            if (item.articleId == i) {
                return item;
            }
        }
        return null;
    }

    @Subscribe
    public void a(b.a aVar) {
        Article articleC = c(aVar.f256a);
        if (articleC == null) {
            return;
        }
        remove(articleC);
        notifyDataSetChanged();
    }

    @Subscribe
    public void a(d.a aVar) {
        if (this.h == aVar.f512a.menuId || this.h == 0) {
            a(this.h);
        }
    }

    /* JADX WARN: Multi-variable type inference failed */
    @Subscribe
    public void a(c.b bVar) {
        Article articleC;
        if (bVar.c == null || !bVar.c.success || (articleC = c(bVar.f266a.articleId)) == null) {
            return;
        }
        articleC.commentCount = ((CommentRequests.CommentPostResponse.Result) bVar.c.result).count.total;
        notifyDataSetChanged();
    }

    /* JADX WARN: Multi-variable type inference failed */
    @Subscribe
    public void a(c.a aVar) {
        Article articleC;
        if (aVar.b == null || !aVar.b.success || (articleC = c(aVar.f265a)) == null) {
            return;
        }
        articleC.commentCount = ((CommentRequests.CommentPostResponse.Result) aVar.b.result).count.total;
        notifyDataSetChanged();
    }

    @Subscribe
    public void a(ArticleFragment.a aVar) {
        Article articleC = c(aVar.f197a);
        if (articleC == null) {
            return;
        }
        articleC.likeCount = aVar.b;
        articleC.likeIt = aVar.c;
        notifyDataSetChanged();
    }
}
