package com.elex.chatservice.model.ntptime;

import com.google.common.base.Ascii;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicLong;

/* JADX INFO: loaded from: classes3.dex */
public class SntpClient {
    private static final int INDEX_ORIGINATE_TIME = 24;
    private static final int INDEX_RECEIVE_TIME = 32;
    private static final int INDEX_ROOT_DELAY = 4;
    private static final int INDEX_ROOT_DISPERSION = 8;
    private static final int INDEX_TRANSMIT_TIME = 40;
    private static final int INDEX_VERSION = 0;
    private static final int NTP_MODE = 3;
    private static final int NTP_PACKET_SIZE = 48;
    private static final int NTP_PORT = 123;
    private static final int NTP_VERSION = 3;
    private static final long OFFSET_1900_TO_1970 = 2208988800L;
    public static final int RESPONSE_INDEX_DISPERSION = 5;
    public static final int RESPONSE_INDEX_ORIGINATE_TIME = 0;
    public static final int RESPONSE_INDEX_RECEIVE_TIME = 1;
    public static final int RESPONSE_INDEX_RESPONSE_TICKS = 7;
    public static final int RESPONSE_INDEX_RESPONSE_TIME = 3;
    public static final int RESPONSE_INDEX_ROOT_DELAY = 4;
    public static final int RESPONSE_INDEX_SIZE = 8;
    public static final int RESPONSE_INDEX_STRATUM = 6;
    public static final int RESPONSE_INDEX_TRANSMIT_TIME = 2;
    private static final String TAG = "SntpClient";
    private AtomicLong _cachedDeviceUptime = new AtomicLong();
    private AtomicLong _cachedSntpTime = new AtomicLong();
    private AtomicBoolean _sntpInitialized = new AtomicBoolean(false);

    private double doubleMillis(long j) {
        return j / 65.536d;
    }

    private int ui(byte b) {
        return b & 255;
    }

    public static long getRoundTripDelay(long[] jArr) {
        return (jArr[3] - jArr[0]) - (jArr[2] - jArr[1]);
    }

    public static long getClockOffset(long[] jArr) {
        return ((jArr[1] - jArr[0]) + (jArr[2] - jArr[3])) / 2;
    }

    /* JADX WARN: Removed duplicated region for block: B:60:0x018f A[Catch: all -> 0x0193, TRY_ENTER, TryCatch #1 {, blocks: (B:30:0x0113, B:60:0x018f, B:61:0x0192), top: B:65:0x0019 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    synchronized long[] requestTime(java.lang.String r30, float r31, float r32, int r33, int r34) throws java.io.IOException {
        /*
            Method dump skipped, instruction units count: 406
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.model.ntptime.SntpClient.requestTime(java.lang.String, float, float, int, int):long[]");
    }

    void cacheTrueTimeInfo(long[] jArr) {
        this._cachedSntpTime.set(sntpTime(jArr));
        this._cachedDeviceUptime.set(jArr[7]);
    }

    long sntpTime(long[] jArr) {
        return jArr[3] + getClockOffset(jArr);
    }

    boolean wasInitialized() {
        return this._sntpInitialized.get();
    }

    long getCachedSntpTime() {
        return this._cachedSntpTime.get();
    }

    long getCachedDeviceUptime() {
        return this._cachedDeviceUptime.get();
    }

    private void writeVersion(byte[] bArr) {
        bArr[0] = Ascii.ESC;
    }

    private void writeTimeStamp(byte[] bArr, int i, long j) {
        long j2 = j / 1000;
        long j3 = j - (j2 * 1000);
        long j4 = j2 + OFFSET_1900_TO_1970;
        bArr[i] = (byte) (j4 >> 24);
        bArr[i + 1] = (byte) (j4 >> 16);
        bArr[i + 2] = (byte) (j4 >> 8);
        bArr[i + 3] = (byte) j4;
        long j5 = (j3 * 4294967296L) / 1000;
        bArr[i + 4] = (byte) (j5 >> 24);
        bArr[i + 5] = (byte) (j5 >> 16);
        bArr[i + 6] = (byte) (j5 >> 8);
        bArr[i + 7] = (byte) (Math.random() * 255.0d);
    }

    private long readTimeStamp(byte[] bArr, int i) {
        return ((read(bArr, i) - OFFSET_1900_TO_1970) * 1000) + ((read(bArr, i + 4) * 1000) / 4294967296L);
    }

    private long read(byte[] bArr, int i) {
        return (((long) ui(bArr[i])) << 24) + (((long) ui(bArr[i + 1])) << 16) + (((long) ui(bArr[i + 2])) << 8) + ((long) ui(bArr[i + 3]));
    }
}
