package com.appcoins.sdk.core.retrymechanism;

import com.appcoins.sdk.core.logger.Logger;
import com.appcoins.sdk.core.retrymechanism.exceptions.IncompleteCircularFunctionExecutionException;
import com.appcoins.sdk.core.retrymechanism.exceptions.MaxAttemptsReachedException;
import kotlin.Metadata;
import kotlin.Unit;
import kotlin.jvm.functions.Function0;
import kotlin.jvm.functions.Function1;
import kotlin.jvm.internal.Intrinsics;
import kotlin.ranges.RangesKt;

/* JADX INFO: compiled from: RetryHandler.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u00002\n\u0002\b\u0003\n\u0002\u0010\b\n\u0000\n\u0002\u0010\t\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u0002\n\u0002\b\u0002\u001an\u0010\u0000\u001a\u0004\u0018\u0001H\u0001\"\u0004\b\u0000\u0010\u00012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00072\b\b\u0002\u0010\b\u001a\u00020\u00052\f\u0010\t\u001a\b\u0012\u0004\u0012\u0002H\u00010\n2!\u0010\u000b\u001a\u001d\u0012\u0013\u0012\u00110\u0003¢\u0006\f\b\r\u0012\b\b\u000e\u0012\u0004\b\b(\u000f\u0012\u0004\u0012\u00020\u00100\f¢\u0006\u0002\u0010\u0011¨\u0006\u0012"}, d2 = {"retryUntilSuccess", "T", "retries", "", "initialInterval", "", "exponentialBackoff", "", "maxInterval", "runningBlock", "Lkotlin/Function0;", "onRetryBlock", "Lkotlin/Function1;", "Lkotlin/ParameterName;", "name", "attempts", "", "(Ljava/lang/Integer;JZJLkotlin/jvm/functions/Function0;Lkotlin/jvm/functions/Function1;)Ljava/lang/Object;", "appcoins-core_release"}, k = 2, mv = {1, 5, 1}, xi = 48)
public final class RetryHandlerKt {
    public static final <T> T retryUntilSuccess(Integer num, long j, boolean z, long j2, Function0<? extends T> runningBlock, Function1<? super Integer, Unit> onRetryBlock) throws InterruptedException, MaxAttemptsReachedException {
        Intrinsics.checkNotNullParameter(runningBlock, "runningBlock");
        Intrinsics.checkNotNullParameter(onRetryBlock, "onRetryBlock");
        int i = 0;
        while (true) {
            if (num == null || num.intValue() > 0) {
                try {
                    return runningBlock.invoke();
                } catch (IncompleteCircularFunctionExecutionException e) {
                    i++;
                    if (num != null) {
                        num = Integer.valueOf(num.intValue() - 1);
                    }
                    Logger.logError("Attempt " + i + " failed: " + ((Object) e.getMessage()));
                    StringBuilder sb = new StringBuilder("Retrying in ");
                    sb.append(j);
                    sb.append(" milliseconds...");
                    Logger.logInfo(sb.toString());
                    onRetryBlock.invoke(Integer.valueOf(i));
                    Thread.sleep(j);
                    if (z) {
                        j = RangesKt.coerceAtMost(j * ((long) 2), j2);
                    }
                }
            } else {
                throw new MaxAttemptsReachedException();
            }
        }
    }
}
