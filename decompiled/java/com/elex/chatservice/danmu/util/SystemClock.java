package com.elex.chatservice.danmu.util;

/* JADX INFO: loaded from: classes3.dex */
public class SystemClock {
    public static final long uptimeMillis() {
        return android.os.SystemClock.elapsedRealtime();
    }

    public static final void sleep(long j) {
        android.os.SystemClock.sleep(j);
    }
}
