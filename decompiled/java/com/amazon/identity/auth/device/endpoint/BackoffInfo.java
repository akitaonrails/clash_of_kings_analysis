package com.amazon.identity.auth.device.endpoint;

import com.amazon.identity.auth.map.device.utils.MAPLog;
import java.net.URL;
import java.security.SecureRandom;
import java.util.Locale;
import java.util.concurrent.TimeUnit;

/* JADX INFO: loaded from: classes.dex */
public class BackoffInfo {
    private static final long MULTIPLE = 2;
    private static final int RETRY_ATTEMPT_FIRST = 1;
    private static final String TAG = "BackoffInfo";
    private final long mBackoffInterval;
    private int mNumberOfAttempts;
    private final SecureRandom mRandom;
    private final long mRetryAfterThisEpoch;
    private final URL mURL;
    private static final long MIN_BACKOFF_INTERVAL_MS = TimeUnit.SECONDS.toMillis(2);
    private static final long MAX_BACKOFF_INTERVAL_NO_JITTER_MS = TimeUnit.SECONDS.toMillis(60);
    private static final long MAX_BACKOFF_INTERVAL_WITH_JITTER_MS = TimeUnit.SECONDS.toMillis(78);

    public BackoffInfo(URL url) {
        this(url, MIN_BACKOFF_INTERVAL_MS);
    }

    public BackoffInfo(URL url, long j) {
        this(1, url, j);
    }

    public BackoffInfo(int i, URL url, long j) {
        this.mNumberOfAttempts = 0;
        this.mURL = url;
        long jCalculateBackoffInterval = calculateBackoffInterval(j);
        this.mBackoffInterval = jCalculateBackoffInterval;
        this.mRetryAfterThisEpoch = jCalculateBackoffInterval + System.currentTimeMillis();
        this.mRandom = new SecureRandom();
        this.mNumberOfAttempts = i;
    }

    public long getBackoffInterval() {
        return this.mBackoffInterval;
    }

    public URL getLastURL() {
        return this.mURL;
    }

    public long getNextRetryEpoch() {
        return this.mRetryAfterThisEpoch;
    }

    public int getNumberOfAttempts() {
        return this.mNumberOfAttempts;
    }

    public BackoffInfo getNextBackoffInfo(URL url) {
        long jCurrentTimeMillis = System.currentTimeMillis();
        long j = this.mRetryAfterThisEpoch;
        boolean z = jCurrentTimeMillis < j;
        boolean z2 = j - jCurrentTimeMillis < MAX_BACKOFF_INTERVAL_WITH_JITTER_MS;
        if (z && z2) {
            return this;
        }
        int iMin = (int) Math.min(this.mBackoffInterval * 2, MAX_BACKOFF_INTERVAL_NO_JITTER_MS);
        MAPLog.i(TAG, String.format(Locale.ENGLISH, "Last backoff interval is %d ms, updating backoff info...", Long.valueOf(this.mBackoffInterval)));
        int i = this.mNumberOfAttempts + 1;
        this.mNumberOfAttempts = i;
        return new BackoffInfo(i, url, ExponentialBackoffHelper.getIntervalWithJitter(iMin, this.mRandom));
    }

    public boolean shouldBackoff() {
        return getBackoffIntervalFromNow() > 0;
    }

    public long getBackoffIntervalFromNow() {
        long jCurrentTimeMillis = this.mRetryAfterThisEpoch - System.currentTimeMillis();
        long j = MAX_BACKOFF_INTERVAL_WITH_JITTER_MS;
        if (jCurrentTimeMillis <= j) {
            return jCurrentTimeMillis;
        }
        MAPLog.i(TAG, "System clock is set to past, correcting backoff info...");
        ExponentialBackoffHelper.extendBackoffInterval(this.mURL);
        return j;
    }

    private long calculateBackoffInterval(long j) {
        long j2 = MIN_BACKOFF_INTERVAL_MS;
        if (j >= j2) {
            return Math.min(j, MAX_BACKOFF_INTERVAL_WITH_JITTER_MS);
        }
        MAPLog.i(TAG, String.format(Locale.ENGLISH, "Backoff interval cannot be less than %d ms, set interval to %d ms", Long.valueOf(j2), Long.valueOf(j2)));
        return j2;
    }
}
