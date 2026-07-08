package io.reactivex;

/* JADX INFO: loaded from: classes6.dex */
public interface MaybeConverter<T, R> {
    R apply(Maybe<T> maybe);
}
