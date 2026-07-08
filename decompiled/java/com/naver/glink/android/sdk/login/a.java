package com.naver.glink.android.sdk.login;

import android.app.Activity;
import android.content.Context;
import android.os.Build;
import android.webkit.CookieManager;
import android.webkit.CookieSyncManager;
import com.naver.glink.android.sdk.Glink;
import com.naver.glink.android.sdk.a.g;
import com.naver.glink.android.sdk.api.request.GRequests;
import com.naver.glink.android.sdk.login.b;
import com.naver.glink.android.sdk.login.neoid.NeoIdSdkManager;
import com.naver.glink.android.sdk.ui.a;
import com.nhn.android.naverlogin.OAuthLogin;
import com.nhn.android.naverlogin.data.OAuthLoginState;

/* JADX INFO: compiled from: Login.java */
/* JADX INFO: loaded from: classes5.dex */
public class a {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    static InterfaceC0076a f144a = new InterfaceC0076a() { // from class: com.naver.glink.android.sdk.login.a.1
        @Override // com.naver.glink.android.sdk.login.a.InterfaceC0076a
        public void a(Context context) {
            if (OAuthLoginState.NEED_INIT.equals(OAuthLogin.getInstance().getState(context))) {
                OAuthLogin.getInstance().init(context, com.naver.glink.android.sdk.c.d().d.b, com.naver.glink.android.sdk.c.d().d.c, "glink");
            }
        }

        @Override // com.naver.glink.android.sdk.login.a.InterfaceC0076a
        public b.InterfaceC0077b a(Activity activity, Glink.OnLoggedInListener onLoggedInListener) {
            return new c(activity, onLoggedInListener);
        }

        @Override // com.naver.glink.android.sdk.login.a.InterfaceC0076a
        public void a(Activity activity) {
            a((Context) activity);
            OAuthLogin.getInstance().logout(activity);
        }

        @Override // com.naver.glink.android.sdk.login.a.InterfaceC0076a
        public boolean b(Context context) {
            a(context);
            return OAuthLoginState.OK == OAuthLogin.getInstance().getState(context);
        }

        @Override // com.naver.glink.android.sdk.login.a.InterfaceC0076a
        public String a() {
            Activity activityK = com.naver.glink.android.sdk.c.k();
            if (activityK == null) {
                return null;
            }
            return OAuthLogin.getInstance().getAccessToken(activityK);
        }

        @Override // com.naver.glink.android.sdk.login.a.InterfaceC0076a
        public boolean c(Context context) {
            a(context);
            return OAuthLoginState.NEED_REFRESH_TOKEN == OAuthLogin.getInstance().getState(context);
        }
    };
    static InterfaceC0076a b = new InterfaceC0076a() { // from class: com.naver.glink.android.sdk.login.a.2
        @Override // com.naver.glink.android.sdk.login.a.InterfaceC0076a
        public boolean c(Context context) {
            return false;
        }

        @Override // com.naver.glink.android.sdk.login.a.InterfaceC0076a
        public void a(Context context) {
            if (NeoIdSdkManager.NeoIdTokenState.NEED_INIT == NeoIdSdkManager.c()) {
                NeoIdSdkManager.a(context);
            }
        }

        @Override // com.naver.glink.android.sdk.login.a.InterfaceC0076a
        public b.InterfaceC0077b a(Activity activity, Glink.OnLoggedInListener onLoggedInListener) {
            return new d(activity, onLoggedInListener);
        }

        @Override // com.naver.glink.android.sdk.login.a.InterfaceC0076a
        public void a(Activity activity) {
            a((Context) activity);
            NeoIdSdkManager.e();
            GRequests.logoutRequest().execute(activity, null);
        }

        @Override // com.naver.glink.android.sdk.login.a.InterfaceC0076a
        public boolean b(Context context) {
            a(context);
            return NeoIdSdkManager.NeoIdTokenState.OK == NeoIdSdkManager.c();
        }

        @Override // com.naver.glink.android.sdk.login.a.InterfaceC0076a
        public String a() {
            return NeoIdSdkManager.d();
        }
    };
    static b.InterfaceC0077b c = new b.InterfaceC0077b() { // from class: com.naver.glink.android.sdk.login.a.3
        @Override // com.naver.glink.android.sdk.login.b.InterfaceC0077b
        public b.InterfaceC0077b a(String str, a.AbstractDialogInterfaceOnClickListenerC0079a abstractDialogInterfaceOnClickListenerC0079a) {
            return this;
        }

        @Override // com.naver.glink.android.sdk.login.b.InterfaceC0077b
        public b.InterfaceC0077b a(boolean z) {
            return this;
        }

        @Override // com.naver.glink.android.sdk.login.b.InterfaceC0077b
        public void a() {
        }
    };

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.login.a$a, reason: collision with other inner class name */
    /* JADX INFO: compiled from: Login.java */
    interface InterfaceC0076a {
        b.InterfaceC0077b a(Activity activity, Glink.OnLoggedInListener onLoggedInListener);

        String a();

        void a(Activity activity);

        void a(Context context);

        boolean b(Context context);

        boolean c(Context context);
    }

    private static InterfaceC0076a b() {
        return c(com.naver.glink.android.sdk.c.f());
    }

    private static InterfaceC0076a c(boolean z) {
        return z ? f144a : b;
    }

    public static void a(Activity activity, boolean z) {
        if (activity == null) {
            return;
        }
        c(z).a((Context) activity);
    }

    public static void a(Activity activity, Glink.OnLoggedInListener onLoggedInListener) {
        if (activity == null) {
            return;
        }
        b().a(activity, onLoggedInListener).a();
    }

    public static void a(Activity activity, boolean z, Glink.OnLoggedInListener onLoggedInListener) {
        if (activity == null) {
            return;
        }
        c(z).a(activity, onLoggedInListener).a();
    }

    public static b.InterfaceC0077b b(Activity activity, Glink.OnLoggedInListener onLoggedInListener) {
        if (activity == null) {
            return c;
        }
        return b().a(activity, onLoggedInListener);
    }

    public static void a(Activity activity) {
        if (activity == null) {
            return;
        }
        b().a(activity);
        c(activity);
        g.d(activity, (String) null);
    }

    private static void c(Context context) {
        if (Build.VERSION.SDK_INT >= 22) {
            CookieManager.getInstance().removeAllCookies(null);
            CookieManager.getInstance().flush();
            return;
        }
        CookieSyncManager cookieSyncManagerCreateInstance = CookieSyncManager.createInstance(context);
        cookieSyncManagerCreateInstance.startSync();
        CookieManager cookieManager = CookieManager.getInstance();
        cookieManager.removeAllCookie();
        cookieManager.removeSessionCookie();
        cookieSyncManagerCreateInstance.stopSync();
        cookieSyncManagerCreateInstance.sync();
    }

    public static boolean a(Context context) {
        if (context == null) {
            return false;
        }
        return b().b(context);
    }

    public static boolean a(Context context, boolean z) {
        if (context == null) {
            return false;
        }
        return c(z).b(context);
    }

    public static boolean a() {
        if (com.naver.glink.android.sdk.c.k() == null) {
            return false;
        }
        return b().b(com.naver.glink.android.sdk.c.k());
    }

    public static boolean a(boolean z) {
        if (com.naver.glink.android.sdk.c.k() == null) {
            return false;
        }
        return c(z).b(com.naver.glink.android.sdk.c.k());
    }

    public static String b(boolean z) {
        return c(z).a();
    }

    public static boolean b(Context context) {
        if (context == null) {
            return false;
        }
        return b().c(context);
    }
}
