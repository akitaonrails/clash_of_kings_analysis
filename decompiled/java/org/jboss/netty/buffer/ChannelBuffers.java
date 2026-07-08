package org.jboss.netty.buffer;

import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.CharBuffer;
import java.nio.charset.CharacterCodingException;
import java.nio.charset.Charset;
import java.nio.charset.CharsetDecoder;
import java.nio.charset.CharsetEncoder;
import java.nio.charset.CoderResult;
import java.util.ArrayList;
import java.util.List;
import kotlin.UShort;
import net.sf.json.xml.JSONTypes;
import org.jboss.netty.util.CharsetUtil;

/* JADX INFO: loaded from: classes7.dex */
public class ChannelBuffers {
    public static final ByteOrder BIG_ENDIAN = ByteOrder.BIG_ENDIAN;
    public static final ByteOrder LITTLE_ENDIAN = ByteOrder.LITTLE_ENDIAN;
    public static final ChannelBuffer EMPTY_BUFFER = new BigEndianHeapChannelBuffer(0);
    private static final char[] HEXDUMP_TABLE = new char[1024];

    public static int swapMedium(int i) {
        return ((i >>> 16) & 255) | ((i << 16) & 16711680) | (65280 & i);
    }

    public static short swapShort(short s) {
        return (short) (((s >>> 8) & 255) | (s << 8));
    }

    static {
        char[] charArray = "0123456789abcdef".toCharArray();
        for (int i = 0; i < 256; i++) {
            char[] cArr = HEXDUMP_TABLE;
            int i2 = i << 1;
            cArr[i2] = charArray[(i >>> 4) & 15];
            cArr[i2 + 1] = charArray[i & 15];
        }
    }

    public static ChannelBuffer buffer(int i) {
        return buffer(BIG_ENDIAN, i);
    }

    public static ChannelBuffer buffer(ByteOrder byteOrder, int i) {
        if (byteOrder == BIG_ENDIAN) {
            if (i == 0) {
                return EMPTY_BUFFER;
            }
            return new BigEndianHeapChannelBuffer(i);
        }
        if (byteOrder != LITTLE_ENDIAN) {
            throw new NullPointerException("endianness");
        }
        if (i == 0) {
            return EMPTY_BUFFER;
        }
        return new LittleEndianHeapChannelBuffer(i);
    }

    public static ChannelBuffer directBuffer(int i) {
        return directBuffer(BIG_ENDIAN, i);
    }

    public static ChannelBuffer directBuffer(ByteOrder byteOrder, int i) {
        if (byteOrder == null) {
            throw new NullPointerException("endianness");
        }
        if (i == 0) {
            return EMPTY_BUFFER;
        }
        ByteBufferBackedChannelBuffer byteBufferBackedChannelBuffer = new ByteBufferBackedChannelBuffer(ByteBuffer.allocateDirect(i).order(byteOrder));
        byteBufferBackedChannelBuffer.clear();
        return byteBufferBackedChannelBuffer;
    }

    public static ChannelBuffer dynamicBuffer() {
        return dynamicBuffer(BIG_ENDIAN, 256);
    }

    public static ChannelBuffer dynamicBuffer(ChannelBufferFactory channelBufferFactory) {
        if (channelBufferFactory == null) {
            throw new NullPointerException("factory");
        }
        return new DynamicChannelBuffer(channelBufferFactory.getDefaultOrder(), 256, channelBufferFactory);
    }

    public static ChannelBuffer dynamicBuffer(int i) {
        return dynamicBuffer(BIG_ENDIAN, i);
    }

    public static ChannelBuffer dynamicBuffer(ByteOrder byteOrder, int i) {
        return new DynamicChannelBuffer(byteOrder, i);
    }

    public static ChannelBuffer dynamicBuffer(int i, ChannelBufferFactory channelBufferFactory) {
        if (channelBufferFactory == null) {
            throw new NullPointerException("factory");
        }
        return new DynamicChannelBuffer(channelBufferFactory.getDefaultOrder(), i, channelBufferFactory);
    }

