package net.aihelp.core.net.monitor;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/* JADX INFO: loaded from: classes6.dex */
@Target({ElementType.METHOD})
@Retention(RetentionPolicy.RUNTIME)
public @interface NetworkMonitor {
    NetworkState[] monitorFilter() default {NetworkState.CELLULAR, NetworkState.WIFI, NetworkState.NONE};
}
