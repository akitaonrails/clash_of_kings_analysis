package io.reactivex;

/* JADX INFO: loaded from: classes6.dex */
public interface MaybeOnSubscribe<T> {
    void subscribe(MaybeEmitter<T> maybeEmitter) throws Exception;
}
