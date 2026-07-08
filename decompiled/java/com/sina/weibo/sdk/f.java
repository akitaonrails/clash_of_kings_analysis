package com.sina.weibo.sdk;

import java.util.Comparator;
import java.util.concurrent.PriorityBlockingQueue;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;

/* JADX INFO: loaded from: classes5.dex */
public final class f {
    public static final int b;
    public static final int c;
    public static final a d;

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public ThreadPoolExecutor f533a;

    public class a implements Comparator<Runnable> {
        @Override // java.util.Comparator
        public final /* bridge */ /* synthetic */ int compare(Runnable runnable, Runnable runnable2) {
            return 0;
        }
    }

    static {
        int iAvailableProcessors = Runtime.getRuntime().availableProcessors();
        b = iAvailableProcessors + 1;
        c = (iAvailableProcessors * 2) + 1;
        d = new a();
    }

    public f() {
        if (this.f533a == null) {
            this.f533a = new ThreadPoolExecutor(b, c, 1L, TimeUnit.SECONDS, new PriorityBlockingQueue(5, d));
        }
    }
}
