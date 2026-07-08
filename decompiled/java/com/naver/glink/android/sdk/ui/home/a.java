package com.naver.glink.android.sdk.ui.home;

import android.content.Context;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ArrayAdapter;
import android.widget.ListAdapter;
import android.widget.ListView;
import androidx.viewpager.widget.PagerAdapter;
import androidx.viewpager.widget.ViewPager;
import com.android.volley.VolleyError;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.n;
import com.naver.glink.android.sdk.api.CacheRequests;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.api.listener.RequestListener;
import com.naver.glink.android.sdk.api.request.GRequests;
import com.naver.glink.android.sdk.api.request.Requests;
import com.naver.glink.android.sdk.c;
import com.naver.glink.android.sdk.ui.home.AbsHomeBanner;
import com.naver.glink.android.sdk.ui.widget.viewpagerindicator.CirclePageIndicator;
import com.squareup.otto.Subscribe;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: compiled from: HomeFragment.java */
/* JADX INFO: loaded from: classes5.dex */
public class a extends com.naver.glink.android.sdk.ui.a.a {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private Responses.HomeResponse f358a;
    private ViewGroup b;
    private ViewGroup c;

    public static a a() {
        a aVar = new a();
        aVar.setArguments(new Bundle());
        return aVar;
    }

    @Override // android.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        return layoutInflater.inflate(R.layout.fragment_home, viewGroup, false);
    }

    @Override // com.naver.glink.android.sdk.ui.a.a, android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        this.b = (ViewGroup) view.findViewById(R.id.full_banners_layout);
        this.c = (ViewGroup) view.findViewById(R.id.main_and_banners_layout);
    }

    @Override // com.naver.glink.android.sdk.ui.a.a, android.app.Fragment
    public void onResume() {
        super.onResume();
        b();
    }

    @Override // com.naver.glink.android.sdk.ui.a.a, com.naver.glink.android.sdk.ui.a.e
    public void b() {
        CacheRequests.loadCafeResponse(getActivity(), new RequestListener<Responses.CafeResponse>() { // from class: com.naver.glink.android.sdk.ui.home.a.1
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(Responses.CafeResponse cafeResponse) {
                a.this.h();
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onFailure(Responses.CafeResponse cafeResponse, VolleyError volleyError) {
                a.this.a((Response) cafeResponse);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void h() {
        (c.f() ? Requests.homeRequest() : GRequests.homeRequest()).execute(getActivity(), new RequestListener<Responses.HomeResponse>() { // from class: com.naver.glink.android.sdk.ui.home.a.2
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(Responses.HomeResponse homeResponse) {
                a.this.c();
                a.this.a(homeResponse);
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onFailure(Responses.HomeResponse homeResponse, VolleyError volleyError) {
                a.this.a((Response) homeResponse);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(Responses.HomeResponse homeResponse) {
        this.f358a = homeResponse;
        int i = homeResponse.layout;
        if (i != 1) {
            if (i != 2) {
                switch (i) {
                }
            }
            this.b.setVisibility(8);
            this.c.setVisibility(0);
            b(this.c);
            return;
        }
        this.b.setVisibility(0);
        this.c.setVisibility(8);
        a(this.b);
    }

    private void a(ViewGroup viewGroup) {
        ViewPager viewPager = (ViewPager) viewGroup.findViewById(R.id.pager);
        viewPager.setAdapter(new b());
        if (viewPager.getAdapter().getCount() > 1) {
            CirclePageIndicator circlePageIndicator = (CirclePageIndicator) viewGroup.findViewById(R.id.indicator);
            n.a(circlePageIndicator, 0, 0, 0, n.a(8.0f, 18.0f));
            circlePageIndicator.setFillColor(c.e().b);
            circlePageIndicator.setViewPager(viewPager);
        }
    }

    private void b(ViewGroup viewGroup) {
        ListView listView = (ListView) viewGroup.findViewById(R.id.list_view);
        C0087a c0087a = new C0087a(getActivity());
        listView.setAdapter((ListAdapter) c0087a);
        View viewFindViewById = viewGroup.findViewById(R.id.main_banner);
        if (c.b()) {
            viewFindViewById.setVisibility(0);
            a(viewFindViewById, this.f358a.mains.get(0));
            c0087a.a(Collections.emptyList(), this.f358a.banners);
        } else {
            viewFindViewById.setVisibility(8);
            c0087a.a(this.f358a.mains, this.f358a.banners);
        }
    }

    private void a(View view, Responses.HomeResponse.HomeBanner homeBanner) {
        HomeBannerMainView homeBannerMainView = new HomeBannerMainView(getActivity());
        homeBannerMainView.a(getActivity().getLayoutInflater(), getActivity());
        homeBannerMainView.a(homeBanner, getActivity());
        ((ViewGroup) view).addView(homeBannerMainView);
    }

    private void a(Responses.HomeResponse.HomeBanner homeBanner) {
        if (homeBanner.mediaType == null) {
        }
        String str = homeBanner.mediaType;
        str.hashCode();
        switch (str) {
            case "A":
                com.naver.glink.android.sdk.ui.tabs.b.a(homeBanner.articleId);
                break;
            case "M":
                c(homeBanner.videoId);
                break;
            case "S":
                com.naver.glink.android.sdk.b.a(homeBanner.appScheme);
                break;
        }
    }

    @Subscribe
    public void a(AbsHomeBanner.a aVar) {
        a(aVar.f351a);
    }

    private void c(String str) {
        (c.f() ? Requests.playUrlRequest(str) : GRequests.playUrlRequest(str)).execute(getActivity(), new RequestListener<Responses.PlayUrlResponse>() { // from class: com.naver.glink.android.sdk.ui.home.a.3
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(Responses.PlayUrlResponse playUrlResponse) {
                if (playUrlResponse.success) {
                    a.this.b(playUrlResponse.playUrl);
                }
            }
        });
    }

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.home.a$a, reason: collision with other inner class name */
    /* JADX INFO: compiled from: HomeFragment.java */
    private class C0087a extends ArrayAdapter<C0088a> {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        static final int f362a = 0;
        static final int b = 1;

        @Override // android.widget.BaseAdapter, android.widget.Adapter
        public int getViewTypeCount() {
            return 2;
        }

        public C0087a(Context context) {
            super(context, 0, new ArrayList());
        }

        public void a(List<Responses.HomeResponse.HomeBanner> list, List<Responses.HomeResponse.HomeBanner> list2) {
            ArrayList arrayList = new ArrayList();
            Iterator<Responses.HomeResponse.HomeBanner> it = list.iterator();
            while (it.hasNext()) {
                arrayList.add(new C0088a(0, it.next()));
            }
            Iterator<Responses.HomeResponse.HomeBanner> it2 = list2.iterator();
            while (it2.hasNext()) {
                arrayList.add(new C0088a(1, it2.next()));
            }
            clear();
            addAll(arrayList);
        }

        @Override // android.widget.BaseAdapter, android.widget.Adapter
        public int getItemViewType(int i) {
            return getItem(i).f363a;
        }

        @Override // android.widget.ArrayAdapter, android.widget.Adapter
        public View getView(int i, View view, ViewGroup viewGroup) {
            int itemViewType = getItemViewType(i);
            if (itemViewType == 0) {
                return a(i, view, viewGroup);
            }
            if (itemViewType == 1) {
                return b(i, view, viewGroup);
            }
            throw new IllegalStateException("지원하지 않는 viewType 입니다.");
        }

        private View a(int i, View view, ViewGroup viewGroup) {
            View view2 = view;
            if (view == null) {
                HomeBannerMainView homeBannerMainView = new HomeBannerMainView(a.this.getActivity());
                homeBannerMainView.a(LayoutInflater.from(getContext()), a.this.getActivity());
                view2 = homeBannerMainView;
            }
            ((HomeBannerMainView) view2).a(getItem(i).b, a.this.getActivity());
            return view2;
        }

        private View b(int i, View view, ViewGroup viewGroup) {
            View view2 = view;
            if (view == null) {
                HomeBannerSmallView homeBannerSmallView = new HomeBannerSmallView(a.this.getActivity());
                homeBannerSmallView.a(LayoutInflater.from(getContext()), a.this.getActivity());
                view2 = homeBannerSmallView;
            }
            ((HomeBannerSmallView) view2).a(getItem(i).b, a.this.getActivity());
            return view2;
        }

        /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.home.a$a$a, reason: collision with other inner class name */
        /* JADX INFO: compiled from: HomeFragment.java */
        class C0088a {

            /* JADX INFO: renamed from: a, reason: collision with root package name */
            final int f363a;
            final Responses.HomeResponse.HomeBanner b;

            C0088a(int i, Responses.HomeResponse.HomeBanner homeBanner) {
                this.f363a = i;
                this.b = homeBanner;
            }
        }
    }

    /* JADX INFO: compiled from: HomeFragment.java */
    private class b extends PagerAdapter {
        @Override // androidx.viewpager.widget.PagerAdapter
        public boolean isViewFromObject(View view, Object obj) {
            return view == obj;
        }

        private b() {
        }

        @Override // androidx.viewpager.widget.PagerAdapter
        public int getCount() {
            return a.this.f358a.mains.size();
        }

        @Override // androidx.viewpager.widget.PagerAdapter
        public Object instantiateItem(ViewGroup viewGroup, int i) {
            HomeBannerFullView homeBannerFullView = new HomeBannerFullView(a.this.getActivity());
            homeBannerFullView.a(a.this.getActivity().getLayoutInflater(), a.this.getActivity());
            homeBannerFullView.a(a.this.f358a.mains.get(i), a.this.getActivity());
            viewGroup.addView(homeBannerFullView);
            return homeBannerFullView;
        }

        @Override // androidx.viewpager.widget.PagerAdapter
        public void destroyItem(ViewGroup viewGroup, int i, Object obj) {
            viewGroup.removeView((View) obj);
        }
    }
}
