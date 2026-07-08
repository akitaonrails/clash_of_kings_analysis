package com.naver.glink.android.sdk.ui;

import android.content.Context;
import android.content.DialogInterface;
import android.graphics.Bitmap;
import android.os.Bundle;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.AdapterView;
import android.widget.BaseAdapter;
import android.widget.ImageView;
import android.widget.ListAdapter;
import android.widget.ListView;
import android.widget.RelativeLayout;
import android.widget.TextView;
import androidx.core.content.ContextCompat;
import androidx.core.graphics.drawable.RoundedBitmapDrawable;
import androidx.core.graphics.drawable.RoundedBitmapDrawableFactory;
import androidx.core.util.Pair;
import com.android.volley.VolleyError;
import com.bumptech.glide.Glide;
import com.bumptech.glide.request.target.BitmapImageViewTarget;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.j;
import com.naver.glink.android.sdk.a.n;
import com.naver.glink.android.sdk.api.CacheRequests;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.api.listener.RequestListener;
import com.naver.glink.android.sdk.api.request.GRequests;
import com.naver.glink.android.sdk.api.request.Requests;
import com.naver.glink.android.sdk.model.BaseModel;
import com.naver.glink.android.sdk.model.Menu;
import com.naver.glink.android.sdk.ui.ItemsDialogFragment;
import com.naver.glink.android.sdk.ui.a;
import com.naver.glink.android.sdk.ui.a.g;
import com.naver.glink.android.sdk.ui.tabs.Tab;
import com.squareup.otto.Subscribe;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: compiled from: MenusFragment.java */
/* JADX INFO: loaded from: classes5.dex */
public class c extends com.naver.glink.android.sdk.ui.a.a {
    private ListView b;
    private b c;

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private int f312a = -1;
    private AdapterView.OnItemClickListener d = new AdapterView.OnItemClickListener() { // from class: com.naver.glink.android.sdk.ui.c.1
        @Override // android.widget.AdapterView.OnItemClickListener
        public void onItemClick(AdapterView<?> adapterView, View view, int i, long j) {
            if (c.this.b.getItemAtPosition(i) instanceof Menu) {
                Menu menu = (Menu) c.this.b.getItemAtPosition(i);
                c.this.a(menu.getMenuId());
                c.this.a(new a(menu));
            }
        }
    };

    public static c a() {
        c cVar = new c();
        cVar.setArguments(new Bundle());
        return cVar;
    }

