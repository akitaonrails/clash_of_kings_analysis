package com.naver.glink.android.sdk.ui.profile;

import android.content.DialogInterface;
import android.graphics.Bitmap;
import android.os.Bundle;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.TextView;
import android.widget.Toast;
import androidx.core.graphics.drawable.RoundedBitmapDrawable;
import androidx.core.graphics.drawable.RoundedBitmapDrawableFactory;
import androidx.swiperefreshlayout.widget.SwipeRefreshLayout;
import com.android.volley.VolleyError;
import com.bumptech.glide.Glide;
import com.bumptech.glide.request.target.BitmapImageViewTarget;
import com.naver.glink.android.sdk.Glink;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.f;
import com.naver.glink.android.sdk.a.j;
import com.naver.glink.android.sdk.api.CacheRequests;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.api.listener.RequestListener;
import com.naver.glink.android.sdk.api.request.GRequests;
import com.naver.glink.android.sdk.api.request.Requests;
import com.naver.glink.android.sdk.ui.a;
import com.naver.glink.android.sdk.ui.profile.CafeInfoView;
import com.naver.glink.android.sdk.ui.profile.CafeJoinView;
import com.naver.glink.android.sdk.ui.profile.ProfileModifyDialogFragment;
import com.naver.glink.android.sdk.ui.tabs.Tab;
import java.util.ArrayList;

/* JADX INFO: compiled from: ProfileMainFragment.java */
/* JADX INFO: loaded from: classes5.dex */
public class c extends com.naver.glink.android.sdk.ui.a.a {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final String f415a = "com.naver.glink.ARG_SHORTCUT";
    private static final String b = "com.naver.glink.OTHERPROFILE";
    private static final String c = "com.naver.glink.OTHERPROFILE_ID";
    private static final String d = "com.naver.glink.ISWRITER";
    private static final String e = "-1";
    private Responses.MemberResponse A;
    private a B;
    private boolean f;
    private String g;
    private boolean h;
    private boolean i;
    private ViewGroup j;
    private View k;
    private View l;
    private CafeInfoView m;
    private CafeJoinView n;
    private SwipeRefreshLayout o;
    private ImageView p;
    private TextView q;
    private TextView r;
    private TextView s;
    private View t;
    private View u;
    private View v;
    private View w;
    private TextView x;
    private TextView y;
    private TextView z;

    /* JADX INFO: compiled from: ProfileMainFragment.java */
    public interface a {
        void a(Responses.JoinResponse joinResponse);
    }

    public static c a(boolean z) {
        return a(z, false, "-1", true);
    }

    public static c a(boolean z, boolean z2, String str, boolean z3) {
        c cVar = new c();
        Bundle bundle = new Bundle();
        bundle.putBoolean(f415a, z);
        bundle.putBoolean(b, z2);
        bundle.putString(c, str);
        bundle.putBoolean(d, z3);
        cVar.setArguments(bundle);
        return cVar;
    }

