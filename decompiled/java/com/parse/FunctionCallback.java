package com.parse;

/* JADX INFO: loaded from: classes5.dex */
public interface FunctionCallback<T> extends ParseCallback2<T, ParseException> {
    void done(T t, ParseException parseException);
}
