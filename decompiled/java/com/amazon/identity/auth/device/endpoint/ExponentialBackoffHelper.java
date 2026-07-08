package com.amazon.identity.auth.device.endpoint;

import com.amazon.identity.auth.map.device.utils.MAPLog;
import java.io.IOException;
import java.net.URL;
import java.security.SecureRandom;
import java.util.HashMap;
import java.util.Locale;
import java.util.Random;
import javax.net.ssl.HttpsURLConnection;

/* JADX INFO: loaded from: classes.dex */
public class ExponentialBackoffHelper {
    private static final int HTTP_ERROR_429 = 429;
    private static final int HTTP_ERROR_599 = 599;
    private static final int JITTER_RANGE = 30;
    private int mFirstRetryIntervalMs;
    private int mMaxRetryIntervalMs;
    private static final HashMap<String, BackoffInfo> BACKOFF_TABLE = new HashMap<>();
    private static final String TAG = "ExponentialBackoffHelper";
    private int mRetryAttempts = 0;
    private final Random mRandom = new SecureRandom();
    private int mCurrentMultiple = calculateMultiple(this.mRetryAttempts);

    public static boolean isRetryableErrorCodeSeries(int i) {
        return i == HTTP_ERROR_429 || (i >= 500 && i <= HTTP_ERROR_599);
    }

    public ExponentialBackoffHelper(int i, int i2) {
        this.mFirstRetryIntervalMs = i;
        this.mMaxRetryIntervalMs = i2;
        if (this.mFirstRetryIntervalMs <= 0) {
            this.mFirstRetryIntervalMs = 10;
            MAPLog.w(TAG, String.format("ExponentialBackoffHelper: was constructed with a first retry interval value less than or equal to zero. It has been set to a default value (%d ms)", 10));
        }
    }

    private int calculateMultiple(int i) {
        int i2 = 1;
        for (int i3 = 0; i3 < i && this.mFirstRetryIntervalMs * i2 * 2 <= this.mMaxRetryIntervalMs; i3++) {
            i2 *= 2;
        }
        return i2;
    }

    public int nextRetryInterval() {
        this.mRetryAttempts++;
        int i = this.mFirstRetryIntervalMs;
        int i2 = this.mCurrentMultiple;
        int i3 = i * i2;
        if (i3 * 2 <= this.mMaxRetryIntervalMs) {
            this.mCurrentMultiple = i2 * 2;
        }
        return getIntervalWithJitter(i3, this.mRandom);
    }

    public int numberOfRetryAttempts() {
        return this.mRetryAttempts;
    }

    public static int getIntervalWithJitter(long j, Random random) {
        int iMin = (int) Math.min(2147483647L, (60 * j) / 100);
        if (iMin == 0) {
            return (int) j;
        }
        return (int) ((j - ((long) (iMin / 2))) + ((long) random.nextInt(iMin)));
    }

    public static BackoffInfo updateBackoffInfoWithResponseCode(int i, URL url) {
        if (isRetryableErrorCodeSeries(i)) {
            MAPLog.e(TAG, String.format(Locale.ENGLISH, "MAP received %d response from server, so updating the backoff info", Integer.valueOf(i)));
            return extendBackoffInterval(url);
        }
        HashMap<String, BackoffInfo> map = BACKOFF_TABLE;
        synchronized (map) {
            map.remove(getBackoffTableKey(url));
        }
        return null;
    }

    public static BackoffInfo extendBackoffInterval(URL url) {
        BackoffInfo nextBackoffInfo;
        String backoffTableKey = getBackoffTableKey(url);
        HashMap<String, BackoffInfo> map = BACKOFF_TABLE;
        synchronized (map) {
            BackoffInfo backoffInfo = map.get(backoffTableKey);
            if (backoffInfo == null) {
                nextBackoffInfo = new BackoffInfo(url);
            } else {
                nextBackoffInfo = backoffInfo.getNextBackoffInfo(url);
            }
            map.put(backoffTableKey, nextBackoffInfo);
        }
        return nextBackoffInfo;
    }

    public static BackoffInfo getBackoffInfo(URL url) {
        BackoffInfo backoffInfo;
        HashMap<String, BackoffInfo> map = BACKOFF_TABLE;
        synchronized (map) {
            backoffInfo = map.get(getBackoffTableKey(url));
        }
        return backoffInfo;
    }

    private static String getBackoffTableKey(URL url) {
        return url.getHost() + url.getPath();
    }

    public static int tryGetResponseCode(HttpsURLConnection httpsURLConnection) throws IOException {
        int responseCode = httpsURLConnection.getResponseCode();
        updateBackoffInfoWithResponseCode(responseCode, httpsURLConnection.getURL());
        return responseCode;
    }

    public static void throwIfInBackoffPeriod(URL url) throws BackoffException {
        BackoffInfo backoffInfo = getBackoffInfo(url);
        if (backoffInfo == null || !backoffInfo.shouldBackoff()) {
            return;
        }
        BackoffInfo backoffInfo2 = getBackoffInfo(url);
        MAPLog.d(TAG, String.format(Locale.ENGLISH, "Host is %s not available and currently in backoff interval", getBackoffTableKey(url)));
        if (backoffInfo2 != null) {
            throw new BackoffException(String.format(Locale.ENGLISH, "Service %s is unavailable and currently in backoff interval, please retry after %d ms.", url.getHost(), Long.valueOf(backoffInfo2.getNextRetryEpoch() - System.currentTimeMillis())), backoffInfo);
        }
        throw new BackoffException(String.format(Locale.ENGLISH, "Ran in to a rare race condition during backoff interval, this call is backed off but %s server is back to available after this point.", url.getHost()), backoffInfo);
    }

    public static boolean hasBackoffInfo(URL url) {
        return getBackoffInfo(url) != null;
    }
}
