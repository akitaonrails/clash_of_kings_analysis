package io.reactivex;

import io.reactivex.disposables.Disposable;

/* JADX INFO: loaded from: classes6.dex */
public interface MaybeObserver<T> {
    void onComplete();

    void onError(Throwable th);

    void onSubscribe(Disposable disposable);

    void onSuccess(T t);
}
