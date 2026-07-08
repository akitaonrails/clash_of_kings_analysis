package com.elex.optc.log;

/* JADX INFO: loaded from: classes3.dex */
public enum ReportLogLevel {
    INFO(0),
    WARN(100),
    ERROR(200),
    FATAL(300);

    private int value;

    ReportLogLevel(int i) {
        this.value = i;
    }

    public int getValue() {
        return this.value;
    }

    public static ReportLogLevel get(int i) {
        if (i == 0) {
            return INFO;
        }
        if (i == 100) {
            return WARN;
        }
        if (i == 200) {
            return ERROR;
        }
        if (i == 300) {
            return FATAL;
        }
        return INFO;
    }
}