    public static ChannelBuffer dynamicBuffer(ByteOrder byteOrder, int i, ChannelBufferFactory channelBufferFactory) {
        return new DynamicChannelBuffer(byteOrder, i, channelBufferFactory);
    }

    public static ChannelBuffer wrappedBuffer(byte[] bArr) {
        return wrappedBuffer(BIG_ENDIAN, bArr);
    }

    public static ChannelBuffer wrappedBuffer(ByteOrder byteOrder, byte[] bArr) {
        if (byteOrder == BIG_ENDIAN) {
            if (bArr.length == 0) {
                return EMPTY_BUFFER;
            }
            return new BigEndianHeapChannelBuffer(bArr);
        }
        if (byteOrder == LITTLE_ENDIAN) {
            if (bArr.length == 0) {
                return EMPTY_BUFFER;
            }
            return new LittleEndianHeapChannelBuffer(bArr);
        }
        throw new NullPointerException("endianness");
    }

    public static ChannelBuffer wrappedBuffer(byte[] bArr, int i, int i2) {
        return wrappedBuffer(BIG_ENDIAN, bArr, i, i2);
    }

    public static ChannelBuffer wrappedBuffer(ByteOrder byteOrder, byte[] bArr, int i, int i2) {
        if (byteOrder == null) {
            throw new NullPointerException("endianness");
        }
        if (i != 0) {
            if (i2 == 0) {
                return EMPTY_BUFFER;
            }
            return new SlicedChannelBuffer(wrappedBuffer(byteOrder, bArr), i, i2);
        }
        if (i2 == bArr.length) {
            return wrappedBuffer(byteOrder, bArr);
        }
        if (i2 == 0) {
            return EMPTY_BUFFER;
        }
        return new TruncatedChannelBuffer(wrappedBuffer(byteOrder, bArr), i2);
    }

    public static ChannelBuffer wrappedBuffer(ByteBuffer byteBuffer) {
        if (!byteBuffer.hasRemaining()) {
            return EMPTY_BUFFER;
        }
        if (byteBuffer.hasArray()) {
            return wrappedBuffer(byteBuffer.order(), byteBuffer.array(), byteBuffer.arrayOffset(), byteBuffer.remaining());
        }
        return new ByteBufferBackedChannelBuffer(byteBuffer);
    }

    public static ChannelBuffer wrappedBuffer(ChannelBuffer channelBuffer) {
        if (channelBuffer.readable()) {
            return channelBuffer.slice();
        }
        return EMPTY_BUFFER;
    }

    public static ChannelBuffer wrappedBuffer(byte[]... bArr) {
        return wrappedBuffer(BIG_ENDIAN, bArr);
    }

    public static ChannelBuffer wrappedBuffer(ByteOrder byteOrder, byte[]... bArr) {
        int length = bArr.length;
        if (length != 0) {
            if (length == 1) {
                byte[] bArr2 = bArr[0];
                if (bArr2.length != 0) {
                    return wrappedBuffer(byteOrder, bArr2);
                }
            } else {
                ArrayList arrayList = new ArrayList(bArr.length);
                for (byte[] bArr3 : bArr) {
                    if (bArr3 == null) {
                        break;
                    }
                    if (bArr3.length > 0) {
                        arrayList.add(wrappedBuffer(byteOrder, bArr3));
                    }
                }
                return compositeBuffer(byteOrder, arrayList);
            }
        }
        return EMPTY_BUFFER;
    }

    private static ChannelBuffer compositeBuffer(ByteOrder byteOrder, List<ChannelBuffer> list) {
        int size = list.size();
        if (size == 0) {
            return EMPTY_BUFFER;
        }
        if (size == 1) {
            return list.get(0);
        }
        return new CompositeChannelBuffer(byteOrder, list);
    }

