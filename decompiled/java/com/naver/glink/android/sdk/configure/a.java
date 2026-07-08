package com.naver.glink.android.sdk.configure;

import com.naver.glink.android.sdk.ChannelCodes;
import com.naver.glink.android.sdk.a.g;
import com.naver.glink.android.sdk.model.BaseModel;

/* JADX INFO: compiled from: SdkConfigure.java */
/* JADX INFO: loaded from: classes5.dex */
public class a extends BaseModel {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public final String f129a;
    public final SdkBuildPhase b;
    public final com.naver.glink.android.sdk.configure.b c;
    public final b d;
    public final b e;
    private final String f;

    private a(C0074a c0074a) {
        this.f129a = c0074a.f130a;
        this.b = c0074a.b;
        this.c = c0074a.c;
        this.d = c0074a.d;
        this.e = c0074a.e;
        this.f = c0074a.f;
    }

    public String a() {
        if (e()) {
            String strA = g.a(com.naver.glink.android.sdk.c.k());
            return strA != null ? strA : this.f;
        }
        return ChannelCodes.KOREAN;
    }

    public boolean b() {
        return a(a());
    }

    public boolean a(String str) {
        return d() && ChannelCodes.KOREAN.equals(str);
    }

    public boolean c() {
        return !b();
    }

    public boolean d() {
        b bVar = this.d;
        return (bVar == null || bVar.f131a == 0) ? false : true;
    }

    public boolean e() {
        b bVar = this.e;
        return (bVar == null || bVar.f131a == 0) ? false : true;
    }

    public static C0074a a(a aVar) {
        return new C0074a();
    }

    public static a f() {
        return a((a) null).a(new b(0, "", "")).b(new b(0, "", "")).a(com.naver.glink.android.sdk.configure.b.a()).a();
    }

    /* JADX INFO: compiled from: SdkConfigure.java */
    public static class b {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        public final int f131a;
        public final String b;
        public final String c;

        public b(int i, String str, String str2) {
            this.f131a = i;
            this.b = str;
            this.c = str2;
        }
    }

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.configure.a$a, reason: collision with other inner class name */
    /* JADX INFO: compiled from: SdkConfigure.java */
    public static class C0074a {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        private String f130a;
        private SdkBuildPhase b;
        private com.naver.glink.android.sdk.configure.b c;
        private b d;
        private b e;
        private String f;

        private C0074a(a aVar) {
            this.b = SdkBuildPhase.REAL;
            if (aVar != null) {
                this.f130a = aVar.f129a;
                this.b = aVar.b;
                this.c = aVar.c;
                this.d = aVar.d;
                this.e = aVar.e;
                this.f = aVar.f;
            }
        }

        public C0074a a(String str) {
            this.f130a = str;
            return this;
        }

        public C0074a a(SdkBuildPhase sdkBuildPhase) {
            this.b = sdkBuildPhase;
            return this;
        }

        public C0074a a(com.naver.glink.android.sdk.configure.b bVar) {
            this.c = bVar;
            return this;
        }

        public C0074a a(b bVar) {
            this.d = bVar;
            return this;
        }

        public C0074a b(b bVar) {
            this.e = bVar;
            return this;
        }

        public C0074a b(String str) {
            this.f = str;
            return this;
        }

        public a a() {
            return new a(this);
        }
    }
}
