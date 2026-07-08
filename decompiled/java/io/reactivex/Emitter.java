package io.reactivex;

/* JADX INFO: loaded from: classes6.dex */
public interface Emitter<T> {
    void onComplete();

    void onError(Throwable th);

    void onNext(T t);
}
