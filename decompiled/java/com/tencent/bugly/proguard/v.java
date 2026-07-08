package com.tencent.bugly.proguard;

import android.content.Context;
import android.os.Process;
import com.tencent.bugly.crashreport.common.strategy.StrategyBean;
import com.tencent.mm.opensdk.constants.ConstantsAPI;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

/* JADX INFO: compiled from: BUGLY */
/* JADX INFO: loaded from: classes5.dex */
public final class v implements Runnable {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private int f645a;
    private int b;
    private final Context c;
    private final int d;
    private final byte[] e;
    private final com.tencent.bugly.crashreport.common.info.a f;
    private final com.tencent.bugly.crashreport.common.strategy.a g;
    private final s h;
    private final u i;
    private final int j;
    private final t k;
    private final t l;
    private String m;
    private final String n;
    private final Map<String, String> o;
    private int p;
    private long q;
    private long r;
    private boolean s;
    private boolean t;

    public v(Context context, int i, int i2, byte[] bArr, String str, String str2, t tVar, boolean z, boolean z2) {
        this(context, i, i2, bArr, str, str2, tVar, z, 2, 30000, z2, null);
    }

    public v(Context context, int i, int i2, byte[] bArr, String str, String str2, t tVar, boolean z, int i3, int i4, boolean z2, Map<String, String> map) {
        this.f645a = 2;
        this.b = 30000;
        this.m = null;
        this.p = 0;
        this.q = 0L;
        this.r = 0L;
        this.s = true;
        this.t = false;
        this.c = context;
        this.f = com.tencent.bugly.crashreport.common.info.a.a(context);
        this.e = bArr;
        this.g = com.tencent.bugly.crashreport.common.strategy.a.a();
        this.h = s.a(context);
        this.i = u.a();
        this.j = i;
        this.m = str;
        this.n = str2;
        this.k = tVar;
        this.l = null;
        this.s = z;
        this.d = i2;
        if (i3 > 0) {
            this.f645a = i3;
        }
        if (i4 > 0) {
            this.b = i4;
        }
        this.t = z2;
        this.o = map;
    }