    public static ChannelBuffer wrappedBuffer(ChannelBuffer... channelBufferArr) {
        int length = channelBufferArr.length;
        if (length != 0) {
            if (length == 1) {
                if (channelBufferArr[0].readable()) {
                    return wrappedBuffer(channelBufferArr[0]);
                }
            } else {
                ArrayList arrayList = new ArrayList(channelBufferArr.length);
                ByteOrder byteOrderOrder = null;
                for (ChannelBuffer channelBuffer : channelBufferArr) {
                    if (channelBuffer == null) {
                        break;
                    }
                    if (channelBuffer.readable()) {
                        if (byteOrderOrder != null) {
                            if (!byteOrderOrder.equals(channelBuffer.order())) {
                                throw new IllegalArgumentException("inconsistent byte order");
                            }
                        } else {
                            byteOrderOrder = channelBuffer.order();
                        }
                        if (channelBuffer instanceof CompositeChannelBuffer) {
                            arrayList.addAll(((CompositeChannelBuffer) channelBuffer).decompose(channelBuffer.readerIndex(), channelBuffer.readableBytes()));
                        } else {
                            arrayList.add(channelBuffer.slice());
                        }
                    }
                }
                return compositeBuffer(byteOrderOrder, arrayList);
            }
        }
        return EMPTY_BUFFER;
    }

    public static ChannelBuffer wrappedBuffer(ByteBuffer... byteBufferArr) {
        int length = byteBufferArr.length;
        if (length != 0) {
            if (length == 1) {
                if (byteBufferArr[0].hasRemaining()) {
                    return wrappedBuffer(byteBufferArr[0]);
                }
            } else {
                ArrayList arrayList = new ArrayList(byteBufferArr.length);
                ByteOrder byteOrderOrder = null;
                for (ByteBuffer byteBuffer : byteBufferArr) {
                    if (byteBuffer == null) {
                        break;
                    }
                    if (byteBuffer.hasRemaining()) {
                        if (byteOrderOrder != null) {
                            if (!byteOrderOrder.equals(byteBuffer.order())) {
                                throw new IllegalArgumentException("inconsistent byte order");
                            }
                        } else {
                            byteOrderOrder = byteBuffer.order();
                        }
                        arrayList.add(wrappedBuffer(byteBuffer));
                    }
                }
                return compositeBuffer(byteOrderOrder, arrayList);
            }
        }
        return EMPTY_BUFFER;
    }

    public static ChannelBuffer copiedBuffer(byte[] bArr) {
        return copiedBuffer(BIG_ENDIAN, bArr);
    }

    public static ChannelBuffer copiedBuffer(ByteOrder byteOrder, byte[] bArr) {
        if (byteOrder == BIG_ENDIAN) {
            if (bArr.length == 0) {
                return EMPTY_BUFFER;
            }
            return new BigEndianHeapChannelBuffer((byte[]) bArr.clone());
        }
        if (byteOrder == LITTLE_ENDIAN) {
            if (bArr.length == 0) {
                return EMPTY_BUFFER;
            }
            return new LittleEndianHeapChannelBuffer((byte[]) bArr.clone());
        }
        throw new NullPointerException("endianness");
    }

    public static ChannelBuffer copiedBuffer(byte[] bArr, int i, int i2) {
        return copiedBuffer(BIG_ENDIAN, bArr, i, i2);
    }

    public static ChannelBuffer copiedBuffer(ByteOrder byteOrder, byte[] bArr, int i, int i2) {
        if (byteOrder == null) {
            throw new NullPointerException("endianness");
        }
        if (i2 == 0) {
            return EMPTY_BUFFER;
        }
        byte[] bArr2 = new byte[i2];
        System.arraycopy(bArr, i, bArr2, 0, i2);
        return wrappedBuffer(byteOrder, bArr2);
    }

    public static ChannelBuffer copiedBuffer(ByteBuffer byteBuffer) {
        int iRemaining = byteBuffer.remaining();
        if (iRemaining == 0) {
            return EMPTY_BUFFER;
        }
        byte[] bArr = new byte[iRemaining];
        int iPosition = byteBuffer.position();
        try {
            byteBuffer.get(bArr);
            byteBuffer.position(iPosition);
            return wrappedBuffer(byteBuffer.order(), bArr);
        } catch (Throwable th) {
            byteBuffer.position(iPosition);
            throw th;
        }
    }

