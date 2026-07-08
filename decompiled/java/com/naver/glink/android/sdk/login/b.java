package com.naver.glink.android.sdk.login;

import android.app.Activity;
import com.naver.glink.android.sdk.Glink;
import com.naver.glink.android.sdk.ui.a;
import java.lang.ref.WeakReference;

/* JADX INFO: compiled from: LoginBuilders.java */
/* JADX INFO: loaded from: classes5.dex */
public class b {

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.login.b$b, reason: collision with other inner class name */
    /* JADX INFO: compiled from: LoginBuilders.java */
    public interface InterfaceC0077b {
        InterfaceC0077b a(String str, a.AbstractDialogInterfaceOnClickListenerC0079a abstractDialogInterfaceOnClickListenerC0079a);

        InterfaceC0077b a(boolean z);

        void a();
    }

    /* JADX INFO: compiled from: LoginBuilders.java */
    static abstract class a implements InterfaceC0077b {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        protected final WeakReference<Activity> f145a;
        protected final Glink.OnLoggedInListener b;
        protected String c;
        protected a.AbstractDialogInterfaceOnClickListenerC0079a d;
        protected boolean e = true;

        a(Activity activity, Glink.OnLoggedInListener onLoggedInListener) {
            this.f145a = new WeakReference<>(activity);
            this.b = onLoggedInListener;
        }

        @Override // com.naver.glink.android.sdk.login.b.InterfaceC0077b
        /* JADX INFO: renamed from: b, reason: merged with bridge method [inline-methods] */
        public a a(String str, a.AbstractDialogInterfaceOnClickListenerC0079a abstractDialogInterfaceOnClickListenerC0079a) {
            this.c = str;
            this.d = abstractDialogInterfaceOnClickListenerC0079a;
            return this;
        }

        @Override // com.naver.glink.android.sdk.login.b.InterfaceC0077b
        public InterfaceC0077b a(boolean z) {
            this.e = z;
            return this;
        }
    }
}
