package com.tencent.bugly.proguard;

import java.util.HashMap;
import java.util.Map;

/* JADX INFO: compiled from: BUGLY */
/* JADX INFO: loaded from: classes5.dex */
public final class at extends k {
    private static Map<String, String> i;

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public long f624a = 0;
    public byte b = 0;
    public String c = "";
    public String d = "";
    public String e = "";
    public Map<String, String> f = null;
    public String g = "";
    public boolean h = true;

    @Override // com.tencent.bugly.proguard.k
    public final void a(j jVar) {
        jVar.a(this.f624a, 0);
        jVar.a(this.b, 1);
        String str = this.c;
        if (str != null) {
            jVar.a(str, 2);
        }
        String str2 = this.d;
        if (str2 != null) {
            jVar.a(str2, 3);
        }
        String str3 = this.e;
        if (str3 != null) {
            jVar.a(str3, 4);
        }
        Map<String, String> map = this.f;
        if (map != null) {
            jVar.a((Map) map, 5);
        }
        String str4 = this.g;
        if (str4 != null) {
            jVar.a(str4, 6);
        }
        jVar.a(this.h, 7);
    }

    static {
        HashMap map = new HashMap();
        i = map;
        map.put("", "");
    }

    @Override // com.tencent.bugly.proguard.k
    public final void a(i iVar) {
        this.f624a = iVar.a(this.f624a, 0, true);
        this.b = iVar.a(this.b, 1, true);
        this.c = iVar.b(2, false);
        this.d = iVar.b(3, false);
        this.e = iVar.b(4, false);
        this.f = (Map) iVar.a(i, 5, false);
        this.g = iVar.b(6, false);
        this.h = iVar.a(7, false);
    }
}
