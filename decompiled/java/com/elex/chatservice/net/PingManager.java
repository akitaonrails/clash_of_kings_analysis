package com.elex.chatservice.net;

import android.os.Handler;
import android.os.Looper;
import android.text.TextUtils;
import android.util.Log;
import com.elex.chatservice.ndk.ECGNativeJniAdapter;
import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;
import java.util.concurrent.Executor;
import java.util.concurrent.Executors;

/* JADX INFO: loaded from: classes3.dex */
public class PingManager {
    private static final String TAG = "PingManager";
    private static volatile PingManager sInstance;
    private final Executor mExecutor = Executors.newFixedThreadPool(2);
    private volatile boolean mStop;

    public interface PingListener {
        void onPing(String str, RTT rtt);

        void onPingException(Exception exc);
    }

    public static PingManager getInstance() {
        if (sInstance == null) {
            synchronized (PingManager.class) {
                if (sInstance == null) {
                    sInstance = new PingManager();
                }
            }
        }
        return sInstance;
    }

    private PingManager() {
    }

    public void queryPingList(String str) {
        queryPingList(str, new PingListener() { // from class: com.elex.chatservice.net.PingManager.1
            @Override // com.elex.chatservice.net.PingManager.PingListener
            public void onPingException(Exception exc) {
            }

            @Override // com.elex.chatservice.net.PingManager.PingListener
            public void onPing(String str2, RTT rtt) {
                PingManager.this.notifyPingResult(str2, rtt);
            }
        });
    }

    public void queryPingList(String str, PingListener pingListener) {
        try {
            this.mStop = false;
            if (TextUtils.isEmpty(str)) {
                throw new IllegalArgumentException("Ping domain list is null!");
            }
            String[] strArrSplit = str.split("#");
            if (strArrSplit == null || strArrSplit.length == 0) {
                throw new IllegalArgumentException("Ping domain list is null!");
            }
            for (String str2 : strArrSplit) {
                this.mExecutor.execute(new PingTask(str2, pingListener));
            }
        } catch (Exception e) {
            Log.e(TAG, "queryPingListCostTime", e);
            if (pingListener != null) {
                pingListener.onPingException(e);
            }
        }
    }

    public void stopPing() {
        this.mStop = true;
    }

