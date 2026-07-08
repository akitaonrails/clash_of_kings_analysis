package org.jboss.netty.channel.socket.nio;

import com.google.android.gms.location.places.Place;
import java.lang.ref.SoftReference;
import java.nio.ByteBuffer;

/* JADX INFO: loaded from: classes7.dex */
final class SocketReceiveBufferPool {
    private static final int POOL_SIZE = 8;
    private final SoftReference<ByteBuffer>[] pool = new SoftReference[8];

    private static final int normalizeCapacity(int i) {
        int i2 = i >>> 10;
        if ((i & Place.TYPE_SUBLOCALITY_LEVEL_1) != 0) {
            i2++;
        }
        return i2 << 10;
    }

    SocketReceiveBufferPool() {
    }

    final ByteBuffer acquire(int i) {
        SoftReference<ByteBuffer>[] softReferenceArr = this.pool;
        for (int i2 = 0; i2 < 8; i2++) {
            SoftReference<ByteBuffer> softReference = softReferenceArr[i2];
            if (softReference != null) {
                ByteBuffer byteBuffer = softReference.get();
                if (byteBuffer == null) {
                    softReferenceArr[i2] = null;
                } else if (byteBuffer.capacity() >= i) {
                    softReferenceArr[i2] = null;
                    byteBuffer.clear();
                    return byteBuffer;
                }
            }
        }
        ByteBuffer byteBufferAllocateDirect = ByteBuffer.allocateDirect(normalizeCapacity(i));
        byteBufferAllocateDirect.clear();
        return byteBufferAllocateDirect;
    }

    final void release(ByteBuffer byteBuffer) {
        SoftReference<ByteBuffer>[] softReferenceArr = this.pool;
        for (int i = 0; i < 8; i++) {
            SoftReference<ByteBuffer> softReference = softReferenceArr[i];
            if (softReference == null || softReference.get() == null) {
                softReferenceArr[i] = new SoftReference<>(byteBuffer);
                return;
            }
        }
        int iCapacity = byteBuffer.capacity();
        for (int i2 = 0; i2 < 8; i2++) {
            ByteBuffer byteBuffer2 = softReferenceArr[i2].get();
            if (byteBuffer2 == null) {
                softReferenceArr[i2] = null;
            } else if (byteBuffer2.capacity() < iCapacity) {
                softReferenceArr[i2] = new SoftReference<>(byteBuffer);
                return;
            }
        }
    }
}
