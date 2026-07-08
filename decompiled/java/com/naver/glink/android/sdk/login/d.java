package com.naver.glink.android.sdk.login;

import android.app.Activity;
import android.content.Context;
import android.content.DialogInterface;
import android.text.TextUtils;
import com.naver.glink.android.sdk.Glink;
import com.naver.glink.android.sdk.login.b;
import com.naver.glink.android.sdk.login.neoid.NeoIdSdkManager;
import com.naver.glink.android.sdk.ui.a;

/* JADX INFO: compiled from: NeoIdLoginBuilder.java */
/* JADX INFO: loaded from: classes5.dex */
public class d extends b.a {
    private boolean f;

    @Override // com.naver.glink.android.sdk.login.b.a, com.naver.glink.android.sdk.login.b.InterfaceC0077b
    public /* bridge */ /* synthetic */ b.InterfaceC0077b a(boolean z) {
        return super.a(z);
    }

    @Override // com.naver.glink.android.sdk.login.b.a
    /* JADX INFO: renamed from: b */
    public /* bridge */ /* synthetic */ b.a a(String str, a.AbstractDialogInterfaceOnClickListenerC0079a abstractDialogInterfaceOnClickListenerC0079a) {
        return super.a(str, abstractDialogInterfaceOnClickListenerC0079a);
    }

    public d(Activity activity, Glink.OnLoggedInListener onLoggedInListener) {
        super(activity, onLoggedInListener);
    }

    @Override // com.naver.glink.android.sdk.login.b.InterfaceC0077b
    public void a() {
        Activity activity = this.f145a.get();
        if (activity == null) {
            return;
        }
        a.b.a((Context) activity);
        int i = AnonymousClass3.f153a[NeoIdSdkManager.c().ordinal()];
        if (i != 2) {
            if (i != 3) {
                return;
            }
            b(true);
        } else if (!this.e) {
            b(false);
        } else if (TextUtils.isEmpty(this.c) || this.f) {
            NeoIdSdkManager.a(activity, new Glink.OnLoggedInListener() { // from class: com.naver.glink.android.sdk.login.d.1
                @Override // com.naver.glink.android.sdk.Glink.OnLoggedInListener
                public void onLoggedIn(boolean z) {
                    d.this.b(z);
                }
            });
        } else {
            com.naver.glink.android.sdk.ui.a.a(activity.getFragmentManager(), this.c, new a.AbstractDialogInterfaceOnClickListenerC0079a(this.d) { // from class: com.naver.glink.android.sdk.login.d.2
                @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a
                public void a(DialogInterface dialogInterface, int i2) {
                    d.this.f = true;
                    d.this.a();
                }
            });
        }
    }

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.login.d$3, reason: invalid class name */
    /* JADX INFO: compiled from: NeoIdLoginBuilder.java */
    static /* synthetic */ class AnonymousClass3 {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        static final /* synthetic */ int[] f153a;

        static {
            int[] iArr = new int[NeoIdSdkManager.NeoIdTokenState.values().length];
            f153a = iArr;
            try {
                iArr[NeoIdSdkManager.NeoIdTokenState.NEED_INIT.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                f153a[NeoIdSdkManager.NeoIdTokenState.NEED_LOGIN.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
            try {
                f153a[NeoIdSdkManager.NeoIdTokenState.OK.ordinal()] = 3;
            } catch (NoSuchFieldError unused3) {
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void b(boolean z) {
        Activity activity = this.f145a.get();
        if (activity == null) {
            return;
        }
        if (this.b != null) {
            this.b.onLoggedIn(z);
        }
        if (z) {
            com.naver.glink.android.sdk.c.e(activity);
        }
    }
}
