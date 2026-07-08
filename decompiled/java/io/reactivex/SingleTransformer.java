package io.reactivex;

/* JADX INFO: loaded from: classes6.dex */
public interface SingleTransformer<Upstream, Downstream> {
    SingleSource<Downstream> apply(Single<Upstream> single);
}
