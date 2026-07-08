package com.naver.glink.android.sdk;

import android.app.Activity;
import android.app.DialogFragment;
import android.app.Fragment;
import android.app.FragmentManager;
import android.content.Context;
import android.content.DialogInterface;
import android.content.res.Configuration;
import android.content.res.Resources;
import android.os.Bundle;
import android.text.TextUtils;
import android.util.Log;
import android.view.KeyCharacterMap;
import android.view.KeyEvent;
import android.view.LayoutInflater;
import android.view.SurfaceView;
import android.view.View;
import android.view.ViewConfiguration;
import android.view.ViewGroup;
import android.webkit.WebChromeClient;
import android.widget.FrameLayout;
import android.widget.TextView;
import android.widget.Toast;
import androidx.core.content.ContextCompat;
import com.android.volley.VolleyError;
import com.bumptech.glide.Glide;
import com.naver.glink.android.sdk.a.g;
import com.naver.glink.android.sdk.a.o;
import com.naver.glink.android.sdk.api.CacheRequests;
import com.naver.glink.android.sdk.api.GResponses;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.api.listener.RequestListener;
import com.naver.glink.android.sdk.api.request.GRequests;
import com.naver.glink.android.sdk.api.request.Request;
import com.naver.glink.android.sdk.api.request.RequestHelper;
import com.naver.glink.android.sdk.api.request.Requests;
import com.naver.glink.android.sdk.configure.SdkBuildPhase;
import com.naver.glink.android.sdk.configure.a;
import com.naver.glink.android.sdk.login.neoid.NeoIdSdkManager;
import com.naver.glink.android.sdk.model.BaseModel;
import com.naver.glink.android.sdk.ui.a;
import com.naver.glink.android.sdk.ui.a.f;
import com.naver.glink.android.sdk.ui.profile.c;
import com.naver.glink.android.sdk.ui.tabs.Tab;
import com.naver.glink.android.sdk.ui.write.d;
import com.naver.glink.android.sdk.ui.write.model.WritingArticle;
import java.lang.ref.WeakReference;
import java.util.Locale;

/* JADX INFO: compiled from: G.java */
/* JADX INFO: loaded from: classes5.dex */
public class c {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final String f111a = "Glink";
    private static WeakReference<Activity> b;
    private static com.naver.glink.android.sdk.configure.a c;
    private static com.naver.glink.android.sdk.configure.c d;
    private static d e;

    /* JADX INFO: compiled from: G.java */
    public static class a extends BaseModel {
    }

    public static boolean i() {
        return false;
    }

    public static boolean j() {
        return true;
    }

    public static void a() {
        c = null;
    }

    public static void a(Activity activity, String str, String str2, int i) {
        o(activity);
        c = com.naver.glink.android.sdk.configure.a.a(c).a(a(R.string.plug_sdk_version)).a(SdkBuildPhase.from(activity)).a(com.naver.glink.android.sdk.configure.b.a(activity.getResources())).a(new a.b(i, str, str2)).a();
        com.naver.glink.android.sdk.login.a.a(activity, true);
        if (f(activity)) {
            p(activity);
        }
    }

    public static void a(final Activity activity, String str, int i, String str2) {
        o(activity);
        if (TextUtils.isEmpty(str2)) {
            str2 = RequestHelper.getSystemLangCode();
        }
        com.naver.glink.android.sdk.configure.a aVarA = com.naver.glink.android.sdk.configure.a.a(c).a(a(R.string.plug_sdk_version)).a(SdkBuildPhase.from(activity)).a(com.naver.glink.android.sdk.configure.b.a(activity.getResources())).b(new a.b(i, str, null)).b(str2).a();
        c = aVarA;
        if (aVarA.b != SdkBuildPhase.STAGE) {
            CacheRequests.connectionsRequest.execute(activity, new RequestListener<GResponses.ConnectionsResponse>() { // from class: com.naver.glink.android.sdk.c.1
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onSuccess(GResponses.ConnectionsResponse connectionsResponse) {
                    if (connectionsResponse == null) {
                        return;
                    }
                    String connection = connectionsResponse.connection.apis.getConnection();
                    if (TextUtils.isEmpty(connection)) {
                        return;
                    }
                    com.naver.glink.android.sdk.configure.a unused = c.c = com.naver.glink.android.sdk.configure.a.a(c.c).a(com.naver.glink.android.sdk.configure.b.a(activity.getResources(), connection)).a();
                }
            });
        }
        com.naver.glink.android.sdk.login.a.a(activity, false);
        if (f(activity)) {
            p(activity);
        }
    }

