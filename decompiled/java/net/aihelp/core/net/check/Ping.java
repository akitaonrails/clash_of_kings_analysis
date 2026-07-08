package net.aihelp.core.net.check;

import android.os.AsyncTask;
import java.net.InetAddress;
import java.net.UnknownHostException;

/* JADX INFO: loaded from: classes6.dex */
public final class Ping implements Task {
    private final String address;
    private final Callback complete;
    private final int count;
    private int interval;
    private final int size;
    private volatile boolean stopped;

    public interface Callback {
        void complete(Result result);
    }

    private Ping(String str, int i, Callback callback) {
        this(str, i, 56, 200, callback);
    }

    private Ping(String str, int i, int i2, int i3, Callback callback) {
        this.address = str;
        this.count = i;
        this.size = i2;
        this.interval = i3;
        this.complete = callback;
        this.stopped = false;
    }

    public static Task start(String str, Callback callback) {
        return start(str, 5, callback);
    }

    public static Task start(String str, int i, Callback callback) {
        Ping ping = new Ping(str, i, callback);
        AsyncTask.execute(new Runnable() { // from class: net.aihelp.core.net.check.Ping.1
            @Override // java.lang.Runnable
            public void run() throws Throwable {
                Ping.this.run();
            }
        });
        return ping;
    }