    public static ChannelBuffer copiedBuffer(ChannelBuffer channelBuffer) {
        if (channelBuffer.readable()) {
            return channelBuffer.copy();
        }
        return EMPTY_BUFFER;
    }

    public static ChannelBuffer copiedBuffer(byte[]... bArr) {
        return copiedBuffer(BIG_ENDIAN, bArr);
    }

    public static ChannelBuffer copiedBuffer(ByteOrder byteOrder, byte[]... bArr) {
        int length = bArr.length;
        if (length == 0) {
            return EMPTY_BUFFER;
        }
        if (length == 1) {
            byte[] bArr2 = bArr[0];
            if (bArr2.length == 0) {
                return EMPTY_BUFFER;
            }
            return copiedBuffer(byteOrder, bArr2);
        }
        int length2 = 0;
        for (byte[] bArr3 : bArr) {
            if (Integer.MAX_VALUE - length2 < bArr3.length) {
                throw new IllegalArgumentException("The total length of the specified arrays is too big.");
            }
            length2 += bArr3.length;
        }
        if (length2 == 0) {
            return EMPTY_BUFFER;
        }
        byte[] bArr4 = new byte[length2];
        int length3 = 0;
        for (byte[] bArr5 : bArr) {
            System.arraycopy(bArr5, 0, bArr4, length3, bArr5.length);
            length3 += bArr5.length;
        }
        return wrappedBuffer(byteOrder, bArr4);
    }

    public static ChannelBuffer copiedBuffer(ChannelBuffer... channelBufferArr) {
        int length = channelBufferArr.length;
        if (length == 0) {
            return EMPTY_BUFFER;
        }
        if (length == 1) {
            return copiedBuffer(channelBufferArr[0]);
        }
        ChannelBuffer[] channelBufferArr2 = new ChannelBuffer[channelBufferArr.length];
        for (int i = 0; i < channelBufferArr.length; i++) {
            channelBufferArr2[i] = copiedBuffer(channelBufferArr[i]);
        }
        return wrappedBuffer(channelBufferArr2);
    }

    public static ChannelBuffer copiedBuffer(ByteBuffer... byteBufferArr) {
        int length = byteBufferArr.length;
        if (length == 0) {
            return EMPTY_BUFFER;
        }
        if (length == 1) {
            return copiedBuffer(byteBufferArr[0]);
        }
        ChannelBuffer[] channelBufferArr = new ChannelBuffer[byteBufferArr.length];
        for (int i = 0; i < byteBufferArr.length; i++) {
            channelBufferArr[i] = copiedBuffer(byteBufferArr[i]);
        }
        return wrappedBuffer(channelBufferArr);
    }

    public static ChannelBuffer copiedBuffer(CharSequence charSequence, Charset charset) {
        return copiedBuffer(BIG_ENDIAN, charSequence, charset);
    }

    public static ChannelBuffer copiedBuffer(CharSequence charSequence, int i, int i2, Charset charset) {
        return copiedBuffer(BIG_ENDIAN, charSequence, i, i2, charset);
    }

    public static ChannelBuffer copiedBuffer(ByteOrder byteOrder, CharSequence charSequence, Charset charset) {
        if (charSequence == null) {
            throw new NullPointerException(JSONTypes.STRING);
        }
        if (charSequence instanceof CharBuffer) {
            return copiedBuffer(byteOrder, (CharBuffer) charSequence, charset);
        }
        return copiedBuffer(byteOrder, CharBuffer.wrap(charSequence), charset);
    }