    private static void o(Activity activity) {
        b = new WeakReference<>(activity);
    }

    static void a(Activity activity, Tab.Type type) {
        if (o.a(activity)) {
            c(activity, com.naver.glink.android.sdk.ui.tabs.a.a(StartTo.a(type)), false);
        }
    }

    public static void a(Activity activity, int i) {
        if (o.a(activity)) {
            c(activity, com.naver.glink.android.sdk.ui.tabs.a.a(StartTo.a(i)), false);
        }
    }

    public static void b(Activity activity, int i) {
        if (o.a(activity)) {
            c(activity, com.naver.glink.android.sdk.ui.tabs.a.a(StartTo.b(i)), false);
        }
    }

    public static void a(Activity activity, int i, String str, String str2, String str3) {
        if (o.a(activity) && !TextUtils.isEmpty(str3)) {
            b(activity, WritingArticle.a(i, -1).a(str).b(str2).c(str3).a());
        }
    }

    public static void b(Activity activity, int i, String str, String str2, String str3) {
        if (o.a(activity) && !TextUtils.isEmpty(str3)) {
            b(activity, WritingArticle.a(i, -1).a(str).b(str2).d(str3).a());
        }
    }

    public static void a(Activity activity, int i, String str, String str2) {
        if (o.a(activity)) {
            b(activity, WritingArticle.a(i, -1).a(str).b(str2).a());
        }
    }

