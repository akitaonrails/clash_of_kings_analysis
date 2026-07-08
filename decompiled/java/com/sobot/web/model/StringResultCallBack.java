package com.sobot.web.model;

/* JADX INFO: loaded from: classes5.dex */
public interface StringResultCallBack<T> {
    void onFailure(Exception exc, String str);

    void onSuccess(T t);
}
