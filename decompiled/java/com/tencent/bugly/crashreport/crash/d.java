package com.tencent.bugly.crashreport.crash;

import android.content.Context;
import com.tencent.bugly.crashreport.common.strategy.StrategyBean;
import com.tencent.bugly.proguard.w;
import com.tencent.bugly.proguard.x;
import com.tencent.bugly.proguard.y;
import com.tencent.bugly.proguard.z;
import java.util.LinkedHashMap;
import java.util.Map;

/* JADX INFO: compiled from: BUGLY */
/* JADX INFO: loaded from: classes5.dex */
public final class d {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static d f599a;
    private com.tencent.bugly.crashreport.common.strategy.a b;
    private com.tencent.bugly.crashreport.common.info.a c;
    private b d;
    private Context e;

    static /* synthetic */ void a(d dVar) {
        x.c("[ExtraCrashManager] Trying to notify Bugly agents.", new Object[0]);
        try {
            Class<?> cls = Class.forName("com.tencent.bugly.agent.GameAgent");
            dVar.c.getClass();
            z.a(cls, "sdkPackageName", "com.tencent.bugly", (Object) null);
            x.c("[ExtraCrashManager] Bugly game agent has been notified.", new Object[0]);
        } catch (Throwable unused) {
            x.a("[ExtraCrashManager] no game agent", new Object[0]);
        }
    }

    static /* synthetic */ void a(d dVar, Thread thread, int i, String str, String str2, String str3, Map map) {
        String str4;
        String str5;
        String str6;
        Thread threadCurrentThread = thread == null ? Thread.currentThread() : thread;
        if (i == 4) {
            str4 = "Unity";
        } else if (i == 5 || i == 6) {
            str4 = "Cocos";
        } else {
            if (i != 8) {
                x.d("[ExtraCrashManager] Unknown extra crash type: %d", Integer.valueOf(i));
                return;
            }
            str4 = "H5";
        }
        x.e("[ExtraCrashManager] %s Crash Happen", str4);
        try {
            if (!dVar.b.b()) {
                x.d("[ExtraCrashManager] There is no remote strategy, but still store it.", new Object[0]);
            }
            StrategyBean strategyBeanC = dVar.b.c();
            if (strategyBeanC.g || !dVar.b.b()) {
                if (i == 5 || i == 6) {
                    if (!strategyBeanC.l) {
                        x.e("[ExtraCrashManager] %s report is disabled.", str4);
                        x.e("[ExtraCrashManager] Successfully handled.", new Object[0]);
                        return;
                    }
                } else if (i == 8 && !strategyBeanC.m) {
                    x.e("[ExtraCrashManager] %s report is disabled.", str4);
                    x.e("[ExtraCrashManager] Successfully handled.", new Object[0]);
                    return;
                }
                int i2 = i != 8 ? i : 5;
                CrashDetailBean crashDetailBean = new CrashDetailBean();
                crashDetailBean.C = com.tencent.bugly.crashreport.common.info.b.j();
                crashDetailBean.D = com.tencent.bugly.crashreport.common.info.b.h();
                crashDetailBean.E = com.tencent.bugly.crashreport.common.info.b.l();
                crashDetailBean.F = dVar.c.p();
                crashDetailBean.G = dVar.c.o();
                crashDetailBean.H = dVar.c.q();
                crashDetailBean.w = z.a(dVar.e, c.e, (String) null);
                crashDetailBean.b = i2;
                crashDetailBean.e = dVar.c.h();
                crashDetailBean.f = dVar.c.k;
                crashDetailBean.g = dVar.c.v();
                crashDetailBean.m = dVar.c.g();
                crashDetailBean.n = str;
                crashDetailBean.o = str2;
                str5 = "";
                if (str3 != null) {
                    String[] strArrSplit = str3.split("\n");
                    str5 = strArrSplit.length > 0 ? strArrSplit[0] : "";
                    str6 = str3;
                } else {
                    str6 = "";
                }
                crashDetailBean.p = str5;
                crashDetailBean.q = str6;
                crashDetailBean.r = System.currentTimeMillis();
                crashDetailBean.u = z.a(crashDetailBean.q.getBytes());
                crashDetailBean.z = z.a(c.f, false);
                crashDetailBean.A = dVar.c.d;
                crashDetailBean.B = threadCurrentThread.getName() + "(" + threadCurrentThread.getId() + ")";
                crashDetailBean.I = dVar.c.x();
                crashDetailBean.h = dVar.c.u();
                crashDetailBean.M = dVar.c.f575a;
                crashDetailBean.N = dVar.c.a();
                if (!c.a().n()) {
                    dVar.d.d(crashDetailBean);
                }
                crashDetailBean.Q = dVar.c.E();
                crashDetailBean.R = dVar.c.F();
                crashDetailBean.S = dVar.c.y();
                crashDetailBean.T = dVar.c.D();
                crashDetailBean.y = y.a();
                if (crashDetailBean.O == null) {
                    crashDetailBean.O = new LinkedHashMap();
                }
                if (map != null) {
                    crashDetailBean.O.putAll(map);
                }
                b.a(str4, z.a(), dVar.c.d, threadCurrentThread.getName(), str + "\n" + str2 + "\n" + str3, crashDetailBean);
                if (!dVar.d.a(crashDetailBean)) {
                    dVar.d.a(crashDetailBean, 3000L, false);
                }
                x.e("[ExtraCrashManager] Successfully handled.", new Object[0]);
                return;
            }
            x.e("[ExtraCrashManager] Crash report was closed by remote , will not upload to Bugly , print local for helpful!", new Object[0]);
            b.a(str4, z.a(), dVar.c.d, threadCurrentThread.getName(), str + "\n" + str2 + "\n" + str3, null);
            x.e("[ExtraCrashManager] Successfully handled.", new Object[0]);
        } catch (Throwable th) {
            try {
                if (!x.a(th)) {
                    th.printStackTrace();
                }
                x.e("[ExtraCrashManager] Successfully handled.", new Object[0]);
            } catch (Throwable th2) {
                x.e("[ExtraCrashManager] Successfully handled.", new Object[0]);
                throw th2;
            }
        }
    }

    private d(Context context) {
        c cVarA = c.a();
        if (cVarA == null) {
            return;
        }
        this.b = com.tencent.bugly.crashreport.common.strategy.a.a();
        this.c = com.tencent.bugly.crashreport.common.info.a.a(context);
        this.d = cVarA.p;
        this.e = context;
        w.a().a(new Runnable() { // from class: com.tencent.bugly.crashreport.crash.d.1
            @Override // java.lang.Runnable
            public final void run() {
                d.a(d.this);
            }
        });
    }

    public static d a(Context context) {
        if (f599a == null) {
            f599a = new d(context);
        }
        return f599a;
    }

    public static void a(final Thread thread, final int i, final String str, final String str2, final String str3, final Map<String, String> map) {
        w.a().a(new Runnable() { // from class: com.tencent.bugly.crashreport.crash.d.2
            @Override // java.lang.Runnable
            public final void run() {
                try {
                    if (d.f599a != null) {
                        d.a(d.f599a, thread, i, str, str2, str3, map);
                    } else {
                        x.e("[ExtraCrashManager] Extra crash manager has not been initialized.", new Object[0]);
                    }
                } catch (Throwable th) {
                    if (!x.b(th)) {
                        th.printStackTrace();
                    }
                    x.e("[ExtraCrashManager] Crash error %s %s %s", str, str2, str3);
                }
            }
        });
    }
}
