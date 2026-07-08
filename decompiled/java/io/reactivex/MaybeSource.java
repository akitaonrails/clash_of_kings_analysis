package io.reactivex;

/* JADX INFO: loaded from: classes6.dex */
public interface MaybeSource<T> {
    void subscribe(MaybeObserver<? super T> maybeObserver);
}