    /* JADX WARN: Removed duplicated region for block: B:11:0x0017  */
    /* JADX WARN: Removed duplicated region for block: B:12:0x001a  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private void a(com.tencent.bugly.proguard.aq r4, boolean r5, int r6, java.lang.String r7, int r8) {
        /*
            r3 = this;
            int r4 = r3.d
            r0 = 630(0x276, float:8.83E-43)
            if (r4 == r0) goto L1a
            r0 = 640(0x280, float:8.97E-43)
            if (r4 == r0) goto L17
            r0 = 830(0x33e, float:1.163E-42)
            if (r4 == r0) goto L1a
            r0 = 840(0x348, float:1.177E-42)
            if (r4 == r0) goto L17
            java.lang.String r4 = java.lang.String.valueOf(r4)
            goto L1c
        L17:
            java.lang.String r4 = "userinfo"
            goto L1c
        L1a:
            java.lang.String r4 = "crash"
        L1c:
            r0 = 1
            r1 = 0
            if (r5 == 0) goto L2a
            java.lang.Object[] r6 = new java.lang.Object[r0]
            r6[r1] = r4
            java.lang.String r4 = "[Upload] Success: %s"
            com.tencent.bugly.proguard.x.a(r4, r6)
            goto L47
        L2a:
            java.lang.Integer r6 = java.lang.Integer.valueOf(r6)
            r2 = 3
            java.lang.Object[] r2 = new java.lang.Object[r2]
            r2[r1] = r6
            r2[r0] = r4
            r4 = 2
            r2[r4] = r7
            java.lang.String r4 = "[Upload] Failed to upload(%d) %s: %s"
            com.tencent.bugly.proguard.x.e(r4, r2)
            boolean r4 = r3.s
            if (r4 == 0) goto L47
            com.tencent.bugly.proguard.u r4 = r3.i
            r6 = 0
            r4.a(r8, r6)
        L47:
            long r6 = r3.q
            long r0 = r3.r
            long r6 = r6 + r0
            r0 = 0
            int r4 = (r6 > r0 ? 1 : (r6 == r0 ? 0 : -1))
            if (r4 <= 0) goto L67
            com.tencent.bugly.proguard.u r4 = r3.i
            boolean r6 = r3.t
            long r6 = r4.a(r6)
            long r0 = r3.q
            long r6 = r6 + r0
            long r0 = r3.r
            long r6 = r6 + r0
            com.tencent.bugly.proguard.u r4 = r3.i
            boolean r8 = r3.t
            r4.a(r6, r8)
        L67:
            com.tencent.bugly.proguard.t r4 = r3.k
            if (r4 == 0) goto L6e
            r4.a(r5)
        L6e:
            com.tencent.bugly.proguard.t r4 = r3.l
            if (r4 == 0) goto L75
            r4.a(r5)
        L75:
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: com.tencent.bugly.proguard.v.a(com.tencent.bugly.proguard.aq, boolean, int, java.lang.String, int):void");
    }

    private static boolean a(aq aqVar, com.tencent.bugly.crashreport.common.info.a aVar, com.tencent.bugly.crashreport.common.strategy.a aVar2) {
        if (aqVar == null) {
            x.d("resp == null!", new Object[0]);
            return false;
        }
        if (aqVar.f621a != 0) {
            x.e("resp result error %d", Byte.valueOf(aqVar.f621a));
            return false;
        }
        try {
            if (!z.a(aqVar.d) && !com.tencent.bugly.crashreport.common.info.a.b().i().equals(aqVar.d)) {
                p.a().a(com.tencent.bugly.crashreport.common.strategy.a.f578a, "gateway", aqVar.d.getBytes("UTF-8"), (o) null, true);
                aVar.d(aqVar.d);
            }
            if (!z.a(aqVar.f) && !com.tencent.bugly.crashreport.common.info.a.b().j().equals(aqVar.f)) {
                p.a().a(com.tencent.bugly.crashreport.common.strategy.a.f578a, "device", aqVar.f.getBytes("UTF-8"), (o) null, true);
                aVar.e(aqVar.f);
            }
        } catch (Throwable th) {
            x.a(th);
        }
        aVar.j = aqVar.e;
        if (aqVar.b == 510) {
            if (aqVar.c == null) {
                x.e("[Upload] Strategy data is null. Response cmd: %d", Integer.valueOf(aqVar.b));
                return false;
            }
            as asVar = (as) a.a(aqVar.c, as.class);
            if (asVar == null) {
                x.e("[Upload] Failed to decode strategy from server. Response cmd: %d", Integer.valueOf(aqVar.b));
                return false;
            }
            aVar2.a(asVar);
        }
        return true;
    }

    @Override // java.lang.Runnable
    public final void run() {
        com.tencent.bugly.crashreport.common.strategy.a aVar;
        byte[] bArrA;
        Map<String, String> map;
        String str;
        long j;
        String str2 = "Bugly-Version";
        try {
            this.p = 0;
            this.q = 0L;
            this.r = 0L;
            byte[] bArrA2 = this.e;
            if (com.tencent.bugly.crashreport.common.info.b.b(this.c) == null) {
                a(null, false, 0, "network is not available", 0);
                return;
            }
            if (bArrA2 != null && bArrA2.length != 0) {
                int i = 1;
                x.c("[Upload] Run upload task with cmd: %d", Integer.valueOf(this.d));
                if (this.c != null && this.f != null && (aVar = this.g) != null && this.h != null) {
                    StrategyBean strategyBeanC = aVar.c();
                    if (strategyBeanC == null) {
                        a(null, false, 0, "illegal local strategy", 0);
                        return;
                    }
                    HashMap map2 = new HashMap();
                    map2.put("prodId", this.f.f());
                    map2.put("bundleId", this.f.c);
                    map2.put("appVer", this.f.k);
                    Map<String, String> map3 = this.o;
                    if (map3 != null) {
                        map2.putAll(map3);
                    }
                    if (this.s) {
                        map2.put("cmd", Integer.toString(this.d));
                        map2.put(ConstantsAPI.Token.WX_TOKEN_PLATFORMID_KEY, Byte.toString((byte) 1));
                        map2.put("sdkVer", this.f.f);
                        map2.put("strategylastUpdateTime", Long.toString(strategyBeanC.p));
                        if (!this.i.a(map2)) {
                            a(null, false, 0, "failed to add security info to HTTP headers", 0);
                            return;
                        }
                        byte[] bArrA3 = z.a(bArrA2, 2);
                        if (bArrA3 == null) {
                            a(null, false, 0, "failed to zip request body", 0);
                            return;
                        }
                        bArrA2 = this.i.a(bArrA3);
                        if (bArrA2 == null) {
                            a(null, false, 0, "failed to encrypt request body", 0);
                            return;
                        }
                    }
                    this.i.a(this.j, System.currentTimeMillis());
                    String strA = this.m;
                    int i2 = 0;
                    int i3 = -1;
                    int i4 = 0;
                    while (true) {
                        int i5 = i4 + 1;
                        if (i4 < this.f645a) {
                            if (i5 > i) {
                                Object[] objArr = new Object[i];
                                objArr[0] = Integer.valueOf(i5);
                                x.d("[Upload] Failed to upload last time, wait and try(%d) again.", objArr);
                                z.b(this.b);
                                if (i5 == this.f645a) {
                                    Object[] objArr2 = new Object[i];
                                    objArr2[0] = this.n;
                                    x.d("[Upload] Use the back-up url at the last time: %s", objArr2);
                                    strA = this.n;
                                }
                            }
                            Object[] objArr3 = new Object[i];
                            objArr3[0] = Integer.valueOf(bArrA2.length);
                            x.c("[Upload] Send %d bytes", objArr3);
                            if (this.s) {
                                strA = a(strA);
                            }
                            Integer numValueOf = Integer.valueOf(this.d);
                            Integer numValueOf2 = Integer.valueOf(Process.myPid());
                            Integer numValueOf3 = Integer.valueOf(Process.myTid());
                            Object[] objArr4 = new Object[4];
                            objArr4[0] = strA;
                            objArr4[i] = numValueOf;
                            objArr4[2] = numValueOf2;
                            objArr4[3] = numValueOf3;
                            x.c("[Upload] Upload to %s with cmd %d (pid=%d | tid=%d).", objArr4);
                            bArrA = this.h.a(strA, bArrA2, this, map2);
                            if (bArrA == null) {
                                Object[] objArr5 = new Object[2];
                                objArr5[0] = Integer.valueOf(i);
                                objArr5[i] = "Failed to upload for no response!";
                                x.e("[Upload] Failed to upload(%d): %s", objArr5);
                                i4 = i5;
                                i2 = 1;
                            } else {
                                map = this.h.f640a;
                                if (!this.s) {
                                    break;
                                }
                                if (map == null || map.size() == 0) {
                                    str = str2;
                                    j = 0;
                                    x.d("[Upload] Headers is empty.", new Object[0]);
                                } else {
                                    if (!map.containsKey("status")) {
                                        Object[] objArr6 = new Object[i];
                                        objArr6[0] = "status";
                                        x.d("[Upload] Headers does not contain %s", objArr6);
                                    } else if (map.containsKey(str2)) {
                                        String str3 = map.get(str2);
                                        if (str3.contains("bugly")) {
                                            str = str2;
                                            Object[] objArr7 = new Object[i];
                                            objArr7[0] = str3;
                                            x.c("[Upload] Bugly version from headers is: %s", objArr7);
                                            try {
                                                i3 = Integer.parseInt(map.get("status"));
                                                x.c("[Upload] Status from server is %d (pid=%d | tid=%d).", Integer.valueOf(i3), Integer.valueOf(Process.myPid()), Integer.valueOf(Process.myTid()));
                                                if (i3 != 0) {
                                                    if (i3 == 2) {
                                                        if (this.q + this.r > 0) {
                                                            this.i.a(this.i.a(this.t) + this.q + this.r, this.t);
                                                        }
                                                        this.i.a(i3, (aq) null);
                                                        x.a("[Upload] Session ID is invalid, will try again immediately (pid=%d | tid=%d).", Integer.valueOf(Process.myPid()), Integer.valueOf(Process.myTid()));
                                                        this.i.a(this.j, this.d, this.e, this.m, this.n, this.k, this.f645a, this.b, true, this.o);
                                                        return;
                                                    }
                                                    a(null, false, 1, "status of server is " + i3, i3);
                                                    return;
                                                }
                                            } catch (Throwable unused) {
                                                j = 0;
                                                x.e("[Upload] Failed to upload(%d): %s", 1, "[Upload] Failed to upload for format of status header is invalid: " + Integer.toString(i3));
                                                i4 = i5;
                                                str2 = str;
                                                i2 = 1;
                                                i = 1;
                                            }
                                        } else {
                                            Object[] objArr8 = new Object[i];
                                            objArr8[0] = str3;
                                            x.d("[Upload] Bugly version is not valid: %s", objArr8);
                                        }
                                    } else {
                                        Object[] objArr9 = new Object[i];
                                        objArr9[0] = str2;
                                        x.d("[Upload] Headers does not contain %s", objArr9);
                                    }
                                    str = str2;
                                    j = 0;
                                }
                                x.c("[Upload] Headers from server is not valid, just try again (pid=%d | tid=%d).", Integer.valueOf(Process.myPid()), Integer.valueOf(Process.myTid()));
                                x.e("[Upload] Failed to upload(%d): %s", 1, "[Upload] Failed to upload for no status header.");
                                if (map != null) {
                                    for (Map.Entry<String, String> entry : map.entrySet()) {
                                        x.c(String.format("[key]: %s, [value]: %s", entry.getKey(), entry.getValue()), new Object[0]);
                                    }
                                }
                                x.c("[Upload] Failed to upload for no status header.", new Object[0]);
                                i4 = i5;
                                str2 = str;
                                i2 = 1;
                                i = 1;
                            }
                        } else {
                            a(null, false, i2, "failed after many attempts", 0);
                            return;
                        }
                    }
                    x.c("[Upload] Received %d bytes", Integer.valueOf(bArrA.length));
                    if (this.s) {
                        if (bArrA.length == 0) {
                            for (Map.Entry<String, String> entry2 : map.entrySet()) {
                                x.c("[Upload] HTTP headers from server: key = %s, value = %s", entry2.getKey(), entry2.getValue());
                            }
                            a(null, false, 1, "response data from server is empty", 0);
                            return;
                        }
                        byte[] bArrB = this.i.b(bArrA);
                        if (bArrB == null) {
                            a(null, false, 1, "failed to decrypt response from server", 0);
                            return;
                        }
                        bArrA = z.b(bArrB, 2);
                        if (bArrA == null) {
                            a(null, false, 1, "failed unzip(Gzip) response from server", 0);
                            return;
                        }
                    }
                    aq aqVarA = a.a(bArrA, this.s);
                    if (aqVarA == null) {
                        a(null, false, 1, "failed to decode response package", 0);
                        return;
                    }
                    if (this.s) {
                        this.i.a(i3, aqVarA);
                    }
                    x.c("[Upload] Response cmd is: %d, length of sBuffer is: %d", Integer.valueOf(aqVarA.b), Integer.valueOf(aqVarA.c == null ? 0 : aqVarA.c.length));
                    if (!a(aqVarA, this.f, this.g)) {
                        a(aqVarA, false, 2, "failed to process response package", 0);
                        return;
                    } else {
                        a(aqVarA, true, 2, "successfully uploaded", 0);
                        return;
                    }
                }
                a(null, false, 0, "illegal access error", 0);
                return;
            }
            a(null, false, 0, "request package is empty!", 0);
        } catch (Throwable th) {
            if (x.a(th)) {
                return;
            }
            th.printStackTrace();
        }
    }

    public final void a(long j) {
        this.p++;
        this.q += j;
    }

    public final void b(long j) {
        this.r += j;
    }

    private static String a(String str) {
        if (z.a(str)) {
            return str;
        }
        try {
            return String.format("%s?aid=%s", str, UUID.randomUUID().toString());
        } catch (Throwable th) {
            x.a(th);
            return str;
        }
    }
}
