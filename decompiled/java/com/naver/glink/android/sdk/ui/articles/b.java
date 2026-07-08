package com.naver.glink.android.sdk.ui.articles;

import android.content.DialogInterface;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ListView;
import android.widget.TextView;
import androidx.swiperefreshlayout.widget.SwipeRefreshLayout;
import com.android.volley.VolleyError;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.n;
import com.naver.glink.android.sdk.api.CacheRequests;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.api.listener.RequestListener;
import com.naver.glink.android.sdk.model.Article;
import com.naver.glink.android.sdk.model.Menu;
import com.naver.glink.android.sdk.ui.a;
import com.naver.glink.android.sdk.ui.articles.a;
import com.naver.glink.android.sdk.ui.tabs.Tab;
import com.naver.glink.android.sdk.ui.write.d;
import com.naver.glink.android.sdk.ui.write.model.WritingArticle;
import com.squareup.otto.Subscribe;

/* JADX INFO: compiled from: ArticlesFragment.java */
/* JADX INFO: loaded from: classes5.dex */
public class b extends com.naver.glink.android.sdk.ui.a.c {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final String f271a = "com.naver.glink.ARG_TAB_TYPE";
    private static final String b = "com.naver.glink.ARG_MENU_ID";
    private Tab.Type c;
    private int d;
    private com.naver.glink.android.sdk.ui.articles.a e;
    private View f;
    private SwipeRefreshLayout g;
    private View.OnClickListener h = new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.articles.b.1
        @Override // android.view.View.OnClickListener
        public void onClick(View view) {
            if (b.this.e.a() != null) {
                com.naver.glink.android.sdk.ui.tabs.b.a(b.this.e.a());
            }
        }
    };

    /* JADX INFO: compiled from: ArticlesFragment.java */
    public static class a {
    }

    public static b a(Tab.Type type) {
        return a(type, -1);
    }

    public static b a(Tab.Type type, int i) {
        b bVar = new b();
        Bundle bundle = new Bundle();
        bundle.putSerializable(f271a, type);
        bundle.putInt(b, i);
        bVar.setArguments(bundle);
        return bVar;
    }

    @Override // android.app.Fragment
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        if (getArguments() != null) {
            this.c = (Tab.Type) getArguments().get(f271a);
            this.d = getArguments().getInt(b);
        }
    }

    @Override // android.app.ListFragment, android.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        return layoutInflater.inflate(R.layout.fragment_articles, viewGroup, false);
    }

    @Override // com.naver.glink.android.sdk.ui.a.c, android.app.ListFragment, android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        if (com.naver.glink.android.sdk.c.b()) {
            view.findViewById(R.id.header_for_portrait).setVisibility(8);
            this.f = LayoutInflater.from(getActivity()).inflate(R.layout.item_articles_header, (ViewGroup) getListView(), false);
            getListView().addHeaderView(this.f);
        } else {
            this.f = view.findViewById(R.id.header_for_portrait);
        }
        com.naver.glink.android.sdk.ui.articles.a aVar = new com.naver.glink.android.sdk.ui.articles.a(getActivity());
        this.e = aVar;
        aVar.a(new a.InterfaceC0082a() { // from class: com.naver.glink.android.sdk.ui.articles.b.2
            @Override // com.naver.glink.android.sdk.ui.articles.a.InterfaceC0082a
            public void a(int i, Responses.ArticlesResponse articlesResponse, VolleyError volleyError) {
                if ((articlesResponse != null && articlesResponse.getError() != null) || volleyError != null) {
                    b.this.a((Response) articlesResponse);
                    return;
                }
                b.this.h();
                if (i == 1) {
                    b.this.a(articlesResponse.menu);
                    b.this.f.setVisibility(articlesResponse.articles.size() > 0 ? 0 : 8);
                }
                b.this.getListView().setVisibility(0);
                b.this.g.setRefreshing(false);
            }
        });
        this.e.a(getListView());
        b(R.drawable.gl_ls_icon_warningbic, R.string.empty_articles_message);
        getListView().getEmptyView().setVisibility(4);
        SwipeRefreshLayout swipeRefreshLayout = (SwipeRefreshLayout) view.findViewById(R.id.swipe_refresh_layout);
        this.g = swipeRefreshLayout;
        swipeRefreshLayout.setColorSchemeColors(com.naver.glink.android.sdk.c.e().b);
        this.g.setOnRefreshListener(new SwipeRefreshLayout.OnRefreshListener() { // from class: com.naver.glink.android.sdk.ui.articles.b.3
            @Override // androidx.swiperefreshlayout.widget.SwipeRefreshLayout.OnRefreshListener
            public void onRefresh() {
                b.this.getListView().clearChoices();
                b.this.e.a(b.this.d);
            }
        });
        View viewFindViewById = view.findViewById(R.id.article_write);
        if (this.c.equals(Tab.Type.MENU)) {
            com.naver.glink.android.sdk.c.e().a(viewFindViewById, R.drawable.gl_btn_flwrite);
            viewFindViewById.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.articles.b.4
                @Override // android.view.View.OnClickListener
                public void onClick(View view2) {
                    b.this.a();
                }
            });
        } else {
            viewFindViewById.setVisibility(8);
        }
        View viewFindViewById2 = view.findViewById(R.id.back);
        viewFindViewById2.setVisibility(8);
        viewFindViewById2.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.articles.b.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                com.naver.glink.android.sdk.ui.tabs.b.d();
            }
        });
        View viewFindViewById3 = view.findViewById(R.id.search);
        com.naver.glink.android.sdk.c.e().a(viewFindViewById3, R.drawable.gl_btn_flsearch);
        viewFindViewById3.setVisibility(0);
        viewFindViewById3.setOnClickListener(this.h);
    }

    @Override // com.naver.glink.android.sdk.ui.a.c, android.app.Fragment
    public void onResume() {
        super.onResume();
        com.naver.glink.android.sdk.a.a.a().register(this.e);
        a(this.d);
    }

    @Override // com.naver.glink.android.sdk.ui.a.c, android.app.Fragment
    public void onPause() {
        super.onPause();
        com.naver.glink.android.sdk.a.a.a().unregister(this.e);
    }

    @Override // android.app.ListFragment
    public void onListItemClick(ListView listView, View view, int i, long j) {
        if (listView.getItemAtPosition(i) instanceof Article) {
            com.naver.glink.android.sdk.ui.tabs.b.a(((Article) listView.getItemAtPosition(i)).articleId);
        }
    }

    public void a(int i) {
        if (this.e.getCount() <= 0 || this.d != i) {
            this.d = i;
            b();
        }
    }

    @Override // com.naver.glink.android.sdk.ui.a.c, com.naver.glink.android.sdk.ui.a.e
    public void b() {
        if (getView() == null) {
            return;
        }
        CacheRequests.loadCafeResponse(getActivity(), new RequestListener<Responses.CafeResponse>() { // from class: com.naver.glink.android.sdk.ui.articles.b.6
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(Responses.CafeResponse cafeResponse) {
                if (b.this.c == Tab.Type.NOTICE) {
                    b.this.d = cafeResponse.noticeMenuId;
                }
                if (b.this.c == Tab.Type.EVENT) {
                    b.this.d = cafeResponse.eventMenuId;
                }
                if (b.this.d != -1) {
                    b.this.f.setVisibility(8);
                    b.this.getListView().setVisibility(8);
                    b.this.getListView().getEmptyView().setVisibility(8);
                    com.naver.glink.android.sdk.ui.tabs.b.i();
                    b.this.e.a(b.this.d);
                    return;
                }
                b.this.b(R.string.no_menu_setting_message);
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onFailure(Responses.CafeResponse cafeResponse, VolleyError volleyError) {
                b.this.a((Response) cafeResponse);
            }
        });
    }

    @Subscribe
    public void a(a aVar) {
        com.naver.glink.android.sdk.ui.tabs.b.j();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(Menu menu) {
        if (menu == null) {
            return;
        }
        a(this.f, menu);
        a(getListView().getEmptyView().findViewById(R.id.empty_header_for_portrait), menu);
    }

    private void a(View view, Menu menu) {
        int iA = n.a(24.0f, 18.0f);
        view.setPadding(iA, iA, iA, 0);
        TextView textView = (TextView) view.findViewById(R.id.menu_name);
        textView.setTextSize(1, com.naver.glink.android.sdk.c.b() ? 20.0f : 16.0f);
        if (textView != null) {
            textView.setText(menu.getMenuName());
        }
        View viewFindViewById = view.findViewById(R.id.search_for_header);
        viewFindViewById.setVisibility(8);
        viewFindViewById.setOnClickListener(this.h);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a() {
        int i = this.d;
        if (i == 0) {
            i = -1;
        }
        d dVarA = d.a(WritingArticle.a(i, -1).a());
        dVarA.a(new d.InterfaceC0099d() { // from class: com.naver.glink.android.sdk.ui.articles.b.7
            @Override // com.naver.glink.android.sdk.ui.write.d.InterfaceC0099d
            public void a(Responses.WriteArticleResponse writeArticleResponse, VolleyError volleyError) {
                if (writeArticleResponse == null || writeArticleResponse.getError() == null) {
                    com.naver.glink.android.sdk.ui.a.a(b.this.getFragmentManager(), b.this.getString(R.string.internet_not_connected_error));
                } else if (writeArticleResponse.getError().isNeedJoinError()) {
                    com.naver.glink.android.sdk.ui.a.a(b.this.getFragmentManager(), writeArticleResponse.getError().errorMessage, new a.AbstractDialogInterfaceOnClickListenerC0079a() { // from class: com.naver.glink.android.sdk.ui.articles.b.7.1
                        @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a
                        public void a(DialogInterface dialogInterface, int i2) {
                            com.naver.glink.android.sdk.ui.tabs.b.a(Tab.Type.PROFILE);
                        }
                    });
                    com.naver.glink.android.sdk.ui.a.b.a(b.this.getActivity());
                } else {
                    com.naver.glink.android.sdk.ui.a.b(b.this.getFragmentManager(), writeArticleResponse.getError().errorMessage, new a.AbstractDialogInterfaceOnClickListenerC0079a() { // from class: com.naver.glink.android.sdk.ui.articles.b.7.2
                        @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a, android.content.DialogInterface.OnClickListener
                        public void onClick(DialogInterface dialogInterface, int i2) {
                            com.naver.glink.android.sdk.ui.a.b.a(b.this.getActivity());
                        }
                    });
                }
            }
        });
        com.naver.glink.android.sdk.ui.a.b.a(getActivity(), dVarA);
    }
}
