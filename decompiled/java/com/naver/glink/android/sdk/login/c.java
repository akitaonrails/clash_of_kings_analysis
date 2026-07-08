package com.naver.glink.android.sdk.login;

import android.app.Activity;
import android.content.Context;
import android.content.DialogInterface;
import android.os.AsyncTask;
import android.text.TextUtils;
import android.util.Log;
import com.naver.glink.android.sdk.Glink;
import com.naver.glink.android.sdk.login.b;
import com.naver.glink.android.sdk.ui.a;
import com.naver.glink.android.sdk.ui.a.g;
import com.nhn.android.naverlogin.OAuthLogin;
import com.nhn.android.naverlogin.OAuthLoginHandler;
import com.nhn.android.naverlogin.data.OAuthLoginState;

/* JADX INFO: compiled from: NaverLoginBuilder.java */
/* JADX INFO: loaded from: classes5.dex */
public class c extends b.a {
    private static final String f = "c";
    private final OAuthLoginHandler g;

    @Override // com.naver.glink.android.sdk.login.b.a, com.naver.glink.android.sdk.login.b.InterfaceC0077b
    public /* bridge */ /* synthetic */ b.InterfaceC0077b a(boolean z) {
        return super.a(z);
    }

    @Override // com.naver.glink.android.sdk.login.b.a
    /* JADX INFO: renamed from: b */
    public /* bridge */ /* synthetic */ b.a a(String str, a.AbstractDialogInterfaceOnClickListenerC0079a abstractDialogInterfaceOnClickListenerC0079a) {
        return super.a(str, abstractDialogInterfaceOnClickListenerC0079a);
    }

    public c(Activity activity, final Glink.OnLoggedInListener onLoggedInListener) {
        super(activity, onLoggedInListener);
        this.g = new OAuthLoginHandler() { // from class: com.naver.glink.android.sdk.login.c.1
            @Override // com.nhn.android.naverlogin.OAuthLoginHandler
            public void run(boolean z) {
                Activity activity2 = c.this.f145a.get();
                if (activity2 == null) {
                    return;
                }
                Glink.OnLoggedInListener onLoggedInListener2 = onLoggedInListener;
                if (onLoggedInListener2 != null) {
                    onLoggedInListener2.onLoggedIn(z);
                }
                if (z) {
                    com.naver.glink.android.sdk.c.e(activity2);
                }
            }
        };
    }

    @Override // com.naver.glink.android.sdk.login.b.InterfaceC0077b
    public void a() {
        String str = f;
        if (Log.isLoggable(str, 3)) {
            Log.d(str, "login execute");
            Log.d(str, "alertMessage: " + this.c);
            Log.d(str, "handler: " + this.g);
        }
        final Activity activity = this.f145a.get();
        if (activity == null) {
            return;
        }
        com.naver.glink.android.sdk.login.a.f144a.a((Context) activity);
        OAuthLogin oAuthLogin = OAuthLogin.getInstance();
        int i = AnonymousClass4.f149a[oAuthLogin.getState(activity).ordinal()];
        if (i == 1) {
            a(activity);
            return;
        }
        if (i == 2 || i == 3) {
            if (!TextUtils.isEmpty(oAuthLogin.getRefreshToken(activity))) {
                new a(activity, new a.InterfaceC0078a() { // from class: com.naver.glink.android.sdk.login.c.2
                    @Override // com.naver.glink.android.sdk.login.c.a.InterfaceC0078a
                    public void a(String str2) {
                        if (TextUtils.isEmpty(str2)) {
                            c.this.a(activity);
                        } else {
                            c.this.b(true);
                        }
                    }
                }).execute(new Void[0]);
            } else {
                a(activity);
            }
        }
    }

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.login.c$4, reason: invalid class name */
    /* JADX INFO: compiled from: NaverLoginBuilder.java */
    static /* synthetic */ class AnonymousClass4 {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        static final /* synthetic */ int[] f149a;

        static {
            int[] iArr = new int[OAuthLoginState.valuesCustom().length];
            f149a = iArr;
            try {
                iArr[OAuthLoginState.NEED_LOGIN.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                f149a[OAuthLoginState.OK.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
            try {
                f149a[OAuthLoginState.NEED_REFRESH_TOKEN.ordinal()] = 3;
            } catch (NoSuchFieldError unused3) {
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void b(boolean z) {
        try {
            this.g.run(z);
        } catch (Exception e) {
            Log.d("Glink", e.toString());
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(final Activity activity) {
        if (!this.e) {
            b(false);
        } else if (TextUtils.isEmpty(this.c)) {
            OAuthLogin.getInstance().startOauthLoginActivity(activity, this.g);
        } else {
            com.naver.glink.android.sdk.ui.a.a(activity.getFragmentManager(), this.c, new a.AbstractDialogInterfaceOnClickListenerC0079a(this.d) { // from class: com.naver.glink.android.sdk.login.c.3
                @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a
                public void a(DialogInterface dialogInterface, int i) {
                    OAuthLogin.getInstance().startOauthLoginActivity(activity, c.this.g);
                }
            });
        }
    }

    /* JADX INFO: compiled from: NaverLoginBuilder.java */
    private static class a extends AsyncTask<Void, Void, String> {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        private Context f150a;
        private InterfaceC0078a b;

        /* JADX INFO: renamed from: com.naver.glink.android.sdk.login.c$a$a, reason: collision with other inner class name */
        /* JADX INFO: compiled from: NaverLoginBuilder.java */
        interface InterfaceC0078a {
            void a(String str);
        }

        a(Context context, InterfaceC0078a interfaceC0078a) {
            this.f150a = context;
            this.b = interfaceC0078a;
        }

        @Override // android.os.AsyncTask
        protected void onPreExecute() {
            g.a(this.f150a, (CharSequence) null);
        }

        /* JADX INFO: Access modifiers changed from: protected */
        @Override // android.os.AsyncTask
        /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
        public String doInBackground(Void... voidArr) {
            return OAuthLogin.getInstance().refreshAccessToken(this.f150a);
        }

        /* JADX INFO: Access modifiers changed from: protected */
        @Override // android.os.AsyncTask
        /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
        public void onPostExecute(String str) {
            InterfaceC0078a interfaceC0078a = this.b;
            if (interfaceC0078a != null) {
                interfaceC0078a.a(str);
            }
            g.a();
        }
    }
}