    @Override // android.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        return layoutInflater.inflate(R.layout.fragment_menus, viewGroup, false);
    }

    @Override // com.naver.glink.android.sdk.ui.a.a, android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        ListView listView = (ListView) view.findViewById(R.id.menus_list_view);
        this.b = listView;
        listView.setOnItemClickListener(this.d);
        if (com.naver.glink.android.sdk.c.b()) {
            this.b.addHeaderView(n.a(getActivity(), this.b, n.a(10.0f), android.R.color.transparent));
        }
        this.b.addFooterView(n.a(getActivity(), this.b, n.a(10.0f), android.R.color.transparent));
        b bVar = new b(getActivity());
        this.c = bVar;
        this.b.setAdapter((ListAdapter) bVar);
    }

    @Override // com.naver.glink.android.sdk.ui.a.a, android.app.Fragment
    public void onResume() {
        super.onResume();
        b();
    }

    @Override // com.naver.glink.android.sdk.ui.a.a, com.naver.glink.android.sdk.ui.a.e
    public void b() {
        CacheRequests.loadCafeResponse(getActivity(), new RequestListener<Responses.CafeResponse>() { // from class: com.naver.glink.android.sdk.ui.c.2
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(Responses.CafeResponse cafeResponse) {
                c.this.h();
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onFailure(Responses.CafeResponse cafeResponse, VolleyError volleyError) {
                c.this.a((Response) cafeResponse);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void h() {
        this.c.a();
        if (com.naver.glink.android.sdk.c.c()) {
            this.c.a(CacheRequests.getCafeResponse());
        } else {
            a(getView(), CacheRequests.getCafeResponse());
        }
        com.naver.glink.android.sdk.ui.tabs.b.i();
        (com.naver.glink.android.sdk.c.f() ? Requests.menusRequest(false) : GRequests.menusRequest(false)).execute(getActivity(), new RequestListener<Responses.MenusResponse>() { // from class: com.naver.glink.android.sdk.ui.c.3
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(Responses.MenusResponse menusResponse) {
                c.this.c();
                c.this.c.a(menusResponse);
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onFailure(Responses.MenusResponse menusResponse, VolleyError volleyError) {
                c.this.a((Response) menusResponse);
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: b, reason: merged with bridge method [inline-methods] */
            public void onFinally(Responses.MenusResponse menusResponse, VolleyError volleyError) {
                super.onFinally(menusResponse, volleyError);
                com.naver.glink.android.sdk.ui.tabs.b.j();
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(View view, Responses.CafeResponse cafeResponse) {
        ImageView imageView = (ImageView) view.findViewById(R.id.cafe_background_img);
        View viewFindViewById = view.findViewById(R.id.cafe_background_img_dimmed);
        View viewFindViewById2 = view.findViewById(R.id.thumbnail_image);
        ImageView imageView2 = (ImageView) view.findViewById(R.id.cafe_icon_img);
        ImageView imageView3 = (ImageView) view.findViewById(R.id.cafe_icon_img_stroke);
        TextView textView = (TextView) view.findViewById(R.id.cafe_name);
        TextView textView2 = (TextView) view.findViewById(R.id.cafe_member_count);
        final TextView textView3 = (TextView) view.findViewById(R.id.channels_button);
        ((RelativeLayout.LayoutParams) viewFindViewById2.getLayoutParams()).setMargins(n.a(22.0f), (int) (n.a(48.0f) * com.naver.glink.android.sdk.c.h().e), 0, 0);
        com.naver.glink.android.sdk.c.h().a(imageView, -1, 88);
        com.naver.glink.android.sdk.c.h().a(viewFindViewById, -1, 88);
        com.naver.glink.android.sdk.c.h().a(viewFindViewById2, 64, 64);
        com.naver.glink.android.sdk.c.h().a(imageView2, 62, 62);
        com.naver.glink.android.sdk.c.h().a(imageView3, 64, 64);
        BitmapImageViewTarget bitmapImageViewTarget = new BitmapImageViewTarget(imageView2) { // from class: com.naver.glink.android.sdk.ui.c.4
            /* JADX INFO: Access modifiers changed from: protected */
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // com.bumptech.glide.request.target.BitmapImageViewTarget, com.bumptech.glide.request.target.ImageViewTarget
            public void setResource(Bitmap bitmap) {
                if (c.this.isAdded()) {
                    RoundedBitmapDrawable roundedBitmapDrawableCreate = RoundedBitmapDrawableFactory.create(c.this.getResources(), bitmap);
                    roundedBitmapDrawableCreate.setCornerRadius((int) (n.a(19.0f) * com.naver.glink.android.sdk.c.h().e));
                    setDrawable(roundedBitmapDrawableCreate);
                }
            }
        };
        if (TextUtils.isEmpty(cafeResponse.iconImageUrl)) {
            Glide.with(getActivity()).load(Integer.valueOf(R.drawable.gl_img_cafeprofile_none)).asBitmap().fitCenter().into(bitmapImageViewTarget);
        } else {
            Glide.with(getActivity()).load(cafeResponse.iconImageUrl).asBitmap().fitCenter().into(bitmapImageViewTarget);
        }
        if (TextUtils.isEmpty(cafeResponse.topCoverImageUrl)) {
            imageView.setImageBitmap(null);
            imageView.setBackgroundColor(ContextCompat.getColor(getActivity(), R.color.white1));
        } else {
            Glide.with(getActivity()).load(cafeResponse.topCoverImageUrl).asBitmap().into(imageView);
        }
        textView.setText(cafeResponse.cafeName);
        boolean z = true;
        textView2.setText(getString(R.string.member_count_format, new Object[]{Integer.valueOf(cafeResponse.memberCount)}));
        if (com.naver.glink.android.sdk.c.d().e()) {
            textView3.setVisibility(0);
            textView3.setOnClickListener(new j() { // from class: com.naver.glink.android.sdk.ui.c.5
                @Override // com.naver.glink.android.sdk.a.j
                public void a(View view2) {
                    c.this.i();
                }
            });
            CacheRequests.forChannelsRequest.execute(getActivity(), new RequestListener<Responses.CafeResponse>(z) { // from class: com.naver.glink.android.sdk.ui.c.6
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onSuccess(Responses.CafeResponse cafeResponse2) {
                    Responses.Channel channelByChannelCode = cafeResponse2.getChannelByChannelCode(com.naver.glink.android.sdk.c.d().a());
                    if (channelByChannelCode != null) {
                        textView3.setText("CH. " + channelByChannelCode.language);
                    }
                }
            });
            return;
        }
        textView3.setVisibility(4);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void i() {
        CacheRequests.forChannelsRequest.execute(getActivity(), new RequestListener<Responses.CafeResponse>(true) { // from class: com.naver.glink.android.sdk.ui.c.7
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(Responses.CafeResponse cafeResponse) {
                ArrayList arrayList = new ArrayList();
                int iIndexOf = -1;
                for (Responses.Channel channel : cafeResponse.getChannels()) {
                    arrayList.add(channel.language);
                    if (TextUtils.equals(channel.langCode, com.naver.glink.android.sdk.c.d().a())) {
                        iIndexOf = cafeResponse.getChannels().indexOf(channel);
                    }
                }
                ItemsDialogFragment.newInstance(com.naver.glink.android.sdk.c.a(R.string.select_channel_title), arrayList, iIndexOf).show(c.this.getFragmentManager(), ItemsDialogFragment.CHANNELS_DIALOG_TAG);
            }
        });
    }

    @Subscribe
    public void a(final ItemsDialogFragment.ItemClickedEvent itemClickedEvent) {
        if (TextUtils.equals(itemClickedEvent.tag, ItemsDialogFragment.CHANNELS_DIALOG_TAG)) {
            CacheRequests.forChannelsRequest.execute(getActivity(), new RequestListener<Responses.CafeResponse>(true) { // from class: com.naver.glink.android.sdk.ui.c.8
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onSuccess(final Responses.CafeResponse cafeResponse) {
                    com.naver.glink.android.sdk.ui.a.a(c.this.getFragmentManager(), c.this.getString(R.string.menu_change_channel), c.this.getString(R.string.confirm), c.this.getString(R.string.cancel), new a.AbstractDialogInterfaceOnClickListenerC0079a() { // from class: com.naver.glink.android.sdk.ui.c.8.1
                        @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a
                        public void a(DialogInterface dialogInterface, int i) {
                            g.a(c.this.getActivity(), (CharSequence) null);
                            Responses.Channel channel = cafeResponse.getChannels().get(itemClickedEvent.which);
                            if (!TextUtils.equals(channel.getLangCode(), com.naver.glink.android.sdk.c.d().a())) {
                                c.this.a(channel);
                            } else {
                                g.a();
                            }
                        }

                        @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a
                        public void b(DialogInterface dialogInterface, int i) {
                            g.a();
                        }
                    });
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(Responses.Channel channel) {
        CacheRequests.loadCafeResponse(getActivity(), channel.getLangCode(), new RequestListener<Responses.CafeResponse>() { // from class: com.naver.glink.android.sdk.ui.c.9
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(Responses.CafeResponse cafeResponse) {
                com.naver.glink.android.sdk.ui.tabs.b.b(com.naver.glink.android.sdk.ui.tabs.b.a((List<Tab.Type>) Arrays.asList(Tab.Type.HOME, Tab.Type.NOTICE, Tab.Type.EVENT, Tab.Type.PROFILE)));
                c.this.a(-1);
                c.this.b();
                com.naver.glink.android.sdk.ui.tabs.b.k();
                g.a();
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onFailure(Responses.CafeResponse cafeResponse, VolleyError volleyError) {
                Response.showErrorToast(c.this.getActivity(), cafeResponse);
                g.a();
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: b, reason: merged with bridge method [inline-methods] */
            public void onFinally(Responses.CafeResponse cafeResponse, VolleyError volleyError) {
                super.onFinally(cafeResponse, volleyError);
                g.a();
            }
        });
    }

    public void a(int i) {
        this.f312a = i;
        b bVar = this.c;
        if (bVar != null) {
            bVar.notifyDataSetChanged();
        }
    }

    /* JADX INFO: compiled from: MenusFragment.java */
    public static class a extends BaseModel {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        public final Menu f323a;

        a(Menu menu) {
            this.f323a = menu;
        }
    }

    /* JADX INFO: compiled from: MenusFragment.java */
    private class b extends BaseAdapter {
        private static final int b = 0;
        private static final int c = 1;
        private Context d;
        private List<Pair<Integer, Object>> e = new ArrayList();

        @Override // android.widget.Adapter
        public long getItemId(int i) {
            return i;
        }

        @Override // android.widget.BaseAdapter, android.widget.Adapter
        public int getViewTypeCount() {
            return 2;
        }

        b(Context context) {
            this.d = context;
        }

        void a(Responses.CafeResponse cafeResponse) {
            this.e.add(new Pair<>(0, cafeResponse));
        }

        void a(Responses.MenusResponse menusResponse) {
            this.e.add(new Pair<>(1, Menu.allMenu(menusResponse.metadata.allPosts)));
            Iterator<Menu> it = menusResponse.menus.iterator();
            while (it.hasNext()) {
                this.e.add(new Pair<>(1, it.next()));
            }
            notifyDataSetChanged();
        }

        public void a() {
            this.e.clear();
            notifyDataSetChanged();
        }

        @Override // android.widget.Adapter
        public int getCount() {
            return this.e.size();
        }

        @Override // android.widget.Adapter
        public Object getItem(int i) {
            return this.e.get(i).second;
        }

        @Override // android.widget.BaseAdapter, android.widget.Adapter
        public int getItemViewType(int i) {
            return this.e.get(i).first.intValue();
        }

        @Override // android.widget.Adapter
        public View getView(int i, View view, ViewGroup viewGroup) {
            int itemViewType = getItemViewType(i);
            if (itemViewType == 0) {
                if (view == null) {
                    view = LayoutInflater.from(this.d).inflate(R.layout.item_menus_cafe_infos, viewGroup, false);
                }
                c.this.a(view, (Responses.CafeResponse) getItem(i));
                return view;
            }
            if (itemViewType == 1) {
                if (view == null) {
                    view = LayoutInflater.from(this.d).inflate(R.layout.item_menus_menu, viewGroup, false);
                    view.setPadding(n.a(24.0f, 18.0f), 0, n.a(16.0f, 18.0f), 0);
                    com.naver.glink.android.sdk.c.e().c(view);
                }
                C0084c c0084c = (C0084c) view.getTag();
                if (c0084c == null) {
                    c0084c = new C0084c();
                    c0084c.f325a = (TextView) view.findViewById(R.id.name);
                    c0084c.b = (ImageView) view.findViewById(R.id.new_image);
                    com.naver.glink.android.sdk.c.h().a(c0084c.b, 11, 11);
                    view.setTag(c0084c);
                    if (viewGroup.getWidth() > n.a(60.0f) * 2) {
                        c0084c.f325a.setMaxWidth(viewGroup.getWidth() - n.a(60.0f));
                    }
                }
                Menu menu = (Menu) getItem(i);
                a(i, view);
                view.setActivated(menu.getMenuId() == c.this.f312a);
                c0084c.f325a.setText(menu.getMenuName());
                c0084c.f325a.setHorizontallyScrolling(true);
                c0084c.b.setVisibility(menu.isHasNewArticle() ? 0 : 8);
                return view;
            }
            throw new IllegalStateException(itemViewType + ": 지원하지 않는 type 입니다.");
        }

        private void a(int i, View view) {
            int iA = n.a(8.0f, 2.0f);
            int i2 = i == 0 ? iA : 0;
            if (i != getCount() - 1) {
                iA = 0;
            }
            n.a(view, -1, i2, -1, iA);
        }
    }

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.c$c, reason: collision with other inner class name */
    /* JADX INFO: compiled from: MenusFragment.java */
    static class C0084c {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        TextView f325a;
        ImageView b;

        C0084c() {
        }
    }
}