    public static ChannelBuffer copiedBuffer(ByteOrder byteOrder, CharSequence charSequence, int i, int i2, Charset charset) {
        if (charSequence == null) {
            throw new NullPointerException(JSONTypes.STRING);
        }
        if (i2 == 0) {
            return EMPTY_BUFFER;
        }
        if (charSequence instanceof CharBuffer) {
            CharBuffer charBuffer = (CharBuffer) charSequence;
            if (charBuffer.hasArray()) {
                return copiedBuffer(byteOrder, charBuffer.array(), charBuffer.arrayOffset() + charBuffer.position() + i, i2, charset);
            }
            CharBuffer charBufferSlice = charBuffer.slice();
            charBufferSlice.limit(i2);
            charBufferSlice.position(i);
            return copiedBuffer(byteOrder, charBufferSlice, charset);
        }
        return copiedBuffer(byteOrder, CharBuffer.wrap(charSequence, i, i2 + i), charset);
    }

    public static ChannelBuffer copiedBuffer(char[] cArr, Charset charset) {
        return copiedBuffer(BIG_ENDIAN, cArr, 0, cArr.length, charset);
    }

    public static ChannelBuffer copiedBuffer(char[] cArr, int i, int i2, Charset charset) {
        return copiedBuffer(BIG_ENDIAN, cArr, i, i2, charset);
    }

    public static ChannelBuffer copiedBuffer(ByteOrder byteOrder, char[] cArr, Charset charset) {
        return copiedBuffer(byteOrder, cArr, 0, cArr.length, charset);
    }

    public static ChannelBuffer copiedBuffer(ByteOrder byteOrder, char[] cArr, int i, int i2, Charset charset) {
        if (cArr == null) {
            throw new NullPointerException(JSONTypes.ARRAY);
        }
        if (i2 == 0) {
            return EMPTY_BUFFER;
        }
        return copiedBuffer(byteOrder, CharBuffer.wrap(cArr, i, i2), charset);
    }

    private static ChannelBuffer copiedBuffer(ByteOrder byteOrder, CharBuffer charBuffer, Charset charset) {
        ByteBuffer byteBufferEncodeString = encodeString(charBuffer, charset);
        ChannelBuffer channelBufferWrappedBuffer = wrappedBuffer(byteOrder, byteBufferEncodeString.array());
        channelBufferWrappedBuffer.writerIndex(byteBufferEncodeString.remaining());
        return channelBufferWrappedBuffer;
    }

    @Deprecated
    public static ChannelBuffer copiedBuffer(String str, String str2) {
        return copiedBuffer(str, Charset.forName(str2));
    }

    @Deprecated
    public static ChannelBuffer copiedBuffer(ByteOrder byteOrder, String str, String str2) {
        return copiedBuffer(byteOrder, str, Charset.forName(str2));
    }

    public static ChannelBuffer unmodifiableBuffer(ChannelBuffer channelBuffer) {
        if (channelBuffer instanceof ReadOnlyChannelBuffer) {
            channelBuffer = ((ReadOnlyChannelBuffer) channelBuffer).unwrap();
        }
        return new ReadOnlyChannelBuffer(channelBuffer);
    }

    public static String hexDump(ChannelBuffer channelBuffer) {
        return hexDump(channelBuffer, channelBuffer.readerIndex(), channelBuffer.readableBytes());
    }

    public static String hexDump(ChannelBuffer channelBuffer, int i, int i2) {
        if (i2 < 0) {
            throw new IllegalArgumentException("length: " + i2);
        }
        if (i2 == 0) {
            return "";
        }
        int i3 = i + i2;
        char[] cArr = new char[i2 << 1];
        int i4 = 0;
        while (i < i3) {
            System.arraycopy(HEXDUMP_TABLE, channelBuffer.getUnsignedByte(i) << 1, cArr, i4, 2);
            i++;
            i4 += 2;
        }
        return new String(cArr);
    }

