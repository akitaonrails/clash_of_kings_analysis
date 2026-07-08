package com.naver.glink.android.sdk.ui.tabs;

import android.app.FragmentTransaction;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.StartTo;
import com.naver.glink.android.sdk.a.n;
import com.naver.glink.android.sdk.api.CacheRequests;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.api.listener.RequestListener;
import com.naver.glink.android.sdk.c;
import com.naver.glink.android.sdk.ui.a.e;
import com.naver.glink.android.sdk.ui.c;
import com.naver.glink.android.sdk.ui.tabs.Tab;
import com.squareup.otto.Subscribe;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: compiled from: TabsFragment.java */
/* JADX INFO: loaded from: classes5.dex */
public class a extends com.naver.glink.android.sdk.ui.a.a {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public static final String f453a = "com.naver.glink.ARG_START_TO";
    private StartTo b;
    private Tab.Type c;
    private List<Tab> d;
    private ViewGroup e;
    private ProgressBar f;

    public static a a(StartTo startTo) {
        a aVar = new a();
        Bundle bundle = new Bundle();
        bundle.putParcelable(f453a, startTo);
        aVar.setArguments(bundle);
        return aVar;
    }

    @Override // android.app.Fragment
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        Bundle arguments = getArguments();
        if (arguments != null) {
            this.b = (StartTo) arguments.getParcelable(f453a);
        }
    }

    @Override // android.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        return layoutInflater.inflate(R.layout.fragment_tabs, viewGroup, false);
    }

    @Override // com.naver.glink.android.sdk.ui.a.a, android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        this.e = (ViewGroup) view.findViewById(R.id.tabs_view);
        this.f = (ProgressBar) view.findViewById(R.id.tab_progress);
        if (bundle != null) {
            c.g(getActivity());
        } else {
            a(this.e);
            b(this.b);
        }
    }

    @Override // com.naver.glink.android.sdk.ui.a.a, android.app.Fragment
    public void onResume() {
        super.onResume();
        j();
        a();
    }

    void a() {
        CacheRequests.loadCafeResponse(getActivity(), new RequestListener<Responses.CafeResponse>() { // from class: com.naver.glink.android.sdk.ui.tabs.a.1
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(Responses.CafeResponse cafeResponse) {
                Tab tabB = a.this.b(Tab.Type.NOTICE);
                if (tabB != null) {
                    tabB.c = cafeResponse.hasNewNoticeArticle;
                }
                Tab tabB2 = a.this.b(Tab.Type.EVENT);
                if (tabB2 != null) {
                    tabB2.c = cafeResponse.hasNewEventArticle;
                }
                a.this.k();
            }
        });
    }

    @Subscribe
    public void a(c.a aVar) {
        b.c(aVar.f323a.getMenuId());
    }

    private void b(StartTo startTo) {
        a(startTo.f93a);
        if (startTo.b != -1) {
            Tab tabB = b(Tab.Type.MENU);
            if (tabB != null && tabB.b != null) {
                ((com.naver.glink.android.sdk.ui.c) tabB.b).a(startTo.b);
            }
            b.c(startTo.b);
            return;
        }
        if (startTo.c != -1) {
            b.a(startTo.c);
        }
    }

    void a(List<Tab> list) {
        ArrayList arrayList = new ArrayList();
        FragmentTransaction fragmentTransactionBeginTransaction = getFragmentManager().beginTransaction();
        for (Tab tab : this.d) {
            Iterator<Tab> it = list.iterator();
            while (true) {
                if (it.hasNext()) {
                    Tab next = it.next();
                    if (next.f452a == tab.f452a) {
                        if (tab.d) {
                            fragmentTransactionBeginTransaction.remove(tab.b);
                        }
                        tab = next;
                    }
                }
            }
            arrayList.add(tab);
        }
        fragmentTransactionBeginTransaction.commit();
        this.d = Collections.unmodifiableList(arrayList);
    }

    private void a(ViewGroup viewGroup) {
        viewGroup.setBackgroundColor(com.naver.glink.android.sdk.c.e().c);
        this.d = b.a();
        ViewGroup.LayoutParams layoutParams = viewGroup.getLayoutParams();
        if (com.naver.glink.android.sdk.c.b()) {
            layoutParams.width = com.naver.glink.android.sdk.c.h().f;
        } else {
            layoutParams.height = com.naver.glink.android.sdk.c.h().g;
        }
        viewGroup.setLayoutParams(layoutParams);
        for (Tab tab : this.d) {
            View viewInflate = LayoutInflater.from(getActivity()).inflate(R.layout.item_tab, viewGroup, false);
            com.naver.glink.android.sdk.c.e().a(viewInflate);
            C0096a c0096a = new C0096a(tab.f452a, viewInflate);
            c0096a.a(tab);
            viewInflate.setTag(c0096a);
            viewGroup.addView(viewInflate, new LinearLayout.LayoutParams(com.naver.glink.android.sdk.c.h().f, com.naver.glink.android.sdk.c.h().g));
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void k() {
        for (int i = 0; i < this.e.getChildCount(); i++) {
            View childAt = this.e.getChildAt(i);
            if (childAt.getTag() instanceof C0096a) {
                C0096a c0096a = (C0096a) childAt.getTag();
                c0096a.a(b(c0096a.f455a));
            }
        }
    }

    public void a(Tab.Type type) {
        a(b(type));
    }

    private void a(Tab tab) {
        j();
        e();
        b.c();
        FragmentTransaction fragmentTransactionBeginTransaction = getFragmentManager().beginTransaction();
        for (Tab tab2 : this.d) {
            if (tab2.b != null) {
                if (tab2.equals(tab)) {
                    if (!tab2.d && getFragmentManager().findFragmentByTag(tab2.f452a.fragmentTag) == null) {
                        tab2.d = true;
                        fragmentTransactionBeginTransaction.add(R.id.tab_contents, tab2.b, tab2.f452a.fragmentTag);
                    } else {
                        fragmentTransactionBeginTransaction.show(tab2.b);
                    }
                } else if (getFragmentManager().findFragmentByTag(tab2.f452a.fragmentTag) != null) {
                    fragmentTransactionBeginTransaction.hide(tab2.b);
                }
            }
        }
        fragmentTransactionBeginTransaction.commitAllowingStateLoss();
        Tab tabB = b(this.c);
        if (tabB != null && (tabB.b instanceof e)) {
            ((e) tabB.b).g();
        }
        if (tab.b instanceof e) {
            ((e) tab.b).f();
        }
        this.c = tab.f452a;
        k();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public Tab b(Tab.Type type) {
        for (Tab tab : this.d) {
            if (tab.f452a == type) {
                return tab;
            }
        }
        return null;
    }

    public Tab.Type h() {
        return this.c;
    }

    void i() {
        ProgressBar progressBar = this.f;
        if (progressBar == null) {
            return;
        }
        progressBar.setVisibility(0);
    }

    void j() {
        ProgressBar progressBar = this.f;
        if (progressBar == null) {
            return;
        }
        progressBar.setVisibility(8);
    }

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.tabs.a$a, reason: collision with other inner class name */
    /* JADX INFO: compiled from: TabsFragment.java */
    private class C0096a {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        final Tab.Type f455a;
        final View b;
        final ImageView c;
        final ImageView d;

        C0096a(Tab.Type type, View view) {
            this.f455a = type;
            this.b = view;
            ImageView imageView = (ImageView) view.findViewById(R.id.image_view);
            this.c = imageView;
            com.naver.glink.android.sdk.c.h().a(imageView, 19, 19);
            ImageView imageView2 = (ImageView) view.findViewById(R.id.new_icon);
            this.d = imageView2;
            com.naver.glink.android.sdk.c.h().a(imageView2, 11, 11);
            if (com.naver.glink.android.sdk.c.b()) {
                n.a(imageView2, (List<Integer>) Arrays.asList(10, 11));
                n.a(imageView2, 0, n.a(7.0f), n.a(7.0f), 0);
            } else {
                n.a(imageView2, (List<Integer>) Arrays.asList(11, 12));
                n.a(imageView2, 0, 0, n.a(16.0f), n.a(8.0f));
            }
        }

        void a(final Tab tab) {
            Tab.Type type = tab.f452a;
            Tab.Type type2 = this.f455a;
            if (type != type2) {
                return;
            }
            this.b.setActivated(type2 == a.this.c);
            this.b.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.tabs.a.a.1
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    a.this.a(tab.f452a);
                }
            });
            this.c.setImageResource(tab.f452a.iconRes);
            this.d.setVisibility(tab.c ? 0 : 8);
        }
    }
}
