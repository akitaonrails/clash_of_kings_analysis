package org.jboss.netty.buffer;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.channels.GatheringByteChannel;
import java.nio.channels.ScatteringByteChannel;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import kotlin.UShort;

/* JADX INFO: loaded from: classes7.dex */
public class CompositeChannelBuffer extends AbstractChannelBuffer {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    private ChannelBuffer[] components;
    private int[] indices;
    private int lastAccessedComponentId;
    private final ByteOrder order;

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public boolean hasArray() {
        return false;
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public boolean isDirect() {
        return false;
    }

    public CompositeChannelBuffer(ByteOrder byteOrder, List<ChannelBuffer> list) {
        this.order = byteOrder;
        setComponents(list);
    }

    public List<ChannelBuffer> decompose(int i, int i2) {
        if (i2 == 0) {
            return Collections.emptyList();
        }
        if (i + i2 > capacity()) {
            throw new IndexOutOfBoundsException();
        }
        int iComponentId = componentId(i);
        ArrayList arrayList = new ArrayList(this.components.length);
        ChannelBuffer channelBufferDuplicate = this.components[iComponentId].duplicate();
        channelBufferDuplicate.readerIndex(i - this.indices[iComponentId]);
        while (true) {
            int i3 = channelBufferDuplicate.readableBytes();
            if (i2 <= i3) {
                channelBufferDuplicate.writerIndex(channelBufferDuplicate.readerIndex() + i2);
                arrayList.add(channelBufferDuplicate);
                break;
            }
            arrayList.add(channelBufferDuplicate);
            i2 -= i3;
            iComponentId++;
            channelBufferDuplicate = this.components[iComponentId].duplicate();
            if (i2 <= 0) {
                break;
            }
        }
        for (int i4 = 0; i4 < arrayList.size(); i4++) {
            arrayList.set(i4, ((ChannelBuffer) arrayList.get(i4)).slice());
        }
        return arrayList;
    }

    private void setComponents(List<ChannelBuffer> list) {
        this.lastAccessedComponentId = 0;
        this.components = new ChannelBuffer[list.size()];
        int i = 0;
        while (true) {
            ChannelBuffer[] channelBufferArr = this.components;
            if (i < channelBufferArr.length) {
                ChannelBuffer channelBuffer = list.get(i);
                if (channelBuffer.order() != order()) {
                    throw new IllegalArgumentException("All buffers must have the same endianness.");
                }
                this.components[i] = channelBuffer;
                i++;
            } else {
                int i2 = 1;
                int[] iArr = new int[channelBufferArr.length + 1];
                this.indices = iArr;
                iArr[0] = 0;
                while (true) {
                    ChannelBuffer[] channelBufferArr2 = this.components;
                    if (i2 <= channelBufferArr2.length) {
                        int[] iArr2 = this.indices;
                        int i3 = i2 - 1;
                        iArr2[i2] = iArr2[i3] + channelBufferArr2[i3].capacity();
                        i2++;
                    } else {
                        setIndex(0, capacity());
                        return;
                    }
                }
            }
        }
    }

    private CompositeChannelBuffer(CompositeChannelBuffer compositeChannelBuffer) {
        this.order = compositeChannelBuffer.order;
        this.components = (ChannelBuffer[]) compositeChannelBuffer.components.clone();
        this.indices = (int[]) compositeChannelBuffer.indices.clone();
        setIndex(compositeChannelBuffer.readerIndex(), compositeChannelBuffer.writerIndex());
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public ChannelBufferFactory factory() {
        return HeapChannelBufferFactory.getInstance(order());
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public ByteOrder order() {
        return this.order;
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public byte[] array() {
        throw new UnsupportedOperationException();
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public int arrayOffset() {
        throw new UnsupportedOperationException();
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public int capacity() {
        return this.indices[this.components.length];
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public byte getByte(int i) {
        int iComponentId = componentId(i);
        return this.components[iComponentId].getByte(i - this.indices[iComponentId]);
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public short getShort(int i) {
        int iComponentId = componentId(i);
        int i2 = i + 2;
        int[] iArr = this.indices;
        if (i2 <= iArr[iComponentId + 1]) {
            return this.components[iComponentId].getShort(i - iArr[iComponentId]);
        }
        if (order() == ByteOrder.BIG_ENDIAN) {
            return (short) ((getByte(i + 1) & 255) | ((getByte(i) & 255) << 8));
        }
        return (short) (((getByte(i + 1) & 255) << 8) | (getByte(i) & 255));
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public int getUnsignedMedium(int i) {
        int iComponentId = componentId(i);
        int i2 = i + 3;
        int[] iArr = this.indices;
        if (i2 <= iArr[iComponentId + 1]) {
            return this.components[iComponentId].getUnsignedMedium(i - iArr[iComponentId]);
        }
        if (order() == ByteOrder.BIG_ENDIAN) {
            return (getByte(i + 2) & 255) | ((getShort(i) & UShort.MAX_VALUE) << 8);
        }
        return ((getByte(i + 2) & 255) << 16) | (getShort(i) & UShort.MAX_VALUE);
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public int getInt(int i) {
        int iComponentId = componentId(i);
        int i2 = i + 4;
        int[] iArr = this.indices;
        if (i2 <= iArr[iComponentId + 1]) {
            return this.components[iComponentId].getInt(i - iArr[iComponentId]);
        }
        if (order() == ByteOrder.BIG_ENDIAN) {
            return (getShort(i + 2) & UShort.MAX_VALUE) | ((getShort(i) & UShort.MAX_VALUE) << 16);
        }
        return ((getShort(i + 2) & UShort.MAX_VALUE) << 16) | (getShort(i) & UShort.MAX_VALUE);
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public long getLong(int i) {
        int iComponentId = componentId(i);
        int i2 = i + 8;
        int[] iArr = this.indices;
        if (i2 <= iArr[iComponentId + 1]) {
            return this.components[iComponentId].getLong(i - iArr[iComponentId]);
        }
        if (order() == ByteOrder.BIG_ENDIAN) {
            return ((((long) getInt(i)) & 4294967295L) << 32) | (((long) getInt(i + 4)) & 4294967295L);
        }
        return (((long) getInt(i)) & 4294967295L) | ((4294967295L & ((long) getInt(i + 4))) << 32);
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public void getBytes(int i, byte[] bArr, int i2, int i3) {
        int iComponentId = componentId(i);
        if (i > capacity() - i3 || i2 > bArr.length - i3) {
            throw new IndexOutOfBoundsException();
        }
        while (i3 > 0) {
            ChannelBuffer channelBuffer = this.components[iComponentId];
            int i4 = i - this.indices[iComponentId];
            int iMin = Math.min(i3, channelBuffer.capacity() - i4);
            channelBuffer.getBytes(i4, bArr, i2, iMin);
            i += iMin;
            i2 += iMin;
            i3 -= iMin;
            iComponentId++;
        }
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public void getBytes(int i, ByteBuffer byteBuffer) {
        int iComponentId = componentId(i);
        int iLimit = byteBuffer.limit();
        int iRemaining = byteBuffer.remaining();
        if (i > capacity() - iRemaining) {
            throw new IndexOutOfBoundsException();
        }
        while (iRemaining > 0) {
            try {
                ChannelBuffer channelBuffer = this.components[iComponentId];
                int i2 = i - this.indices[iComponentId];
                int iMin = Math.min(iRemaining, channelBuffer.capacity() - i2);
                byteBuffer.limit(byteBuffer.position() + iMin);
                channelBuffer.getBytes(i2, byteBuffer);
                i += iMin;
                iRemaining -= iMin;
                iComponentId++;
            } finally {
                byteBuffer.limit(iLimit);
            }
        }
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public void getBytes(int i, ChannelBuffer channelBuffer, int i2, int i3) {
        int iComponentId = componentId(i);
        if (i > capacity() - i3 || i2 > channelBuffer.capacity() - i3) {
            throw new IndexOutOfBoundsException();
        }
        while (i3 > 0) {
            ChannelBuffer channelBuffer2 = this.components[iComponentId];
            int i4 = i - this.indices[iComponentId];
            int iMin = Math.min(i3, channelBuffer2.capacity() - i4);
            channelBuffer2.getBytes(i4, channelBuffer, i2, iMin);
            i += iMin;
            i2 += iMin;
            i3 -= iMin;
            iComponentId++;
        }
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public int getBytes(int i, GatheringByteChannel gatheringByteChannel, int i2) throws IOException {
        return gatheringByteChannel.write(toByteBuffer(i, i2));
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public void getBytes(int i, OutputStream outputStream, int i2) throws IOException {
        int iComponentId = componentId(i);
        if (i > capacity() - i2) {
            throw new IndexOutOfBoundsException();
        }
        while (i2 > 0) {
            ChannelBuffer channelBuffer = this.components[iComponentId];
            int i3 = i - this.indices[iComponentId];
            int iMin = Math.min(i2, channelBuffer.capacity() - i3);
            channelBuffer.getBytes(i3, outputStream, iMin);
            i += iMin;
            i2 -= iMin;
            iComponentId++;
        }
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public void setByte(int i, int i2) {
        int iComponentId = componentId(i);
        this.components[iComponentId].setByte(i - this.indices[iComponentId], i2);
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public void setShort(int i, int i2) {
        int iComponentId = componentId(i);
        int i3 = i + 2;
        int[] iArr = this.indices;
        if (i3 <= iArr[iComponentId + 1]) {
            this.components[iComponentId].setShort(i - iArr[iComponentId], i2);
        } else if (order() == ByteOrder.BIG_ENDIAN) {
            setByte(i, (byte) (i2 >>> 8));
            setByte(i + 1, (byte) i2);
        } else {
            setByte(i, (byte) i2);
            setByte(i + 1, (byte) (i2 >>> 8));
        }
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public void setMedium(int i, int i2) {
        int iComponentId = componentId(i);
        int i3 = i + 3;
        int[] iArr = this.indices;
        if (i3 <= iArr[iComponentId + 1]) {
            this.components[iComponentId].setMedium(i - iArr[iComponentId], i2);
        } else if (order() == ByteOrder.BIG_ENDIAN) {
            setShort(i, (short) (i2 >> 8));
            setByte(i + 2, (byte) i2);
        } else {
            setShort(i, (short) i2);
            setByte(i + 2, (byte) (i2 >>> 16));
        }
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public void setInt(int i, int i2) {
        int iComponentId = componentId(i);
        int i3 = i + 4;
        int[] iArr = this.indices;
        if (i3 <= iArr[iComponentId + 1]) {
            this.components[iComponentId].setInt(i - iArr[iComponentId], i2);
        } else if (order() == ByteOrder.BIG_ENDIAN) {
            setShort(i, (short) (i2 >>> 16));
            setShort(i + 2, (short) i2);
        } else {
            setShort(i, (short) i2);
            setShort(i + 2, (short) (i2 >>> 16));
        }
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public void setLong(int i, long j) {
        int iComponentId = componentId(i);
        int i2 = i + 8;
        int[] iArr = this.indices;
        if (i2 <= iArr[iComponentId + 1]) {
            this.components[iComponentId].setLong(i - iArr[iComponentId], j);
        } else if (order() == ByteOrder.BIG_ENDIAN) {
            setInt(i, (int) (j >>> 32));
            setInt(i + 4, (int) j);
        } else {
            setInt(i, (int) j);
            setInt(i + 4, (int) (j >>> 32));
        }
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public void setBytes(int i, byte[] bArr, int i2, int i3) {
        int iComponentId = componentId(i);
        if (i > capacity() - i3 || i2 > bArr.length - i3) {
            throw new IndexOutOfBoundsException();
        }
        while (i3 > 0) {
            ChannelBuffer channelBuffer = this.components[iComponentId];
            int i4 = i - this.indices[iComponentId];
            int iMin = Math.min(i3, channelBuffer.capacity() - i4);
            channelBuffer.setBytes(i4, bArr, i2, iMin);
            i += iMin;
            i2 += iMin;
            i3 -= iMin;
            iComponentId++;
        }
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public void setBytes(int i, ByteBuffer byteBuffer) {
        int iComponentId = componentId(i);
        int iLimit = byteBuffer.limit();
        int iRemaining = byteBuffer.remaining();
        if (i > capacity() - iRemaining) {
            throw new IndexOutOfBoundsException();
        }
        while (iRemaining > 0) {
            try {
                ChannelBuffer channelBuffer = this.components[iComponentId];
                int i2 = i - this.indices[iComponentId];
                int iMin = Math.min(iRemaining, channelBuffer.capacity() - i2);
                byteBuffer.limit(byteBuffer.position() + iMin);
                channelBuffer.setBytes(i2, byteBuffer);
                i += iMin;
                iRemaining -= iMin;
                iComponentId++;
            } finally {
                byteBuffer.limit(iLimit);
            }
        }
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public void setBytes(int i, ChannelBuffer channelBuffer, int i2, int i3) {
        int iComponentId = componentId(i);
        if (i > capacity() - i3 || i2 > channelBuffer.capacity() - i3) {
            throw new IndexOutOfBoundsException();
        }
        while (i3 > 0) {
            ChannelBuffer channelBuffer2 = this.components[iComponentId];
            int i4 = i - this.indices[iComponentId];
            int iMin = Math.min(i3, channelBuffer2.capacity() - i4);
            channelBuffer2.setBytes(i4, channelBuffer, i2, iMin);
            i += iMin;
            i2 += iMin;
            i3 -= iMin;
            iComponentId++;
        }
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public int setBytes(int i, InputStream inputStream, int i2) throws IOException {
        int iComponentId = componentId(i);
        if (i > capacity() - i2) {
            throw new IndexOutOfBoundsException();
        }
        int i3 = 0;
        while (true) {
            ChannelBuffer channelBuffer = this.components[iComponentId];
            int i4 = i - this.indices[iComponentId];
            int iMin = Math.min(i2, channelBuffer.capacity() - i4);
            int bytes = channelBuffer.setBytes(i4, inputStream, iMin);
            if (bytes >= 0) {
                if (bytes == iMin) {
                    i += iMin;
                    i2 -= iMin;
                    i3 += iMin;
                    iComponentId++;
                } else {
                    i += bytes;
                    i2 -= bytes;
                    i3 += bytes;
                }
                if (i2 <= 0) {
                    break;
                }
            } else if (i3 == 0) {
                return -1;
            }
        }
        return i3;
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public int setBytes(int i, ScatteringByteChannel scatteringByteChannel, int i2) throws IOException {
        int iComponentId = componentId(i);
        if (i > capacity() - i2) {
            throw new IndexOutOfBoundsException();
        }
        int i3 = 0;
        do {
            ChannelBuffer channelBuffer = this.components[iComponentId];
            int i4 = i - this.indices[iComponentId];
            int iMin = Math.min(i2, channelBuffer.capacity() - i4);
            int bytes = channelBuffer.setBytes(i4, scatteringByteChannel, iMin);
            if (bytes == iMin) {
                i += iMin;
                i2 -= iMin;
                i3 += iMin;
                iComponentId++;
            } else {
                i += bytes;
                i2 -= bytes;
                i3 += bytes;
            }
        } while (i2 > 0);
        return i3;
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public ChannelBuffer duplicate() {
        CompositeChannelBuffer compositeChannelBuffer = new CompositeChannelBuffer(this);
        compositeChannelBuffer.setIndex(readerIndex(), writerIndex());
        return compositeChannelBuffer;
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public ChannelBuffer copy(int i, int i2) {
        int iComponentId = componentId(i);
        if (i > capacity() - i2) {
            throw new IndexOutOfBoundsException();
        }
        ChannelBuffer buffer = factory().getBuffer(order(), i2);
        copyTo(i, i2, iComponentId, buffer);
        return buffer;
    }

    private void copyTo(int i, int i2, int i3, ChannelBuffer channelBuffer) {
        int i4 = 0;
        while (i2 > 0) {
            ChannelBuffer channelBuffer2 = this.components[i3];
            int i5 = i - this.indices[i3];
            int iMin = Math.min(i2, channelBuffer2.capacity() - i5);
            channelBuffer2.getBytes(i5, channelBuffer, i4, iMin);
            i += iMin;
            i4 += iMin;
            i2 -= iMin;
            i3++;
        }
        channelBuffer.writerIndex(channelBuffer.capacity());
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public ChannelBuffer slice(int i, int i2) {
        if (i == 0) {
            if (i2 == 0) {
                return ChannelBuffers.EMPTY_BUFFER;
            }
        } else {
            if (i < 0 || i > capacity() - i2) {
                throw new IndexOutOfBoundsException();
            }
            if (i2 == 0) {
                return ChannelBuffers.EMPTY_BUFFER;
            }
        }
        List<ChannelBuffer> listDecompose = decompose(i, i2);
        int size = listDecompose.size();
        if (size == 0) {
            return ChannelBuffers.EMPTY_BUFFER;
        }
        if (size == 1) {
            return listDecompose.get(0);
        }
        return new CompositeChannelBuffer(order(), listDecompose);
    }

    @Override // org.jboss.netty.buffer.ChannelBuffer
    public ByteBuffer toByteBuffer(int i, int i2) {
        ChannelBuffer[] channelBufferArr = this.components;
        if (channelBufferArr.length == 1) {
            return channelBufferArr[0].toByteBuffer(i, i2);
        }
        ByteBuffer[] byteBuffers = toByteBuffers(i, i2);
        ByteBuffer byteBufferOrder = ByteBuffer.allocate(i2).order(order());
        for (ByteBuffer byteBuffer : byteBuffers) {
            byteBufferOrder.put(byteBuffer);
        }
        byteBufferOrder.flip();
        return byteBufferOrder;
    }

    @Override // org.jboss.netty.buffer.AbstractChannelBuffer, org.jboss.netty.buffer.ChannelBuffer
    public ByteBuffer[] toByteBuffers(int i, int i2) {
        int iComponentId = componentId(i);
        if (i + i2 > capacity()) {
            throw new IndexOutOfBoundsException();
        }
        ArrayList arrayList = new ArrayList(this.components.length);
        while (i2 > 0) {
            ChannelBuffer channelBuffer = this.components[iComponentId];
            int i3 = i - this.indices[iComponentId];
            int iMin = Math.min(i2, channelBuffer.capacity() - i3);
            arrayList.add(channelBuffer.toByteBuffer(i3, iMin));
            i += iMin;
            i2 -= iMin;
            iComponentId++;
        }
        return (ByteBuffer[]) arrayList.toArray(new ByteBuffer[arrayList.size()]);
    }

    private int componentId(int i) {
        int i2 = this.lastAccessedComponentId;
        int[] iArr = this.indices;
        if (i >= iArr[i2]) {
            int i3 = i2 + 1;
            if (i < iArr[i3]) {
                return i2;
            }
            while (i3 < this.components.length) {
                int i4 = i3 + 1;
                if (i < this.indices[i4]) {
                    this.lastAccessedComponentId = i3;
                    return i3;
                }
                i3 = i4;
            }
        } else {
            for (int i5 = i2 - 1; i5 >= 0; i5--) {
                if (i >= this.indices[i5]) {
                    this.lastAccessedComponentId = i5;
                    return i5;
                }
            }
        }
        throw new IndexOutOfBoundsException();
    }

    @Override // org.jboss.netty.buffer.AbstractChannelBuffer, org.jboss.netty.buffer.ChannelBuffer
    public void discardReadBytes() {
        int i;
        int iWriterIndex;
        int i2 = readerIndex();
        if (i2 == 0) {
            return;
        }
        int iWriterIndex2 = writerIndex();
        List<ChannelBuffer> listDecompose = decompose(i2, capacity() - i2);
        ChannelBuffer channelBufferBuffer = ChannelBuffers.buffer(order(), i2);
        channelBufferBuffer.writerIndex(i2);
        listDecompose.add(channelBufferBuffer);
        try {
            resetReaderIndex();
            i = readerIndex();
        } catch (IndexOutOfBoundsException unused) {
            i = i2;
        }
        try {
            resetWriterIndex();
            iWriterIndex = writerIndex();
        } catch (IndexOutOfBoundsException unused2) {
            iWriterIndex = iWriterIndex2;
        }
        setComponents(listDecompose);
        setIndex(Math.max(i - i2, 0), Math.max(iWriterIndex - i2, 0));
        markReaderIndex();
        markWriterIndex();
        setIndex(0, Math.max(iWriterIndex2 - i2, 0));
    }

    @Override // org.jboss.netty.buffer.AbstractChannelBuffer, org.jboss.netty.buffer.ChannelBuffer
    public String toString() {
        return super.toString().substring(0, r0.length() - 1) + ", components=" + this.components.length + ")";
    }
}