    public static int hashCode(ChannelBuffer channelBuffer) {
        int iSwapInt;
        int i = channelBuffer.readableBytes();
        int i2 = i >>> 2;
        int i3 = i & 3;
        int i4 = channelBuffer.readerIndex();
        if (channelBuffer.order() == BIG_ENDIAN) {
            iSwapInt = 1;
            while (i2 > 0) {
                iSwapInt = (iSwapInt * 31) + channelBuffer.getInt(i4);
                i4 += 4;
                i2--;
            }
        } else {
            iSwapInt = 1;
            while (i2 > 0) {
                iSwapInt = (iSwapInt * 31) + swapInt(channelBuffer.getInt(i4));
                i4 += 4;
                i2--;
            }
        }
        while (i3 > 0) {
            iSwapInt = (iSwapInt * 31) + channelBuffer.getByte(i4);
            i3--;
            i4++;
        }
        if (iSwapInt == 0) {
            return 1;
        }
        return iSwapInt;
    }

    public static boolean equals(ChannelBuffer channelBuffer, ChannelBuffer channelBuffer2) {
        int i = channelBuffer.readableBytes();
        if (i != channelBuffer2.readableBytes()) {
            return false;
        }
        int i2 = i >>> 3;
        int i3 = channelBuffer.readerIndex();
        int i4 = channelBuffer2.readerIndex();
        if (channelBuffer.order() == channelBuffer2.order()) {
            while (i2 > 0) {
                if (channelBuffer.getLong(i3) != channelBuffer2.getLong(i4)) {
                    return false;
                }
                i3 += 8;
                i4 += 8;
                i2--;
            }
        } else {
            while (i2 > 0) {
                if (channelBuffer.getLong(i3) != swapLong(channelBuffer2.getLong(i4))) {
                    return false;
                }
                i3 += 8;
                i4 += 8;
                i2--;
            }
        }
        for (int i5 = i & 7; i5 > 0; i5--) {
            if (channelBuffer.getByte(i3) != channelBuffer2.getByte(i4)) {
                return false;
            }
            i3++;
            i4++;
        }
        return true;
    }

    public static int compare(ChannelBuffer channelBuffer, ChannelBuffer channelBuffer2) {
        int i = channelBuffer.readableBytes();
        int i2 = channelBuffer2.readableBytes();
        int iMin = Math.min(i, i2);
        int i3 = iMin >>> 2;
        int i4 = channelBuffer.readerIndex();
        int i5 = channelBuffer2.readerIndex();
        if (channelBuffer.order() == channelBuffer2.order()) {
            while (i3 > 0) {
                long unsignedInt = channelBuffer.getUnsignedInt(i4);
                long unsignedInt2 = channelBuffer2.getUnsignedInt(i5);
                if (unsignedInt > unsignedInt2) {
                    return 1;
                }
                if (unsignedInt < unsignedInt2) {
                    return -1;
                }
                i4 += 4;
                i5 += 4;
                i3--;
            }
        } else {
            while (i3 > 0) {
                long unsignedInt3 = channelBuffer.getUnsignedInt(i4);
                long jSwapInt = ((long) swapInt(channelBuffer2.getInt(i5))) & 4294967295L;
                if (unsignedInt3 > jSwapInt) {
                    return 1;
                }
                if (unsignedInt3 < jSwapInt) {
                    return -1;
                }
                i4 += 4;
                i5 += 4;
                i3--;
            }
        }
        for (int i6 = iMin & 3; i6 > 0; i6--) {
            byte b = channelBuffer.getByte(i4);
            byte b2 = channelBuffer2.getByte(i5);
            if (b > b2) {
                return 1;
            }
            if (b < b2) {
                return -1;
            }
            i4++;
            i5++;
        }
        return i - i2;
    }

    public static int indexOf(ChannelBuffer channelBuffer, int i, int i2, byte b) {
        if (i <= i2) {
            return firstIndexOf(channelBuffer, i, i2, b);
        }
        return lastIndexOf(channelBuffer, i, i2, b);
    }

    public static int indexOf(ChannelBuffer channelBuffer, int i, int i2, ChannelBufferIndexFinder channelBufferIndexFinder) {
        if (i <= i2) {
            return firstIndexOf(channelBuffer, i, i2, channelBufferIndexFinder);
        }
        return lastIndexOf(channelBuffer, i, i2, channelBufferIndexFinder);
    }

