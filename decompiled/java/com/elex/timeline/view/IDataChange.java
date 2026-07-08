package com.elex.timeline.view;

/* JADX INFO: loaded from: classes3.dex */
public interface IDataChange<T> {
    void OnFailed();

    void OnSuccess(T t);
}