    private static String getIp(String str) throws UnknownHostException {
        return InetAddress.getByName(str).getHostAddress();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void run() throws Throwable {
        this.complete.complete(pingCmd());
    }

    /* JADX WARN: Can't wrap try/catch for region: R(25:77|3|4|(2:75|5)|(20:7|(1:14)(1:15)|16|72|68|17|73|18|79|19|20|(1:22)|83|(4:23|(1:25)(1:82)|53|54)|(4:26|(1:28)(1:84)|53|54)|29|30|(1:32)|53|54)(1:8)|12|(0)(0)|16|72|68|17|73|18|79|19|20|(0)|83|(5:23|(0)(0)|53|54|25)|(5:26|(0)(0)|53|54|28)|29|30|(0)|53|54) */
    /* JADX WARN: Can't wrap try/catch for region: R(29:0|2|77|3|4|75|5|(20:7|(1:14)(1:15)|16|72|68|17|73|18|79|19|20|(1:22)|83|(4:23|(1:25)(1:82)|53|54)|(4:26|(1:28)(1:84)|53|54)|29|30|(1:32)|53|54)(1:8)|12|(0)(0)|16|72|68|17|73|18|79|19|20|(0)|83|(5:23|(0)(0)|53|54|25)|(5:26|(0)(0)|53|54|28)|29|30|(0)|53|54|(1:(0))) */
    /* JADX WARN: Code restructure failed: missing block: B:34:0x00c2, code lost:
    
        r0 = th;
     */
    /* JADX WARN: Code restructure failed: missing block: B:35:0x00c3, code lost:
    
        r4 = r5;
     */
    /* JADX WARN: Code restructure failed: missing block: B:36:0x00c5, code lost:
    
        r0 = e;
     */
    /* JADX WARN: Code restructure failed: missing block: B:37:0x00c6, code lost:
    
        r4 = r5;
     */
    /* JADX WARN: Code restructure failed: missing block: B:38:0x00c8, code lost:
    
        r0 = e;
     */
    /* JADX WARN: Code restructure failed: missing block: B:40:0x00ca, code lost:
    
        r0 = th;
     */
    /* JADX WARN: Code restructure failed: missing block: B:41:0x00cb, code lost:
    
        r1 = 0;
     */
    /* JADX WARN: Code restructure failed: missing block: B:42:0x00cd, code lost:
    
        r0 = e;
     */
    /* JADX WARN: Code restructure failed: missing block: B:43:0x00ce, code lost:
    
        r1 = 0;
     */
    /* JADX WARN: Code restructure failed: missing block: B:44:0x00cf, code lost:
    
        r0.printStackTrace();
     */
    /* JADX WARN: Code restructure failed: missing block: B:45:0x00d2, code lost:
    
        if (r4 != null) goto L46;
     */
    /* JADX WARN: Code restructure failed: missing block: B:46:0x00d4, code lost:
    
        r4.close();
     */
    /* JADX WARN: Code restructure failed: missing block: B:47:0x00d8, code lost:
    
        r0 = move-exception;
     */
    /* JADX WARN: Code restructure failed: missing block: B:49:0x00da, code lost:
    
        if (r1 != 0) goto L50;
     */
    /* JADX WARN: Code restructure failed: missing block: B:50:0x00dc, code lost:
    
        r1.destroy();
     */
    /* JADX WARN: Code restructure failed: missing block: B:52:0x00e0, code lost:
    
        r0.printStackTrace();
     */
    /* JADX WARN: Code restructure failed: missing block: B:56:0x00f2, code lost:
    
        if (r4 != 0) goto L70;
     */
    /* JADX WARN: Code restructure failed: missing block: B:57:0x00f4, code lost:
    
        r4.close();
     */
    /* JADX WARN: Code restructure failed: missing block: B:58:0x00f8, code lost:
    
        r1 = move-exception;
     */
    /* JADX WARN: Code restructure failed: missing block: B:60:0x00fa, code lost:
    
        if (r1 != 0) goto L61;
     */
    /* JADX WARN: Code restructure failed: missing block: B:61:0x00fc, code lost:
    
        r1.destroy();
     */
    /* JADX WARN: Code restructure failed: missing block: B:63:0x0100, code lost:
    
        r1.printStackTrace();
     */
    /* JADX WARN: Code restructure failed: missing block: B:64:0x0103, code lost:
    
        throw r0;
     */
    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:14:0x001e  */
    /* JADX WARN: Removed duplicated region for block: B:15:0x0021  */
    /* JADX WARN: Removed duplicated region for block: B:22:0x0087 A[Catch: all -> 0x00c2, Exception -> 0x00c5, TRY_ENTER, TryCatch #10 {Exception -> 0x00c5, all -> 0x00c2, blocks: (B:19:0x006d, B:22:0x0087, B:23:0x0099, B:25:0x009f, B:26:0x00a6, B:28:0x00ac, B:29:0x00b0), top: B:79:0x006d }] */
    /* JADX WARN: Removed duplicated region for block: B:25:0x009f A[Catch: all -> 0x00c2, Exception -> 0x00c5, LOOP:0: B:23:0x0099->B:25:0x009f, LOOP_END, TryCatch #10 {Exception -> 0x00c5, all -> 0x00c2, blocks: (B:19:0x006d, B:22:0x0087, B:23:0x0099, B:25:0x009f, B:26:0x00a6, B:28:0x00ac, B:29:0x00b0), top: B:79:0x006d }] */
    /* JADX WARN: Removed duplicated region for block: B:28:0x00ac A[Catch: all -> 0x00c2, Exception -> 0x00c5, LOOP:1: B:26:0x00a6->B:28:0x00ac, LOOP_END, TryCatch #10 {Exception -> 0x00c5, all -> 0x00c2, blocks: (B:19:0x006d, B:22:0x0087, B:23:0x0099, B:25:0x009f, B:26:0x00a6, B:28:0x00ac, B:29:0x00b0), top: B:79:0x006d }] */
    /* JADX WARN: Removed duplicated region for block: B:32:0x00be A[Catch: Exception -> 0x00d8, TRY_LEAVE, TryCatch #4 {Exception -> 0x00d8, blocks: (B:30:0x00b9, B:32:0x00be, B:46:0x00d4, B:50:0x00dc), top: B:72:0x0057 }] */
    /* JADX WARN: Removed duplicated region for block: B:82:0x00a6 A[EDGE_INSN: B:82:0x00a6->B:26:0x00a6 BREAK  A[LOOP:0: B:23:0x0099->B:25:0x009f], SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:84:0x00b0 A[EDGE_INSN: B:84:0x00b0->B:29:0x00b0 BREAK  A[LOOP:1: B:26:0x00a6->B:28:0x00ac], SYNTHETIC] */
    /* JADX WARN: Type inference failed for: r1v10, types: [java.lang.Process] */
    /* JADX WARN: Type inference failed for: r1v11, types: [java.lang.Process] */
    /* JADX WARN: Type inference failed for: r1v3, types: [java.lang.String] */
    /* JADX WARN: Type inference failed for: r1v4 */
    /* JADX WARN: Type inference failed for: r1v5, types: [java.lang.Process] */
    /* JADX WARN: Type inference failed for: r1v7, types: [java.lang.String] */
    /* JADX WARN: Type inference failed for: r1v8 */
    /* JADX WARN: Type inference failed for: r1v9 */
    /* JADX WARN: Type inference failed for: r4v10 */
    /* JADX WARN: Type inference failed for: r4v17 */
    /* JADX WARN: Type inference failed for: r4v5 */
    /* JADX WARN: Type inference failed for: r4v6 */
    /* JADX WARN: Type inference failed for: r4v7, types: [java.io.BufferedReader] */
    /* JADX WARN: Type inference failed for: r4v8, types: [int] */
    /* JADX WARN: Type inference failed for: r5v1, types: [java.lang.Runtime] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private net.aihelp.core.net.check.Ping.Result pingCmd() throws java.lang.Throwable {
        /*
            Method dump skipped, instruction units count: 270
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: net.aihelp.core.net.check.Ping.pingCmd():net.aihelp.core.net.check.Ping$Result");
    }

    @Override // net.aihelp.core.net.check.Task
    public void stop() {
        this.stopped = true;
    }

    public static class Result {
        public float avg;
        public int count;
        public int dropped;
        public final int interval;
        public final String ip;
        public float max;
        public float min;
        public final String result;
        public int sent;
        public final int size;
        public float stddev;
        private final String lastLinePrefix = "rtt min/avg/max/mdev = ";
        private final String packetWords = " packets transmitted";
        private final String receivedWords = " received";

        Result(String str, String str2, int i, int i2) {
            this.result = str;
            this.ip = str2;
            this.size = i;
            this.interval = i2;
            parseResult();
        }

        static String trimNoneDigital(String str) {
            if (str == null || str.length() == 0) {
                return "";
            }
            char[] charArray = str.toCharArray();
            char[] cArr = new char[charArray.length];
            int i = 0;
            for (char c : charArray) {
                if ((c >= '0' && c <= '9') || c == '.') {
                    cArr[i] = c;
                    i++;
                }
            }
            return new String(cArr, 0, i);
        }

        private void parseRttLine(String str) {
            String[] strArrSplit = str.substring(23, str.length() - 3).split("/");
            if (strArrSplit.length != 4) {
                return;
            }
            this.min = Float.parseFloat(trimNoneDigital(strArrSplit[0]));
            this.avg = Float.parseFloat(trimNoneDigital(strArrSplit[1]));
            this.max = Float.parseFloat(trimNoneDigital(strArrSplit[2]));
            this.stddev = Float.parseFloat(trimNoneDigital(strArrSplit[3]));
        }

        private void parsePacketLine(String str) {
            String[] strArrSplit = str.split(",");
            if (strArrSplit.length != 4) {
                return;
            }
            if (strArrSplit[0].length() > 20) {
                String str2 = strArrSplit[0];
                this.count = Integer.parseInt(str2.substring(0, str2.length() - 20));
            }
            if (strArrSplit[1].length() > 9) {
                String str3 = strArrSplit[1];
                this.sent = Integer.parseInt(str3.substring(0, str3.length() - 9).trim());
            }
            this.dropped = this.count - this.sent;
        }

        private void parseResult() {
            try {
                for (String str : this.result.split("\n")) {
                    if (str.contains(" packets transmitted")) {
                        parsePacketLine(str);
                    } else if (str.contains("rtt min/avg/max/mdev = ")) {
                        parseRttLine(str);
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}