    public static int swapInt(int i) {
        return (swapShort((short) (i >>> 16)) & UShort.MAX_VALUE) | (swapShort((short) i) << 16);
    }

    public static long swapLong(long j) {
        return (((long) swapInt((int) (j >>> 32))) & 4294967295L) | (((long) swapInt((int) j)) << 32);
    }

    private static int firstIndexOf(ChannelBuffer channelBuffer, int i, int i2, byte b) {
        int iMax = Math.max(i, 0);
        if (iMax < i2 && channelBuffer.capacity() != 0) {
            while (iMax < i2) {
                if (channelBuffer.getByte(iMax) == b) {
                    return iMax;
                }
                iMax++;
            }
        }
        return -1;
    }

    private static int lastIndexOf(ChannelBuffer channelBuffer, int i, int i2, byte b) {
        int iMin = Math.min(i, channelBuffer.capacity());
        if (iMin >= 0 && channelBuffer.capacity() != 0) {
            for (int i3 = iMin - 1; i3 >= i2; i3--) {
                if (channelBuffer.getByte(i3) == b) {
                    return i3;
                }
            }
        }
        return -1;
    }

    private static int firstIndexOf(ChannelBuffer channelBuffer, int i, int i2, ChannelBufferIndexFinder channelBufferIndexFinder) {
        int iMax = Math.max(i, 0);
        if (iMax < i2 && channelBuffer.capacity() != 0) {
            while (iMax < i2) {
                if (channelBufferIndexFinder.find(channelBuffer, iMax)) {
                    return iMax;
                }
                iMax++;
            }
        }
        return -1;
    }

    private static int lastIndexOf(ChannelBuffer channelBuffer, int i, int i2, ChannelBufferIndexFinder channelBufferIndexFinder) {
        int iMin = Math.min(i, channelBuffer.capacity());
        if (iMin >= 0 && channelBuffer.capacity() != 0) {
            for (int i3 = iMin - 1; i3 >= i2; i3--) {
                if (channelBufferIndexFinder.find(channelBuffer, i3)) {
                    return i3;
                }
            }
        }
        return -1;
    }

    static ByteBuffer encodeString(CharBuffer charBuffer, Charset charset) {
        CharsetEncoder encoder = CharsetUtil.getEncoder(charset);
        ByteBuffer byteBufferAllocate = ByteBuffer.allocate((int) (((double) charBuffer.remaining()) * ((double) encoder.maxBytesPerChar())));
        try {
            CoderResult coderResultEncode = encoder.encode(charBuffer, byteBufferAllocate, true);
            if (!coderResultEncode.isUnderflow()) {
                coderResultEncode.throwException();
            }
            CoderResult coderResultFlush = encoder.flush(byteBufferAllocate);
            if (!coderResultFlush.isUnderflow()) {
                coderResultFlush.throwException();
            }
            byteBufferAllocate.flip();
            return byteBufferAllocate;
        } catch (CharacterCodingException e) {
            throw new IllegalStateException(e);
        }
    }

    static String decodeString(ByteBuffer byteBuffer, Charset charset) {
        CharsetDecoder decoder = CharsetUtil.getDecoder(charset);
        CharBuffer charBufferAllocate = CharBuffer.allocate((int) (((double) byteBuffer.remaining()) * ((double) decoder.maxCharsPerByte())));
        try {
            CoderResult coderResultDecode = decoder.decode(byteBuffer, charBufferAllocate, true);
            if (!coderResultDecode.isUnderflow()) {
                coderResultDecode.throwException();
            }
            CoderResult coderResultFlush = decoder.flush(charBufferAllocate);
            if (!coderResultFlush.isUnderflow()) {
                coderResultFlush.throwException();
            }
            return charBufferAllocate.flip().toString();
        } catch (CharacterCodingException e) {
            throw new IllegalStateException(e);
        }
    }

    private ChannelBuffers() {
    }
}
