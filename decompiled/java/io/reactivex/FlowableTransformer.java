package io.reactivex;

import org.reactivestreams.Publisher;

/* JADX INFO: loaded from: classes6.dex */
public interface FlowableTransformer<Upstream, Downstream> {
    Publisher<Downstream> apply(Flowable<Upstream> flowable);
}
