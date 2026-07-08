package org.jboss.netty.channel.socket.nio;

import java.io.IOException;
import java.lang.ref.SoftReference;
import java.net.SocketAddress;
import java.nio.ByteBuffer;
import java.nio.channels.DatagramChannel;
import java.nio.channels.WritableByteChannel;
import org.jboss.netty.buffer.ChannelBuffer;
import org.jboss.netty.channel.FileRegion;

/* JADX INFO: loaded from: classes7.dex */
final class SocketSendBufferPool {
    private static final int ALIGN_MASK = 15;
    private static final int ALIGN_SHIFT = 4;
    private static final int DEFAULT_PREALLOCATION_SIZE = 65536;
    private static final SendBuffer EMPTY_BUFFER = new EmptySendBuffer();
    PreallocationRef poolHead = null;
    Preallocation current = new Preallocation(65536);

    interface SendBuffer {
        boolean finished();

        void release();

        long totalBytes();

        long transferTo(DatagramChannel datagramChannel, SocketAddress socketAddress) throws IOException;

        long transferTo(WritableByteChannel writableByteChannel) throws IOException;

        long writtenBytes();
    }

    private static final int align(int i) {
        int i2 = i >>> 4;
        if ((i & 15) != 0) {
            i2++;
        }
        return i2 << 4;
    }

    SocketSendBufferPool() {
    }

    final SendBuffer acquire(Object obj) {
        if (obj instanceof ChannelBuffer) {
            return acquire((ChannelBuffer) obj);
        }
        if (obj instanceof FileRegion) {
            return acquire((FileRegion) obj);
        }
        throw new IllegalArgumentException("unsupported message type: " + obj.getClass());
    }

    private final SendBuffer acquire(FileRegion fileRegion) {
        if (fileRegion.getCount() == 0) {
            return EMPTY_BUFFER;
        }
        return new FileSendBuffer(fileRegion);
    }

    private final SendBuffer acquire(ChannelBuffer channelBuffer) {
        PooledSendBuffer pooledSendBuffer;
        int i = channelBuffer.readableBytes();
        if (i == 0) {
            return EMPTY_BUFFER;
        }
        if (channelBuffer.isDirect()) {
            return new UnpooledSendBuffer(channelBuffer.toByteBuffer());
        }
        if (channelBuffer.readableBytes() > 65536) {
            return new UnpooledSendBuffer(channelBuffer.toByteBuffer());
        }
        Preallocation preallocation = this.current;
        ByteBuffer byteBuffer = preallocation.buffer;
        int iRemaining = byteBuffer.remaining();
        if (i < iRemaining) {
            int iPosition = byteBuffer.position() + i;
            ByteBuffer byteBufferDuplicate = byteBuffer.duplicate();
            byteBuffer.position(align(iPosition));
            byteBufferDuplicate.limit(iPosition);
            preallocation.refCnt++;
            pooledSendBuffer = new PooledSendBuffer(preallocation, byteBufferDuplicate);
        } else if (i > iRemaining) {
            Preallocation preallocation2 = getPreallocation();
            this.current = preallocation2;
            ByteBuffer byteBuffer2 = preallocation2.buffer;
            ByteBuffer byteBufferDuplicate2 = byteBuffer2.duplicate();
            byteBuffer2.position(align(i));
            byteBufferDuplicate2.limit(i);
            preallocation2.refCnt++;
            pooledSendBuffer = new PooledSendBuffer(preallocation2, byteBufferDuplicate2);
        } else {
            preallocation.refCnt++;
            this.current = getPreallocation0();
            pooledSendBuffer = new PooledSendBuffer(preallocation, preallocation.buffer);
        }
        ByteBuffer byteBuffer3 = pooledSendBuffer.buffer;
        byteBuffer3.mark();
        channelBuffer.getBytes(channelBuffer.readerIndex(), byteBuffer3);
        byteBuffer3.reset();
        return pooledSendBuffer;
    }

    private final Preallocation getPreallocation() {
        Preallocation preallocation = this.current;
        if (preallocation.refCnt == 0) {
            preallocation.buffer.clear();
            return preallocation;
        }
        return getPreallocation0();
    }

    private final Preallocation getPreallocation0() {
        PreallocationRef preallocationRef = this.poolHead;
        if (preallocationRef != null) {
            do {
                Preallocation preallocation = preallocationRef.get();
                preallocationRef = preallocationRef.next;
                if (preallocation != null) {
                    this.poolHead = preallocationRef;
                    return preallocation;
                }
            } while (preallocationRef != null);
            this.poolHead = preallocationRef;
        }
        return new Preallocation(65536);
    }

