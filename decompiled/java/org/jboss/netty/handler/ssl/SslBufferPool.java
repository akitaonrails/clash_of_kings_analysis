package org.jboss.netty.handler.ssl;

import java.nio.ByteBuffer;

/* JADX INFO: loaded from: classes7.dex */
public class SslBufferPool {
    private static final int DEFAULT_POOL_SIZE = 18113536;
    private static final int MAX_PACKET_SIZE = 17689;
    private int index;
    private final int maxBufferCount;
    private final ByteBuffer[] pool;

    public SslBufferPool() {
        this(DEFAULT_POOL_SIZE);
    }

    public SslBufferPool(int i) {
        if (i <= 0) {
            throw new IllegalArgumentException("maxPoolSize: " + i);
        }
        int i2 = i / MAX_PACKET_SIZE;
        i2 = i % MAX_PACKET_SIZE != 0 ? i2 + 1 : i2;
        this.pool = new ByteBuffer[i2];
        this.maxBufferCount = i2;
    }

    public int getMaxPoolSize() {
        return this.maxBufferCount * MAX_PACKET_SIZE;
    }

    public synchronized int getUnacquiredPoolSize() {
        return this.index * MAX_PACKET_SIZE;
    }

    synchronized ByteBuffer acquire() {
        int i = this.index;
        if (i == 0) {
            return ByteBuffer.allocate(MAX_PACKET_SIZE);
        }
        ByteBuffer[] byteBufferArr = this.pool;
        int i2 = i - 1;
        this.index = i2;
        return (ByteBuffer) byteBufferArr[i2].clear();
    }

    synchronized void release(ByteBuffer byteBuffer) {
        int i = this.index;
        if (i < this.maxBufferCount) {
            ByteBuffer[] byteBufferArr = this.pool;
            this.index = i + 1;
            byteBufferArr[i] = byteBuffer;
        }
    }
}
