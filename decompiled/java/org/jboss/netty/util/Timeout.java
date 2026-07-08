package org.jboss.netty.util;

/* JADX INFO: loaded from: classes7.dex */
public interface Timeout {
    void cancel();

    TimerTask getTask();

    Timer getTimer();

    boolean isCancelled();

    boolean isExpired();
}