    @Override // android.app.Fragment
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        if (getArguments() != null) {
            this.f = getArguments().getBoolean(f415a);
            this.h = getArguments().getBoolean(b);
            this.g = getArguments().getString(c);
            this.i = getArguments().getBoolean(d);
        }
    }

    @Override // android.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        return layoutInflater.inflate(R.layout.fragment_profile_main, viewGroup, false);
    }

    @Override // com.naver.glink.android.sdk.ui.a.a, android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        this.j = (ViewGroup) view;
        View viewFindViewById = view.findViewById(R.id.profile_info_layout);
        this.k = viewFindViewById;
        viewFindViewById.setVisibility(8);
        View viewFindViewById2 = view.findViewById(R.id.profile_articles_layout);
        this.l = viewFindViewById2;
        viewFindViewById2.setVisibility(8);
        SwipeRefreshLayout swipeRefreshLayout = (SwipeRefreshLayout) view.findViewById(R.id.swipe_refresh_layout);
        this.o = swipeRefreshLayout;
        swipeRefreshLayout.setColorSchemeColors(com.naver.glink.android.sdk.c.e().b);
        this.o.setOnRefreshListener(new SwipeRefreshLayout.OnRefreshListener() { // from class: com.naver.glink.android.sdk.ui.profile.c.1
            @Override // androidx.swiperefreshlayout.widget.SwipeRefreshLayout.OnRefreshListener
            public void onRefresh() {
                c.this.b();
            }
        });
        View viewFindViewById3 = view.findViewById(R.id.back);
        viewFindViewById3.setVisibility(this.h ? 0 : 8);
        viewFindViewById3.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.profile.c.8
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                com.naver.glink.android.sdk.ui.tabs.b.d();
            }
        });
        view.findViewById(R.id.header_nickname_setting).setVisibility(this.h ? 8 : 0);
        View viewFindViewById4 = view.findViewById(R.id.header_mem_name_layout);
        viewFindViewById4.setOnClickListener(new j() { // from class: com.naver.glink.android.sdk.ui.profile.c.9
            @Override // com.naver.glink.android.sdk.a.j
            public void a(View view2) {
                c.this.i();
            }
        });
        viewFindViewById4.setClickable(!this.h);
        viewFindViewById4.setEnabled(!this.h);
        this.q = (TextView) view.findViewById(R.id.header_nickname);
        this.r = (TextView) view.findViewById(R.id.header_grade);
        this.s = (TextView) view.findViewById(R.id.header_visit);
        ImageView imageView = (ImageView) view.findViewById(R.id.profile_image);
        this.p = imageView;
        imageView.setOnClickListener(new j() { // from class: com.naver.glink.android.sdk.ui.profile.c.10
            @Override // com.naver.glink.android.sdk.a.j
            public void a(View view2) {
                if (c.this.getFragmentManager().findFragmentByTag("image") == null && c.this.A != null) {
                    StringBuilder sb = new StringBuilder();
                    if (!TextUtils.isEmpty(c.this.A.profileImage)) {
                        if (c.this.A.profileImage.indexOf("type") == -1) {
                            sb.append(c.this.A.profileImage);
                        } else {
                            sb.append((CharSequence) c.this.A.profileImage, 0, c.this.A.profileImage.indexOf("type"));
                            sb.append("type=ff960_960_q50");
                        }
                    } else {
                        sb.append("https://ssl.pstatic.net/static/m/cafe/plug/default/gl_desktop_profile_dimg.png");
                    }
                    ArrayList arrayList = new ArrayList();
                    arrayList.add(sb.toString());
                    c.this.getFragmentManager().beginTransaction().add(com.naver.glink.android.sdk.ui.widget.a.b.a(0, arrayList), "image").commit();
                }
            }
        });
        ImageView imageView2 = (ImageView) view.findViewById(R.id.copyright);
        imageView2.setOnClickListener(new j() { // from class: com.naver.glink.android.sdk.ui.profile.c.11
            @Override // com.naver.glink.android.sdk.a.j
            public void a(View view2) {
                com.naver.glink.android.sdk.c.l(c.this.getActivity());
            }
        });
        Glide.with(getActivity()).load("https://ssl.pstatic.net/static/m/cafe/plug/default/with_n_plug_a2.png").asBitmap().fitCenter().into(imageView2);
        this.w = view.findViewById(R.id.profile_articles_blank);
        this.t = view.findViewById(R.id.profile_articles_post_layout);
        this.u = view.findViewById(R.id.profile_articles_comment_layout);
        this.v = view.findViewById(R.id.profile_articles_like_layout);
        View viewFindViewById5 = view.findViewById(R.id.profile_articles_like_blank);
        this.t.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.profile.c.12
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                com.naver.glink.android.sdk.ui.tabs.b.a(c.this.h ? c.this.g : c.this.A.memberId, c.this.A.articleCount.write, c.this.A.articleCount.comment, c.this.A.articleCount.like, c.this.i, "W");
            }
        });
        this.u.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.profile.c.13
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                if (com.naver.glink.android.sdk.c.g() && c.this.A.articleCount.comment < 0) {
                    Toast.makeText(c.this.getActivity(), c.this.getString(R.string.under_construction), 0).show();
                } else {
                    com.naver.glink.android.sdk.ui.tabs.b.a(c.this.h ? c.this.g : c.this.A.memberId, c.this.A.articleCount.write, c.this.A.articleCount.comment, c.this.A.articleCount.like, c.this.i, b.e);
                }
            }
        });
        this.v.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.profile.c.14
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                com.naver.glink.android.sdk.ui.tabs.b.a(c.this.h ? c.this.g : c.this.A.memberId, c.this.A.articleCount.write, c.this.A.articleCount.comment, c.this.A.articleCount.like, c.this.i, b.f);
            }
        });
        com.naver.glink.android.sdk.c.e().d(view.findViewById(R.id.icon_post_go));
        com.naver.glink.android.sdk.c.e().d(view.findViewById(R.id.icon_comment_go));
        com.naver.glink.android.sdk.c.e().d(view.findViewById(R.id.icon_like_go));
        this.x = (TextView) view.findViewById(R.id.article_count);
        this.y = (TextView) view.findViewById(R.id.written_comment_count);
        this.z = (TextView) view.findViewById(R.id.like_article_count);
        this.x.setVisibility(8);
        this.y.setVisibility(8);
        this.z.setVisibility(8);
        a(view);
        CacheRequests.loadCafeResponse(getActivity(), new RequestListener<Responses.CafeResponse>() { // from class: com.naver.glink.android.sdk.ui.profile.c.15
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(Responses.CafeResponse cafeResponse) {
                c.this.b(false);
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onFailure(Responses.CafeResponse cafeResponse, VolleyError volleyError) {
                c.this.a((Response) cafeResponse);
            }
        });
        if (this.i) {
            viewFindViewById5.setVisibility(8);
            this.v.setClickable(true);
        } else {
            viewFindViewById5.setVisibility(0);
            this.v.setOnClickListener(null);
        }
    }

    private void a(View view) {
        View viewFindViewById = view.findViewById(R.id.profile_image_layout);
        View viewFindViewById2 = view.findViewById(R.id.profile_image_stroke);
        View viewFindViewById3 = view.findViewById(R.id.icon_post_profile);
        View viewFindViewById4 = view.findViewById(R.id.icon_comment_profile);
        View viewFindViewById5 = view.findViewById(R.id.icon_like_profile);
        View viewFindViewById6 = view.findViewById(R.id.copyright);
        com.naver.glink.android.sdk.c.h().a(this.p, 70, 70);
        com.naver.glink.android.sdk.c.h().a(viewFindViewById, 70, 70);
        com.naver.glink.android.sdk.c.h().a(viewFindViewById2, 70, 70);
        com.naver.glink.android.sdk.c.h().a(viewFindViewById3, 16, 16);
        com.naver.glink.android.sdk.c.h().a(viewFindViewById4, 16, 16);
        com.naver.glink.android.sdk.c.h().a(viewFindViewById5, 16, 16);
        com.naver.glink.android.sdk.c.h().a(viewFindViewById6, 38, 14);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void h() {
        if (this.j == null || this.m != null) {
            return;
        }
        this.m = new CafeInfoView(getActivity());
        ViewGroup.LayoutParams layoutParams = new ViewGroup.LayoutParams(-1, -1);
        layoutParams.width = -1;
        layoutParams.height = -1;
        this.m.setLayoutParams(layoutParams);
        this.m.setOnCafeInfoListener(new CafeInfoView.a() { // from class: com.naver.glink.android.sdk.ui.profile.c.2
            @Override // com.naver.glink.android.sdk.ui.profile.CafeInfoView.a
            public void a() {
                c.this.o.setVisibility(0);
                c.this.k.setVisibility(8);
                c.this.l.setVisibility(8);
                c.this.a();
                c.this.b();
            }
        });
        this.j.addView(this.m);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(Responses.MemberResponse memberResponse) {
        if (this.j == null || this.n != null) {
            return;
        }
        CafeJoinView cafeJoinView = new CafeJoinView(getActivity());
        this.n = cafeJoinView;
        cafeJoinView.a(getActivity(), memberResponse);
        this.n.a(getActivity(), this.n, CacheRequests.getCafeResponse(), isAdded());
        ViewGroup.LayoutParams layoutParams = new ViewGroup.LayoutParams(-1, -1);
        layoutParams.width = -1;
        layoutParams.height = -1;
        this.n.setLayoutParams(layoutParams);
        this.n.setCafeJoinListener(new AnonymousClass3());
        this.j.addView(this.n);
    }

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.profile.c$3, reason: invalid class name */
    /* JADX INFO: compiled from: ProfileMainFragment.java */
    class AnonymousClass3 implements CafeJoinView.a {
        AnonymousClass3() {
        }

        @Override // com.naver.glink.android.sdk.ui.profile.CafeJoinView.a
        public void a(Response response) {
            c.this.o.setVisibility(0);
            if (c.this.B != null) {
                c.this.B.a((Responses.JoinResponse) response);
            } else {
                c.this.b();
            }
            c.this.a();
            com.naver.glink.android.sdk.b.c();
        }

        @Override // com.naver.glink.android.sdk.ui.profile.CafeJoinView.a
        public void b(Response response) {
            com.naver.glink.android.sdk.ui.a.a(c.this.getFragmentManager(), response.getError().errorMessage);
        }

        @Override // com.naver.glink.android.sdk.ui.profile.CafeJoinView.a
        public void a() {
            com.naver.glink.android.sdk.ui.a.a(c.this.getFragmentManager(), c.this.getString(R.string.logout_confirm_message), new a.AbstractDialogInterfaceOnClickListenerC0079a() { // from class: com.naver.glink.android.sdk.ui.profile.c.3.1
                @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a
                public void a(DialogInterface dialogInterface, int i) {
                    com.naver.glink.android.sdk.login.a.a(c.this.getActivity());
                    if (com.naver.glink.android.sdk.ui.a.b.a()) {
                        c.this.getActivity().runOnUiThread(new Runnable() { // from class: com.naver.glink.android.sdk.ui.profile.c.3.1.1
                            @Override // java.lang.Runnable
                            public void run() {
                                com.naver.glink.android.sdk.c.g(c.this.getActivity());
                            }
                        });
                        return;
                    }
                    com.naver.glink.android.sdk.ui.tabs.b.a(Tab.Type.HOME);
                    Toast.makeText(c.this.getActivity(), c.this.getString(R.string.logout_complete_message), 0).show();
                    if (c.this.n != null) {
                        c.this.j.removeView(c.this.n);
                    }
                    c.this.n = null;
                }
            });
        }
    }

    public void a() {
        CafeInfoView cafeInfoView = this.m;
        if (cafeInfoView != null) {
            this.j.removeView(cafeInfoView);
            this.m = null;
        }
        CafeJoinView cafeJoinView = this.n;
        if (cafeJoinView != null) {
            this.j.removeView(cafeJoinView);
            this.n = null;
        }
    }

    @Override // com.naver.glink.android.sdk.ui.a.a, com.naver.glink.android.sdk.ui.a.e
    public void b() {
        RequestListener<Responses.MemberResponse> requestListener = new RequestListener<Responses.MemberResponse>() { // from class: com.naver.glink.android.sdk.ui.profile.c.4
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(Responses.MemberResponse memberResponse) {
                c.this.b(memberResponse);
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onFailure(Responses.MemberResponse memberResponse, VolleyError volleyError) {
                if (volleyError != null) {
                    c.this.b(R.string.network_error);
                    return;
                }
                if (memberResponse != null && memberResponse.getError() != null && memberResponse.getError().isPendingJoinError()) {
                    com.naver.glink.android.sdk.ui.tabs.b.j();
                    c cVar = c.this;
                    cVar.a(cVar.getString(R.string.waiting_join_apply_message));
                    return;
                }
                if (memberResponse == null || memberResponse.getError() == null) {
                    return;
                }
                if (memberResponse.getError().isNeedJoinError() || memberResponse.getError().isAgreeTermsError()) {
                    com.naver.glink.android.sdk.ui.tabs.b.j();
                    c.this.o.setVisibility(8);
                    c.this.a(memberResponse);
                } else {
                    if (memberResponse.getError().isLoginError()) {
                        com.naver.glink.android.sdk.login.a.a(c.this.getActivity());
                        com.naver.glink.android.sdk.ui.tabs.b.j();
                        c.this.o.setVisibility(8);
                        c.this.h();
                        return;
                    }
                    c.this.a(memberResponse.getError().errorMessage);
                }
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: b, reason: merged with bridge method [inline-methods] */
            public void onFinally(Responses.MemberResponse memberResponse, VolleyError volleyError) {
                super.onFinally(memberResponse, volleyError);
                com.naver.glink.android.sdk.ui.tabs.b.j();
            }
        };
        if (this.h) {
            if (com.naver.glink.android.sdk.c.f()) {
                Requests.otherMemberRequest("W", this.g).execute(getActivity(), requestListener);
                return;
            } else {
                if (com.naver.glink.android.sdk.c.g()) {
                    GRequests.otherMemberRequest(this.g).execute(getActivity(), requestListener);
                    return;
                }
                return;
            }
        }
        if (com.naver.glink.android.sdk.c.f()) {
            Requests.memberRequest("W").execute(getActivity(), requestListener);
        } else if (com.naver.glink.android.sdk.c.g()) {
            GRequests.memberRequest().execute(getActivity(), requestListener);
        }
    }

    @Override // com.naver.glink.android.sdk.ui.a.a, com.naver.glink.android.sdk.ui.a.e
    public void f() {
        if (getView() != null) {
            b(true);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void b(Responses.MemberResponse memberResponse) {
        c();
        this.o.setVisibility(0);
        this.o.setRefreshing(false);
        this.A = memberResponse;
        c(memberResponse);
        d(memberResponse);
    }

    private void c(Responses.MemberResponse memberResponse) {
        if (memberResponse == null) {
            this.k.setVisibility(8);
            return;
        }
        this.k.setVisibility(0);
        this.l.setVisibility(0);
        Glide.with(getActivity()).load(memberResponse.profileImage).asBitmap().placeholder(R.drawable.gl_img_personal_profile_none).centerCrop().into(new BitmapImageViewTarget(this.p) { // from class: com.naver.glink.android.sdk.ui.profile.c.5
            /* JADX INFO: Access modifiers changed from: protected */
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // com.bumptech.glide.request.target.BitmapImageViewTarget, com.bumptech.glide.request.target.ImageViewTarget
            public void setResource(Bitmap bitmap) {
                if (c.this.getActivity() == null) {
                    return;
                }
                RoundedBitmapDrawable roundedBitmapDrawableCreate = RoundedBitmapDrawableFactory.create(c.this.getActivity().getResources(), bitmap);
                roundedBitmapDrawableCreate.setCircular(true);
                setDrawable(roundedBitmapDrawableCreate);
            }
        });
        this.q.setText(memberResponse.nickname);
        this.r.setText(memberResponse.memberLevelName);
        this.s.setText(String.format("%,d", Integer.valueOf(memberResponse.visitCount)));
    }

    private void d(Responses.MemberResponse memberResponse) {
        if (memberResponse == null) {
            this.l.setVisibility(8);
        }
        this.x.setText(String.format("%,d", Integer.valueOf(memberResponse.articleCount.write)) + "");
        this.y.setText(String.format("%,d", Integer.valueOf(memberResponse.articleCount.comment)) + "");
        if (com.naver.glink.android.sdk.c.g()) {
            this.z.setText(memberResponse.articleCount.like + "");
        }
        this.x.setVisibility(0);
        if (com.naver.glink.android.sdk.c.g() && memberResponse.articleCount.comment < 0) {
            this.u.setVisibility(8);
            this.y.setVisibility(8);
            this.w.setVisibility(0);
        } else {
            this.u.setVisibility(0);
            this.y.setVisibility(0);
            this.w.setVisibility(8);
        }
        if (com.naver.glink.android.sdk.c.g()) {
            this.z.setVisibility(0);
        } else {
            this.z.setVisibility(8);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void b(boolean z) {
        if (!com.naver.glink.android.sdk.login.a.a()) {
            com.naver.glink.android.sdk.login.a.b(getActivity(), new Glink.OnLoggedInListener() { // from class: com.naver.glink.android.sdk.ui.profile.c.6
                @Override // com.naver.glink.android.sdk.Glink.OnLoggedInListener
                public void onLoggedIn(boolean z2) {
                    if (z2) {
                        c.this.o.setVisibility(0);
                        c.this.a();
                        c.this.b();
                    } else if (f.a(c.this.getActivity())) {
                        c.this.o.setVisibility(8);
                        c.this.h();
                    } else {
                        c.this.b(R.string.network_error);
                    }
                }
            }).a(false).a();
        } else {
            if (!f.a(getActivity())) {
                b(R.string.network_error);
                return;
            }
            this.o.setVisibility(0);
            a();
            b();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void i() {
        if (getActivity().getFragmentManager().findFragmentByTag("nickName") != null) {
            return;
        }
        getActivity().getFragmentManager().beginTransaction().add(ProfileModifyDialogFragment.a(this.A, new ProfileModifyDialogFragment.a() { // from class: com.naver.glink.android.sdk.ui.profile.c.7
            @Override // com.naver.glink.android.sdk.ui.profile.ProfileModifyDialogFragment.a
            public void a(Responses.MemberResponse memberResponse, boolean z) {
                if (z) {
                    c.this.b();
                }
            }
        }), "nickName").commit();
    }

    public void a(a aVar) {
        this.B = aVar;
    }
}