    public void notifyPingResult(final String str, final RTT rtt) {
        new Handler(Looper.getMainLooper()).post(new Runnable() { // from class: com.elex.chatservice.net.PingManager.2
            @Override // java.lang.Runnable
            public void run() {
                ECGNativeJniAdapter.notifyIPPingCostTime(str, (int) Math.ceil(rtt.avgTime));
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:71:0x0085 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:75:0x008c A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:86:0x007b A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Type inference failed for: r2v1 */
    /* JADX WARN: Type inference failed for: r2v3, types: [java.io.BufferedReader] */
    /* JADX WARN: Type inference failed for: r2v7 */
    /* JADX WARN: Type inference failed for: r2v8, types: [java.io.BufferedReader] */
    /* JADX WARN: Type inference failed for: r8v0, types: [java.lang.String] */
    /* JADX WARN: Type inference failed for: r8v11 */
    /* JADX WARN: Type inference failed for: r8v2 */
    /* JADX WARN: Type inference failed for: r8v3 */
    /* JADX WARN: Type inference failed for: r8v4 */
    /* JADX WARN: Type inference failed for: r8v5, types: [java.lang.Process] */
    /* JADX WARN: Type inference failed for: r8v7, types: [java.lang.Process] */
    /* JADX WARN: Type inference failed for: r8v9, types: [java.lang.Process] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static java.lang.String execPingCommand(java.lang.String r8) throws java.lang.Throwable {
        /*
            r0 = 0
            java.lang.Runtime r1 = java.lang.Runtime.getRuntime()     // Catch: java.lang.Throwable -> L59 java.lang.Exception -> L5f
            java.lang.Process r8 = r1.exec(r8)     // Catch: java.lang.Throwable -> L59 java.lang.Exception -> L5f
            java.io.InputStream r1 = r8.getInputStream()     // Catch: java.lang.Throwable -> L51 java.lang.Exception -> L56
            java.io.BufferedReader r2 = new java.io.BufferedReader     // Catch: java.lang.Throwable -> L49 java.lang.Exception -> L4e
            java.io.InputStreamReader r3 = new java.io.InputStreamReader     // Catch: java.lang.Throwable -> L49 java.lang.Exception -> L4e
            r3.<init>(r1)     // Catch: java.lang.Throwable -> L49 java.lang.Exception -> L4e
            r2.<init>(r3)     // Catch: java.lang.Throwable -> L49 java.lang.Exception -> L4e
            java.lang.StringBuilder r3 = new java.lang.StringBuilder     // Catch: java.lang.Exception -> L47 java.lang.Throwable -> L95
            r3.<init>()     // Catch: java.lang.Exception -> L47 java.lang.Throwable -> L95
        L1c:
            java.lang.String r4 = r2.readLine()     // Catch: java.lang.Exception -> L47 java.lang.Throwable -> L95
            if (r4 == 0) goto L2b
            r3.append(r4)     // Catch: java.lang.Exception -> L47 java.lang.Throwable -> L95
            java.lang.String r4 = "\n"
            r3.append(r4)     // Catch: java.lang.Exception -> L47 java.lang.Throwable -> L95
            goto L1c
        L2b:
            java.lang.String r0 = r3.toString()     // Catch: java.lang.Exception -> L47 java.lang.Throwable -> L95
            if (r1 == 0) goto L39
            r1.close()     // Catch: java.io.IOException -> L35
            goto L39
        L35:
            r1 = move-exception
            r1.printStackTrace()
        L39:
            if (r8 == 0) goto L3e
            r8.exitValue()     // Catch: java.lang.IllegalThreadStateException -> L3e
        L3e:
            r2.close()     // Catch: java.io.IOException -> L42
            goto L46
        L42:
            r8 = move-exception
            r8.printStackTrace()
        L46:
            return r0
        L47:
            r3 = move-exception
            goto L63
        L49:
            r2 = move-exception
            r7 = r2
            r2 = r0
            r0 = r7
            goto L96
        L4e:
            r3 = move-exception
            r2 = r0
            goto L63
        L51:
            r1 = move-exception
            r2 = r0
            r0 = r1
            r1 = r2
            goto L96
        L56:
            r3 = move-exception
            r1 = r0
            goto L62
        L59:
            r8 = move-exception
            r1 = r0
            r2 = r1
            r0 = r8
            r8 = r2
            goto L96
        L5f:
            r3 = move-exception
            r8 = r0
            r1 = r8
        L62:
            r2 = r1
        L63:
            java.lang.String r4 = "PingManager"
            java.lang.StringBuilder r5 = new java.lang.StringBuilder     // Catch: java.lang.Throwable -> L95
            r5.<init>()     // Catch: java.lang.Throwable -> L95
            java.lang.String r6 = "execPingCommand"
            r5.append(r6)     // Catch: java.lang.Throwable -> L95
            r5.append(r3)     // Catch: java.lang.Throwable -> L95
            java.lang.String r3 = r5.toString()     // Catch: java.lang.Throwable -> L95
            android.util.Log.e(r4, r3)     // Catch: java.lang.Throwable -> L95
            if (r1 == 0) goto L83
            r1.close()     // Catch: java.io.IOException -> L7f
            goto L83
        L7f:
            r1 = move-exception
            r1.printStackTrace()
        L83:
            if (r8 == 0) goto L8a
            r8.exitValue()     // Catch: java.lang.IllegalThreadStateException -> L89
            goto L8a
        L89:
        L8a:
            if (r2 == 0) goto L94
            r2.close()     // Catch: java.io.IOException -> L90
            goto L94
        L90:
            r8 = move-exception
            r8.printStackTrace()
        L94:
            return r0
        L95:
            r0 = move-exception
        L96:
            if (r1 == 0) goto La0
            r1.close()     // Catch: java.io.IOException -> L9c
            goto La0
        L9c:
            r1 = move-exception
            r1.printStackTrace()
        La0:
            if (r8 == 0) goto La7
            r8.exitValue()     // Catch: java.lang.IllegalThreadStateException -> La6
            goto La7
        La6:
        La7:
            if (r2 == 0) goto Lb1
            r2.close()     // Catch: java.io.IOException -> Lad
            goto Lb1
        Lad:
            r8 = move-exception
            r8.printStackTrace()
        Lb1:
            throw r0
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.net.PingManager.execPingCommand(java.lang.String):java.lang.String");
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static String generatePingCommand(int i, int i2, String str) {
        return "/system/bin/ping -c " + i + " -w " + i2 + " " + str;
    }

    private class PingTask implements Runnable {
        String domain;
        PingListener listener;

        PingTask(String str, PingListener pingListener) {
            this.domain = str;
            this.listener = pingListener;
        }

        @Override // java.lang.Runnable
        public void run() throws Throwable {
            queryPingRtt();
        }

        private void queryPingRtt() throws Throwable {
            PingListener pingListener;
            try {
                if (PingManager.this.mStop) {
                    return;
                }
                if (TextUtils.isEmpty(this.domain)) {
                    throw new IllegalArgumentException("Ping domain is null!");
                }
                Log.d(PingManager.TAG, "queryPingCostTime domain:" + this.domain);
                String strExecPingCommand = PingManager.execPingCommand(PingManager.generatePingCommand(1, 2, this.domain));
                if (TextUtils.isEmpty(strExecPingCommand)) {
                    throw new Exception("Ping exec err!");
                }
                RTT rtt = RTT.parse(strExecPingCommand);
                Log.d(PingManager.TAG, "queryPingCostTime rtt:" + rtt);
                if (PingManager.this.mStop || (pingListener = this.listener) == null) {
                    return;
                }
                pingListener.onPing(this.domain, rtt);
            } catch (Exception e) {
                Log.e(PingManager.TAG, "queryPingCostTime", e);
                PingListener pingListener2 = this.listener;
                if (pingListener2 != null) {
                    pingListener2.onPing(this.domain, new RTT());
                }
            }
        }
    }

    public static class RTT {
        final float avgTime;
        final float maxTime;
        final float mdevTime;
        final float minTime;

        public RTT() {
            this(0.0f, 0.0f, 0.0f, 0.0f);
        }

        public RTT(float f, float f2, float f3, float f4) {
            this.minTime = f;
            this.avgTime = f2;
            this.maxTime = f3;
            this.mdevTime = f4;
        }

        static RTT parse(String str) {
            try {
                if (TextUtils.isEmpty(str)) {
                    throw new IllegalArgumentException("RTT parse is null!");
                }
                int iIndexOf = str.indexOf("min/avg/max/mdev");
                if (iIndexOf < 0) {
                    throw new IllegalArgumentException("RTT parse err!");
                }
                String strSubstring = str.substring(iIndexOf + 19);
                int iIndexOf2 = strSubstring.indexOf(" ms");
                if (iIndexOf2 < 0) {
                    throw new IllegalArgumentException("RTT parse err!");
                }
                String[] strArrSplit = strSubstring.substring(0, iIndexOf2).split("/");
                return new RTT(Float.valueOf(strArrSplit[0]).floatValue(), Float.valueOf(strArrSplit[1]).floatValue(), Float.valueOf(strArrSplit[2]).floatValue(), Float.valueOf(strArrSplit[3]).floatValue());
            } catch (Exception e) {
                Log.e(PingManager.TAG, "RTT parse", e);
                return new RTT();
            }
        }

        public String toString() {
            return "RTT{minTime=" + this.minTime + ", avgTime=" + this.avgTime + ", maxTime=" + this.maxTime + ", mdevTime=" + this.mdevTime + DefaultObjectDumpFormatter.TOKEN_INDENT_CLOSE;
        }
    }
}
