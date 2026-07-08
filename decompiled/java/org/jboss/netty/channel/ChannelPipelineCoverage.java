package org.jboss.netty.channel;

import java.lang.annotation.Documented;
import java.lang.annotation.ElementType;
import java.lang.annotation.Inherited;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/* JADX INFO: loaded from: classes7.dex */
@Target({ElementType.TYPE})
@Deprecated
@Inherited
@Documented
@Retention(RetentionPolicy.RUNTIME)
public @interface ChannelPipelineCoverage {
    public static final String ALL = "all";
    public static final String ONE = "one";

    String value();
}
