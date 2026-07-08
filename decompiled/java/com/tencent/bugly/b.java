package com.tencent.bugly;

import android.content.Context;
import android.util.Log;
import com.tencent.bugly.proguard.p;
import com.tencent.bugly.proguard.x;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: compiled from: BUGLY */
/* JADX INFO: loaded from: classes5.dex */
public final class b {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public static boolean f561a = true;
    public static List<a> b = new ArrayList();
    public static boolean c;
    private static p d;
    private static boolean e;

    private static boolean a(com.tencent.bugly.crashreport.common.info.a aVar) {
        List<String> list = aVar.p;
        aVar.getClass();
        return list != null && list.contains("bugly");
    }

    public static synchronized void a(Context context) {
        a(context, null);
    }

    public static synchronized void a(Context context, BuglyStrategy buglyStrategy) {
        if (e) {
            x.d("[init] initial Multi-times, ignore this.", new Object[0]);
            return;
        }
        if (context == null) {
            Log.w(x.f647a, "[init] context of init() is null, check it.");
            return;
        }
        com.tencent.bugly.crashreport.common.info.a aVarA = com.tencent.bugly.crashreport.common.info.a.a(context);
        if (a(aVarA)) {
            f561a = false;
            return;
        }
        String strF = aVarA.f();
        if (strF == null) {
            Log.e(x.f647a, "[init] meta data of BUGLY_APPID in AndroidManifest.xml should be set.");
        } else {
            a(context, strF, aVarA.v, buglyStrategy);
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:80:0x0217 A[Catch: all -> 0x022a, TryCatch #1 {, blocks: (B:4:0x0009, B:6:0x000e, B:10:0x0019, B:14:0x0024, B:18:0x002e, B:20:0x0032, B:21:0x006e, B:23:0x00b0, B:26:0x00b4, B:28:0x00c2, B:30:0x00d0, B:32:0x00d6, B:33:0x00ec, B:34:0x00fb, B:36:0x0101, B:38:0x010b, B:40:0x0113, B:41:0x0129, B:47:0x0159, B:53:0x016d, B:55:0x0177, B:57:0x017f, B:58:0x0195, B:59:0x01a4, B:61:0x01aa, B:63:0x01b2, B:64:0x01c8, B:65:0x01d4, B:42:0x013d, B:44:0x0148, B:46:0x0152, B:50:0x0166, B:52:0x016a, B:67:0x01e1, B:77:0x020f, B:78:0x0212, B:80:0x0217, B:82:0x021e, B:74:0x0206, B:76:0x020c, B:69:0x01e9, B:71:0x01f9), top: B:90:0x0009, inners: #0, #2 }] */
    /* JADX WARN: Removed duplicated region for block: B:81:0x021c  */
    /* JADX WARN: Removed duplicated region for block: B:88:0x01e9 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static synchronized void a(android.content.Context r19, java.lang.String r20, boolean r21, com.tencent.bugly.BuglyStrategy r22) {
        /*
            Method dump skipped, instruction units count: 557
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.tencent.bugly.b.a(android.content.Context, java.lang.String, boolean, com.tencent.bugly.BuglyStrategy):void");
    }

    public static synchronized void a(a aVar) {
        if (!b.contains(aVar)) {
            b.add(aVar);
        }
    }
}
