package com.naver.glink.android.sdk.configure;

import android.content.res.Resources;
import android.text.TextUtils;
import com.naver.glink.android.sdk.R;

/* JADX INFO: compiled from: SdkHosts.java */
/* JADX INFO: loaded from: classes5.dex */
public class b {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public final String f132a;
    public final String b;
    public final String c;
    public final String d;
    public final String e;
    public final String f;
    public final String g;

    private b(Resources resources, String str) {
        if (resources == null) {
            this.f132a = "";
            this.b = "";
            this.c = "";
            this.d = "";
            this.e = "";
            this.f = "";
            this.g = "";
            return;
        }
        this.f132a = resources.getString(R.string.hosts_glink);
        this.b = resources.getString(R.string.hosts_attach);
        this.c = resources.getString(R.string.hosts_article);
        this.d = TextUtils.isEmpty(str) ? resources.getString(R.string.hosts_plug) : str;
        this.e = resources.getString(R.string.hosts_upphoto);
        this.f = resources.getString(R.string.hosts_phinf);
        this.g = resources.getString(R.string.hosts_playlog);
    }

    public static b a(Resources resources) {
        return new b(resources, null);
    }

    public static b a(Resources resources, String str) {
        return new b(resources, str);
    }

    static b a() {
        return new b(null, null);
    }
}
