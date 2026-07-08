package com.vk.api.sdk.utils.tmr;

import android.os.SystemClock;
import java.util.ArrayDeque;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: TooManyRequestBackoffGlobal.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000$\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0010\t\n\u0000\n\u0002\u0010\u0002\n\u0000\n\u0002\u0010\b\n\u0002\b\u0004\bÆ\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002J\u0010\u0010\u0006\u001a\u00020\u00072\u0006\u0010\b\u001a\u00020\tH\u0002J\u0018\u0010\n\u001a\u00020\u00072\u0006\u0010\u000b\u001a\u00020\t2\u0006\u0010\f\u001a\u00020\u0005H\u0016R\u0014\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u0004X\u0082\u0004¢\u0006\u0002\n\u0000¨\u0006\r"}, d2 = {"Lcom/vk/api/sdk/utils/tmr/TooManyRequestBackoffGlobal;", "Lcom/vk/api/sdk/utils/tmr/TooManyRequestLimitBackoff;", "()V", "lastTimestamps", "Ljava/util/ArrayDeque;", "", "fillIfNeeded", "", "maxRequest", "", "waitBeforeCall", "maxRetryCount", "maxRetryTime", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class TooManyRequestBackoffGlobal implements TooManyRequestLimitBackoff {
    public static final TooManyRequestBackoffGlobal INSTANCE = new TooManyRequestBackoffGlobal();
    private static final ArrayDeque<Long> lastTimestamps = new ArrayDeque<>();

    private TooManyRequestBackoffGlobal() {
    }

    @Override // com.vk.api.sdk.utils.tmr.TooManyRequestLimitBackoff
    public synchronized void waitBeforeCall(int maxRetryCount, long maxRetryTime) {
        fillIfNeeded(maxRetryCount);
        long jElapsedRealtime = SystemClock.elapsedRealtime();
        ArrayDeque<Long> arrayDeque = lastTimestamps;
        arrayDeque.addLast(Long.valueOf(jElapsedRealtime));
        Long firstTimestamp = arrayDeque.removeFirst();
        Intrinsics.checkNotNullExpressionValue(firstTimestamp, "firstTimestamp");
        long jLongValue = maxRetryTime - (jElapsedRealtime - firstTimestamp.longValue());
        if (jLongValue > 0) {
            Thread.sleep(jLongValue);
        }
    }

    private final synchronized void fillIfNeeded(int maxRequest) {
        ArrayDeque<Long> arrayDeque = lastTimestamps;
        if (maxRequest == arrayDeque.size()) {
            return;
        }
        int i = 0;
        if (maxRequest > arrayDeque.size()) {
            int size = maxRequest - arrayDeque.size();
            while (i < size) {
                lastTimestamps.addFirst(0L);
                i++;
            }
        } else {
            int size2 = arrayDeque.size() - maxRequest;
            while (i < size2) {
                lastTimestamps.removeFirst();
                i++;
            }
        }
    }
}
