package org.jboss.netty.util.internal;

import java.util.concurrent.Executor;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.TimeUnit;

/* JADX INFO: loaded from: classes7.dex */
public class ExecutorUtil {
    public static boolean isShutdown(Executor executor) {
        return (executor instanceof ExecutorService) && ((ExecutorService) executor).isShutdown();
    }

    public static void terminate(Executor... executorArr) {
        int length = executorArr.length;
        Executor[] executorArr2 = new Executor[length];
        for (int i = 0; i < executorArr.length; i++) {
            Executor executor = executorArr[i];
            if (executor == null) {
                throw new NullPointerException("executors[" + i + "]");
            }
            executorArr2[i] = executor;
        }
        boolean z = false;
        for (int i2 = 0; i2 < length; i2++) {
            Executor executor2 = executorArr2[i2];
            if (executor2 instanceof ExecutorService) {
                ExecutorService executorService = (ExecutorService) executor2;
                while (true) {
                    try {
                        try {
                            try {
                                executorService.shutdownNow();
                            } catch (NullPointerException unused) {
                            }
                        } catch (SecurityException unused2) {
                        }
                    } catch (SecurityException unused3) {
                        executorService.shutdown();
                    }
                    try {
                    } catch (InterruptedException unused4) {
                        z = true;
                    }
                    if (executorService.awaitTermination(100L, TimeUnit.MILLISECONDS)) {
                        break;
                    }
                }
            }
        }
        if (z) {
            Thread.currentThread().interrupt();
        }
    }

    private ExecutorUtil() {
    }
}
