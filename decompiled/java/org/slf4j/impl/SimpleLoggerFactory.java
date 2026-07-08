package org.slf4j.impl;

import java.util.HashMap;
import java.util.Map;
import org.slf4j.ILoggerFactory;
import org.slf4j.Logger;

/* JADX INFO: loaded from: classes7.dex */
public class SimpleLoggerFactory implements ILoggerFactory {
    static final SimpleLoggerFactory INSTANCE = new SimpleLoggerFactory();
    Map loggerMap = new HashMap();

    @Override // org.slf4j.ILoggerFactory
    public Logger getLogger(String str) {
        Logger simpleLogger;
        synchronized (this) {
            simpleLogger = (Logger) this.loggerMap.get(str);
            if (simpleLogger == null) {
                simpleLogger = new SimpleLogger(str);
                this.loggerMap.put(str, simpleLogger);
            }
        }
        return simpleLogger;
    }
}
