package org.apache.http.concurrent;

/* JADX INFO: loaded from: classes7.dex */
public interface FutureCallback<T> {
    void cancelled();

    void completed(T t);

    void failed(Exception exc);
}
