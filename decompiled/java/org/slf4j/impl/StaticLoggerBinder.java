package org.slf4j.impl;

import org.slf4j.ILoggerFactory;
import org.slf4j.spi.LoggerFactoryBinder;

/* JADX INFO: loaded from: classes7.dex */
public class StaticLoggerBinder implements LoggerFactoryBinder {
    static /* synthetic */ Class class$org$slf4j$impl$SimpleLoggerFactory;
    private static final String loggerFactoryClassStr;
    private final ILoggerFactory loggerFactory = new SimpleLoggerFactory();
    private static final StaticLoggerBinder SINGLETON = new StaticLoggerBinder();
    public static String REQUESTED_API_VERSION = "1.6";

    static {
        Class clsClass$ = class$org$slf4j$impl$SimpleLoggerFactory;
        if (clsClass$ == null) {
            clsClass$ = class$("org.slf4j.impl.SimpleLoggerFactory");
            class$org$slf4j$impl$SimpleLoggerFactory = clsClass$;
        }
        loggerFactoryClassStr = clsClass$.getName();
    }

    public static final StaticLoggerBinder getSingleton() {
        return SINGLETON;
    }

    static /* synthetic */ Class class$(String str) {
        try {
            return Class.forName(str);
        } catch (ClassNotFoundException e) {
            throw new NoClassDefFoundError(e.getMessage());
        }
    }

    private StaticLoggerBinder() {
    }

    @Override // org.slf4j.spi.LoggerFactoryBinder
    public ILoggerFactory getLoggerFactory() {
        return this.loggerFactory;
    }

    @Override // org.slf4j.spi.LoggerFactoryBinder
    public String getLoggerFactoryClassStr() {
        return loggerFactoryClassStr;
    }
}