    private static void b(final Activity activity, final WritingArticle writingArticle) {
        activity.runOnUiThread(new Runnable() { // from class: com.naver.glink.android.sdk.c.8
            @Override // java.lang.Runnable
            public void run() {
                try {
                    c.c(activity, writingArticle);
                } catch (Exception e2) {
                    Log.e(c.f111a, "exception: " + e2);
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void c(Activity activity, WritingArticle writingArticle) {
        o(activity);
        com.naver.glink.android.sdk.ui.write.d dVarA = com.naver.glink.android.sdk.ui.write.d.a(writingArticle);
        dVarA.a((d.InterfaceC0099d) new AnonymousClass9(activity, writingArticle));
        c(activity, dVarA, true);
    }

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.c$9, reason: invalid class name */
    /* JADX INFO: compiled from: G.java */
    static class AnonymousClass9 implements d.InterfaceC0099d {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        final /* synthetic */ Activity f125a;
        final /* synthetic */ WritingArticle b;

        AnonymousClass9(Activity activity, WritingArticle writingArticle) {
            this.f125a = activity;
            this.b = writingArticle;
        }

        @Override // com.naver.glink.android.sdk.ui.write.d.InterfaceC0099d
        public void a(Responses.WriteArticleResponse writeArticleResponse, VolleyError volleyError) {
            if (writeArticleResponse == null || writeArticleResponse.getError() == null) {
                com.naver.glink.android.sdk.ui.a.a(this.f125a.getFragmentManager(), this.f125a.getString(R.string.internet_not_connected_error));
            } else if (writeArticleResponse.getError().isNeedJoinError()) {
                com.naver.glink.android.sdk.ui.a.a(this.f125a.getFragmentManager(), writeArticleResponse.getError().errorMessage, new a.AbstractDialogInterfaceOnClickListenerC0079a() { // from class: com.naver.glink.android.sdk.c.9.1
                    @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a
                    public void a(DialogInterface dialogInterface, int i) {
                        AnonymousClass9.this.a();
                    }
                });
                c.g(this.f125a);
            } else {
                com.naver.glink.android.sdk.ui.a.b(this.f125a.getFragmentManager(), writeArticleResponse.getError().errorMessage, new a.AbstractDialogInterfaceOnClickListenerC0079a() { // from class: com.naver.glink.android.sdk.c.9.2
                    @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a, android.content.DialogInterface.OnClickListener
                    public void onClick(DialogInterface dialogInterface, int i) {
                        c.g(AnonymousClass9.this.f125a);
                    }
                });
            }
        }

        void a() {
            com.naver.glink.android.sdk.ui.profile.c cVarA = com.naver.glink.android.sdk.ui.profile.c.a(true);
            cVarA.a(new c.a() { // from class: com.naver.glink.android.sdk.c.9.3
                @Override // com.naver.glink.android.sdk.ui.profile.c.a
                public void a(Responses.JoinResponse joinResponse) {
                    if (joinResponse.isApply) {
                        Toast.makeText(AnonymousClass9.this.f125a, R.string.waiting_join_apply_message, 1).show();
                    } else {
                        c.g(AnonymousClass9.this.f125a);
                        c.c(AnonymousClass9.this.f125a, AnonymousClass9.this.b);
                    }
                }
            });
            c.c(this.f125a, cVarA, true);
        }
    }

    public static void a(final Activity activity) {
        if (o.a(activity)) {
            activity.runOnUiThread(new Runnable() { // from class: com.naver.glink.android.sdk.c.10
                @Override // java.lang.Runnable
                public void run() {
                    com.naver.glink.android.sdk.ui.floating.c cVarA = com.naver.glink.android.sdk.ui.floating.c.a();
                    Activity activity2 = activity;
                    cVarA.a(activity2, activity2.getFragmentManager());
                }
            });
        }
    }

    public static void b(Activity activity) {
        if (activity != null) {
            activity.runOnUiThread(new Runnable() { // from class: com.naver.glink.android.sdk.c.11
                @Override // java.lang.Runnable
                public void run() {
                    com.naver.glink.android.sdk.ui.floating.c.a().b();
                }
            });
        }
    }

    public static com.naver.glink.android.sdk.ui.write.d c(Activity activity) {
        FragmentManager fragmentManagerJ = j(activity);
        if (fragmentManagerJ == null) {
            return null;
        }
        return (com.naver.glink.android.sdk.ui.write.d) fragmentManagerJ.findFragmentByTag(com.naver.glink.android.sdk.ui.write.d.class.getName());
    }

    public static boolean d(Activity activity) {
        com.naver.glink.android.sdk.ui.write.d dVarC = c(activity);
        return (dVarC == null || dVarC.a().i()) ? false : true;
    }

    public static void a(Activity activity, String str, String str2) {
        if (TextUtils.isEmpty(str)) {
            g.a(activity, (g.a) null);
        } else {
            g.a(activity, new g.a(str, str2));
            e(activity);
        }
    }

    public static void e(final Activity activity) {
        if (com.naver.glink.android.sdk.login.a.a()) {
            final g.a aVarC = g.c(activity);
            if (aVarC.a(activity)) {
                g.a(activity, (g.a) null);
            } else {
                (f() ? Requests.glinkUsersRequest(aVarC.f101a) : GRequests.glinkUsersRequest(aVarC.f101a)).execute(activity, new RequestListener<Responses.SuccessResponse>() { // from class: com.naver.glink.android.sdk.c.12
                    @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                    /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                    public void onSuccess(Responses.SuccessResponse successResponse) {
                        g.d(activity, aVarC.f101a);
                        g.a(activity, (g.a) null);
                    }
                });
            }
        }
    }

    public static void a(Activity activity, boolean z) {
        g.a(activity, z);
    }

    public static void b(Activity activity, boolean z) {
        g.b(activity, z);
    }

    public static void c(Activity activity, boolean z) {
        g.c(activity, z);
    }

    public static void d(Activity activity, boolean z) {
        g.d(activity, z);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void c(final Activity activity, final Fragment fragment, final boolean z) {
        o(activity);
        activity.runOnUiThread(new Runnable() { // from class: com.naver.glink.android.sdk.c.13
            @Override // java.lang.Runnable
            public void run() {
                c.d(activity, fragment, z);
            }
        });
    }

    public static boolean f(Activity activity) {
        if (!i()) {
            return activity.getFragmentManager().findFragmentByTag(com.naver.glink.android.sdk.ui.a.b.f171a) != null;
        }
        ViewGroup viewGroup = (ViewGroup) activity.getWindow().getDecorView().findViewById(android.R.id.content);
        return (viewGroup == null || viewGroup.findViewById(R.id.glink) == null) ? false : true;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void d(Activity activity, Fragment fragment, boolean z) {
        if (f(activity)) {
            if (g.h(activity)) {
                return;
            }
            a(activity, fragment);
            return;
        }
        com.naver.glink.android.sdk.ui.a.b.a(false);
        e = new d(activity);
        if (i()) {
            ViewGroup viewGroup = (ViewGroup) activity.getWindow().getDecorView().findViewById(android.R.id.content);
            if (viewGroup == null) {
                return;
            }
            LayoutInflater layoutInflater = (LayoutInflater) activity.getSystemService("layout_inflater");
            View viewInflate = layoutInflater.inflate(R.layout.view_glink_low_version, viewGroup, false);
            View viewInflate2 = layoutInflater.inflate(R.layout.view_glink, viewGroup, false);
            ((ViewGroup) viewInflate.findViewById(R.id.glink_layout)).addView(viewInflate2);
            e.a(activity, viewInflate2, z, (ViewGroup) viewInflate);
            viewGroup.addView(viewInflate);
            com.naver.glink.android.sdk.ui.a.b.a(activity, fragment, activity.getFragmentManager());
        } else {
            Fragment fragmentFindFragmentByTag = activity.getFragmentManager().findFragmentByTag(com.naver.glink.android.sdk.ui.a.b.f171a);
            if (fragmentFindFragmentByTag == null) {
                activity.getFragmentManager().beginTransaction().add(com.naver.glink.android.sdk.ui.b.a(fragment, z), com.naver.glink.android.sdk.ui.a.b.f171a).commit();
            } else {
                activity.getFragmentManager().beginTransaction().attach(fragmentFindFragmentByTag).commit();
            }
        }
        com.naver.glink.android.sdk.ui.floating.c.a().b();
        b.a();
        Statistics.sendRequest("GST");
    }

    public static boolean b() {
        return h().b;
    }

    public static boolean c() {
        return !b();
    }

    public static void g(final Activity activity) {
        activity.runOnUiThread(new Runnable() { // from class: com.naver.glink.android.sdk.c.14
            @Override // java.lang.Runnable
            public void run() {
                try {
                    c.p(activity);
                } catch (Exception e2) {
                    Log.e(c.f111a, "exception: " + e2);
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void p(Activity activity) {
        com.naver.glink.android.sdk.a.a.a().post(new a());
        Request.cancelAllRequests(activity);
        Glide.with(activity).onDestroy();
        com.naver.glink.android.sdk.ui.a.g.c();
        NeoIdSdkManager.b();
        FragmentManager fragmentManagerJ = j(activity);
        if (i()) {
            com.naver.glink.android.sdk.ui.a.b.a(fragmentManagerJ);
            h(activity);
        } else {
            Fragment fragmentFindFragmentByTag = activity.getFragmentManager().findFragmentByTag(com.naver.glink.android.sdk.ui.a.b.f171a);
            if (fragmentFindFragmentByTag != null) {
                activity.getFragmentManager().beginTransaction().remove(fragmentFindFragmentByTag).commit();
            }
        }
        if (g.f(activity)) {
            com.naver.glink.android.sdk.ui.floating.c.a().a(activity, activity.getFragmentManager());
        }
        com.naver.glink.android.sdk.ui.a.b.a(false);
        b.b();
        Statistics.sendRequest("GSP");
    }

    public static void h(Activity activity) {
        ViewGroup viewGroup = (ViewGroup) activity.getWindow().getDecorView().findViewById(android.R.id.content);
        if (viewGroup == null) {
            return;
        }
        viewGroup.removeView(viewGroup.findViewById(R.id.glink_root));
    }

    public static void i(final Activity activity) {
        activity.runOnUiThread(new Runnable() { // from class: com.naver.glink.android.sdk.c.15
            @Override // java.lang.Runnable
            public void run() {
                if (c.d(activity)) {
                    com.naver.glink.android.sdk.ui.write.d dVarC = c.c(activity);
                    if (dVarC == null) {
                        return;
                    }
                    dVarC.b(new Runnable() { // from class: com.naver.glink.android.sdk.c.15.1
                        @Override // java.lang.Runnable
                        public void run() {
                            com.naver.glink.android.sdk.ui.a.b.a(activity, c.j(activity));
                        }
                    });
                    return;
                }
                Activity activity2 = activity;
                com.naver.glink.android.sdk.ui.a.b.a(activity2, c.j(activity2));
            }
        });
    }

    public static com.naver.glink.android.sdk.configure.a d() {
        com.naver.glink.android.sdk.configure.a aVar = c;
        return aVar == null ? com.naver.glink.android.sdk.configure.a.f() : aVar;
    }

    public static void a(com.naver.glink.android.sdk.configure.c cVar) {
        d = cVar;
    }

    public static com.naver.glink.android.sdk.configure.c e() {
        if (d == null) {
            d = new com.naver.glink.android.sdk.configure.c(com.naver.glink.android.sdk.configure.c.f133a, "#44484e");
        }
        return d;
    }

    public static boolean f() {
        return d().b();
    }

    public static boolean g() {
        return d().c();
    }

    public static d h() {
        d dVar = e;
        return dVar == null ? d.b() : dVar;
    }

    public static FragmentManager j(Activity activity) {
        if (activity == null) {
            return null;
        }
        if (i()) {
            return activity.getFragmentManager();
        }
        Fragment fragmentFindFragmentByTag = activity.getFragmentManager().findFragmentByTag(com.naver.glink.android.sdk.ui.a.b.f171a);
        if (fragmentFindFragmentByTag != null) {
            return fragmentFindFragmentByTag.getChildFragmentManager();
        }
        return null;
    }

    public static void c(Activity activity, int i) {
        DialogFragment dialogFragment;
        if (activity == null || (dialogFragment = (DialogFragment) activity.getFragmentManager().findFragmentByTag(com.naver.glink.android.sdk.ui.a.b.f171a)) == null) {
            return;
        }
        dialogFragment.getDialog().getWindow().setSoftInputMode(i);
    }

    public static boolean a(Context context) {
        Resources resources = context.getResources();
        int identifier = resources.getIdentifier("config_showNavigationBar", "bool", "android");
        if (identifier > 0) {
            return resources.getBoolean(identifier);
        }
        return (ViewConfiguration.get(context).hasPermanentMenuKey() || KeyCharacterMap.deviceHasKey(4)) ? false : true;
    }

    public static boolean a(String str) {
        return (k() == null || ContextCompat.checkSelfPermission(k(), str) == -1) ? false : true;
    }

    public static void a(final Activity activity, View view, WebChromeClient.CustomViewCallback customViewCallback) {
        if (!i()) {
            com.naver.glink.android.sdk.ui.b bVar = (com.naver.glink.android.sdk.ui.b) activity.getFragmentManager().findFragmentByTag(com.naver.glink.android.sdk.ui.a.b.f171a);
            if (bVar != null) {
                bVar.a(view, customViewCallback);
                return;
            }
            return;
        }
        if (activity == null) {
            return;
        }
        FrameLayout frameLayout = (FrameLayout) activity.findViewById(R.id.fullscreen_custom_content);
        if (frameLayout.getTag(R.id.glink_layout) != null) {
            customViewCallback.onCustomViewHidden();
        }
        frameLayout.setClickable(true);
        frameLayout.setOnKeyListener(new View.OnKeyListener() { // from class: com.naver.glink.android.sdk.c.2
            @Override // android.view.View.OnKeyListener
            public boolean onKey(View view2, int i, KeyEvent keyEvent) {
                if (i != 4) {
                    return false;
                }
                c.k(activity);
                return true;
            }
        });
        ViewGroup viewGroup = (ViewGroup) view;
        View childAt = viewGroup.getChildCount() > 0 ? viewGroup.getChildAt(0) : view;
        childAt.setOnKeyListener(new View.OnKeyListener() { // from class: com.naver.glink.android.sdk.c.3
            @Override // android.view.View.OnKeyListener
            public boolean onKey(View view2, int i, KeyEvent keyEvent) {
                if (i != 4) {
                    return false;
                }
                c.k(activity);
                return true;
            }
        });
        childAt.setBackgroundResource(android.R.color.black);
        if (childAt instanceof SurfaceView) {
            ((SurfaceView) childAt).setZOrderOnTop(true);
        }
        frameLayout.setTag(R.id.fullscreen_custom_content, customViewCallback);
        frameLayout.setTag(R.id.glink_layout, view);
        frameLayout.setVisibility(0);
        view.setVisibility(0);
        frameLayout.addView(view);
    }

    public static void k(Activity activity) {
        if (!i()) {
            com.naver.glink.android.sdk.ui.b bVar = (com.naver.glink.android.sdk.ui.b) activity.getFragmentManager().findFragmentByTag(com.naver.glink.android.sdk.ui.a.b.f171a);
            if (bVar != null) {
                bVar.b();
                return;
            }
            return;
        }
        if (activity == null) {
            return;
        }
        FrameLayout frameLayout = (FrameLayout) activity.findViewById(R.id.fullscreen_custom_content);
        View view = (View) frameLayout.getTag(R.id.glink_layout);
        WebChromeClient.CustomViewCallback customViewCallback = (WebChromeClient.CustomViewCallback) frameLayout.getTag(R.id.fullscreen_custom_content);
        if (view == null) {
            return;
        }
        frameLayout.setTag(R.id.glink_layout, null);
        view.setVisibility(8);
        frameLayout.removeView(view);
        frameLayout.setVisibility(8);
        customViewCallback.onCustomViewHidden();
    }

    public static void a(boolean z, View view, Activity activity) {
        com.naver.glink.android.sdk.ui.b bVar;
        if (i() || (bVar = (com.naver.glink.android.sdk.ui.b) activity.getFragmentManager().findFragmentByTag(com.naver.glink.android.sdk.ui.a.b.f171a)) == null) {
            return;
        }
        bVar.a(z, view);
    }

    public static void l(Activity activity) {
        final View viewFindViewById;
        if (activity == null || !(activity instanceof Activity)) {
            return;
        }
        if (i()) {
            viewFindViewById = activity.findViewById(R.id.version);
        } else {
            com.naver.glink.android.sdk.ui.b bVar = (com.naver.glink.android.sdk.ui.b) activity.getFragmentManager().findFragmentByTag(com.naver.glink.android.sdk.ui.a.b.f171a);
            if (bVar == null) {
                return;
            } else {
                viewFindViewById = bVar.getView().findViewById(R.id.version);
            }
        }
        if (viewFindViewById == null) {
            return;
        }
        if (viewFindViewById.getVisibility() != 0) {
            viewFindViewById.setVisibility(0);
            viewFindViewById.postDelayed(new Runnable() { // from class: com.naver.glink.android.sdk.c.4
                @Override // java.lang.Runnable
                public void run() {
                    viewFindViewById.setVisibility(8);
                }
            }, 3000L);
        }
        if (d().b != SdkBuildPhase.REAL) {
            com.naver.glink.android.sdk.ui.tabs.b.l();
        }
    }

    public static void m(final Activity activity) {
        activity.runOnUiThread(new Runnable() { // from class: com.naver.glink.android.sdk.c.5
            @Override // java.lang.Runnable
            public void run() {
                com.naver.glink.android.sdk.a.a.a().post(new a());
                if (c.i()) {
                    View viewFindViewById = ((ViewGroup) activity.getWindow().getDecorView().findViewById(android.R.id.content)).findViewById(R.id.glink_root);
                    if (viewFindViewById != null) {
                        viewFindViewById.setVisibility(8);
                    }
                } else {
                    com.naver.glink.android.sdk.ui.b bVar = (com.naver.glink.android.sdk.ui.b) activity.getFragmentManager().findFragmentByTag(com.naver.glink.android.sdk.ui.a.b.f171a);
                    if (bVar == null) {
                        return;
                    } else {
                        bVar.b(false);
                    }
                }
                if (g.f(activity)) {
                    com.naver.glink.android.sdk.ui.floating.c cVarA = com.naver.glink.android.sdk.ui.floating.c.a();
                    Activity activity2 = activity;
                    cVarA.a(activity2, activity2.getFragmentManager());
                }
                b.b();
                Statistics.sendRequest("GSP");
                f.b(activity);
                com.naver.glink.android.sdk.ui.a.b.a(true);
            }
        });
    }

    public static void a(final Activity activity, final Fragment fragment) {
        activity.runOnUiThread(new Runnable() { // from class: com.naver.glink.android.sdk.c.6
            @Override // java.lang.Runnable
            public void run() {
                Bundle arguments;
                if (c.i()) {
                    View viewFindViewById = ((ViewGroup) activity.getWindow().getDecorView().findViewById(android.R.id.content)).findViewById(R.id.glink_root);
                    if (viewFindViewById != null) {
                        viewFindViewById.setVisibility(0);
                    }
                } else {
                    com.naver.glink.android.sdk.ui.b bVar = (com.naver.glink.android.sdk.ui.b) activity.getFragmentManager().findFragmentByTag(com.naver.glink.android.sdk.ui.a.b.f171a);
                    if (bVar == null) {
                        return;
                    } else {
                        bVar.b(true);
                    }
                }
                Fragment fragment2 = fragment;
                if (fragment2 instanceof com.naver.glink.android.sdk.ui.write.d) {
                    com.naver.glink.android.sdk.ui.a.b.a(activity, (com.naver.glink.android.sdk.ui.write.d) fragment2);
                } else {
                    if ((fragment2 instanceof com.naver.glink.android.sdk.ui.tabs.a) && (arguments = fragment2.getArguments()) != null) {
                        StartTo startTo = (StartTo) arguments.getParcelable(com.naver.glink.android.sdk.ui.tabs.a.f453a);
                        if (startTo.c != -1) {
                            com.naver.glink.android.sdk.ui.tabs.b.b(startTo.c);
                        }
                    }
                    com.naver.glink.android.sdk.ui.a.b.a(false);
                }
                com.naver.glink.android.sdk.ui.floating.c.a().b();
                b.a();
                Statistics.sendRequest("GST");
            }
        });
    }

    public static void a(Activity activity, String str) {
        Locale locale = new Locale(str);
        Locale.setDefault(locale);
        Configuration configuration = new Configuration();
        configuration.locale = locale;
        activity.getBaseContext().getResources().updateConfiguration(configuration, activity.getBaseContext().getResources().getDisplayMetrics());
    }

    public static Activity k() {
        WeakReference<Activity> weakReference = b;
        if (weakReference == null) {
            return null;
        }
        return weakReference.get();
    }

    public static String a(int i) {
        Activity activityK = k();
        if (activityK == null) {
            return "";
        }
        return activityK.getResources().getString(i);
    }

    public static String a(int i, Object... objArr) {
        Activity activityK = k();
        if (activityK == null) {
            return "";
        }
        return activityK.getResources().getString(i, objArr);
    }

    public static int a(String str, String str2) {
        Activity activityK = k();
        if (activityK == null) {
            return 0;
        }
        return activityK.getResources().getIdentifier(str, str2, activityK.getPackageName());
    }

    public static void l() {
        Activity activityK = k();
        if (activityK != null && d().e()) {
            CacheRequests.forChannelsRequest.execute(activityK, new RequestListener<Responses.CafeResponse>() { // from class: com.naver.glink.android.sdk.c.7
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onSuccess(Responses.CafeResponse cafeResponse) {
                    Responses.Channel channelByChannelCode = cafeResponse.getChannelByChannelCode(c.d().a());
                    if (channelByChannelCode != null) {
                        c.c(channelByChannelCode.language);
                    }
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void c(String str) {
        TextView textView;
        Activity activityK = k();
        if (activityK == null) {
            return;
        }
        if (i()) {
            textView = (TextView) activityK.findViewById(R.id.channel_name);
        } else {
            Fragment fragmentFindFragmentByTag = k().getFragmentManager().findFragmentByTag(com.naver.glink.android.sdk.ui.a.b.f171a);
            textView = (fragmentFindFragmentByTag == null || fragmentFindFragmentByTag.getView() == null) ? null : (TextView) fragmentFindFragmentByTag.getView().findViewById(R.id.channel_name);
        }
        if (textView != null) {
            textView.setText(str);
        }
    }
}
