package org.jboss.netty.handler.codec.embedder;

/* JADX INFO: loaded from: classes7.dex */
public interface CodecEmbedder<E> {
    boolean finish();

    boolean offer(Object obj);

    E peek();

    E poll();

    Object[] pollAll();

    <T> T[] pollAll(T[] tArr);

    int size();
}