    private final class Preallocation {
        final ByteBuffer buffer;
        int refCnt;

        Preallocation(int i) {
            this.buffer = ByteBuffer.allocateDirect(i);
        }
    }

    private final class PreallocationRef extends SoftReference<Preallocation> {
        final PreallocationRef next;

        PreallocationRef(Preallocation preallocation, PreallocationRef preallocationRef) {
            super(preallocation);
            this.next = preallocationRef;
        }
    }

    class UnpooledSendBuffer implements SendBuffer {
        final ByteBuffer buffer;
        final int initialPos;

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public void release() {
        }

        UnpooledSendBuffer(ByteBuffer byteBuffer) {
            this.buffer = byteBuffer;
            this.initialPos = byteBuffer.position();
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public final boolean finished() {
            return !this.buffer.hasRemaining();
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public final long writtenBytes() {
            return this.buffer.position() - this.initialPos;
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public final long totalBytes() {
            return this.buffer.limit() - this.initialPos;
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public final long transferTo(WritableByteChannel writableByteChannel) throws IOException {
            return writableByteChannel.write(this.buffer);
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public final long transferTo(DatagramChannel datagramChannel, SocketAddress socketAddress) throws IOException {
            return datagramChannel.send(this.buffer, socketAddress);
        }
    }

    final class PooledSendBuffer implements SendBuffer {
        final ByteBuffer buffer;
        final int initialPos;
        private final Preallocation parent;

        PooledSendBuffer(Preallocation preallocation, ByteBuffer byteBuffer) {
            this.parent = preallocation;
            this.buffer = byteBuffer;
            this.initialPos = byteBuffer.position();
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public boolean finished() {
            return !this.buffer.hasRemaining();
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public long writtenBytes() {
            return this.buffer.position() - this.initialPos;
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public long totalBytes() {
            return this.buffer.limit() - this.initialPos;
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public long transferTo(WritableByteChannel writableByteChannel) throws IOException {
            return writableByteChannel.write(this.buffer);
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public long transferTo(DatagramChannel datagramChannel, SocketAddress socketAddress) throws IOException {
            return datagramChannel.send(this.buffer, socketAddress);
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public void release() {
            Preallocation preallocation = this.parent;
            int i = preallocation.refCnt - 1;
            preallocation.refCnt = i;
            if (i == 0) {
                preallocation.buffer.clear();
                if (preallocation != SocketSendBufferPool.this.current) {
                    SocketSendBufferPool socketSendBufferPool = SocketSendBufferPool.this;
                    SocketSendBufferPool socketSendBufferPool2 = SocketSendBufferPool.this;
                    socketSendBufferPool.poolHead = socketSendBufferPool2.new PreallocationRef(preallocation, socketSendBufferPool2.poolHead);
                }
            }
        }
    }

    final class FileSendBuffer implements SendBuffer {
        private final FileRegion file;
        private long writtenBytes;

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public void release() {
        }

        FileSendBuffer(FileRegion fileRegion) {
            this.file = fileRegion;
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public boolean finished() {
            return this.writtenBytes >= this.file.getCount();
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public long writtenBytes() {
            return this.writtenBytes;
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public long totalBytes() {
            return this.file.getCount();
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public long transferTo(WritableByteChannel writableByteChannel) throws IOException {
            long jTransferTo = this.file.transferTo(writableByteChannel, this.writtenBytes);
            this.writtenBytes += jTransferTo;
            return jTransferTo;
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public long transferTo(DatagramChannel datagramChannel, SocketAddress socketAddress) throws IOException {
            throw new UnsupportedOperationException();
        }
    }

    static final class EmptySendBuffer implements SendBuffer {
        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public final boolean finished() {
            return true;
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public void release() {
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public final long totalBytes() {
            return 0L;
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public final long transferTo(DatagramChannel datagramChannel, SocketAddress socketAddress) throws IOException {
            return 0L;
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public final long transferTo(WritableByteChannel writableByteChannel) throws IOException {
            return 0L;
        }

        @Override // org.jboss.netty.channel.socket.nio.SocketSendBufferPool.SendBuffer
        public final long writtenBytes() {
            return 0L;
        }

        EmptySendBuffer() {
        }
    }
}
