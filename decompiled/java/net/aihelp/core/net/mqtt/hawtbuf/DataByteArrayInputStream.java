package net.aihelp.core.net.mqtt.hawtbuf;

import java.io.DataInput;
import java.io.IOException;
import java.io.InputStream;

/* JADX INFO: loaded from: classes6.dex */
public final class DataByteArrayInputStream extends InputStream implements DataInput {
    private byte[] buf;
    protected AbstractVarIntSupport helper;
    private int length;
    private int offset;
    private int pos;

    public DataByteArrayInputStream(byte[] bArr) {
        this.helper = new AbstractVarIntSupport() { // from class: net.aihelp.core.net.mqtt.hawtbuf.DataByteArrayInputStream.1
            @Override // net.aihelp.core.net.mqtt.hawtbuf.AbstractVarIntSupport
            protected byte readByte() throws IOException {
                return DataByteArrayInputStream.this.readByte();
            }

            @Override // net.aihelp.core.net.mqtt.hawtbuf.AbstractVarIntSupport
            protected void writeByte(int i) throws IOException {
                throw new UnsupportedOperationException();
            }
        };
        restart(bArr);
    }

    public DataByteArrayInputStream(Buffer buffer) {
        this.helper = new AbstractVarIntSupport() { // from class: net.aihelp.core.net.mqtt.hawtbuf.DataByteArrayInputStream.1
            @Override // net.aihelp.core.net.mqtt.hawtbuf.AbstractVarIntSupport
            protected byte readByte() throws IOException {
                return DataByteArrayInputStream.this.readByte();
            }

            @Override // net.aihelp.core.net.mqtt.hawtbuf.AbstractVarIntSupport
            protected void writeByte(int i) throws IOException {
                throw new UnsupportedOperationException();
            }
        };
        restart(buffer);
    }

    public void restart(Buffer buffer) {
        this.buf = buffer.getData();
        int offset = buffer.getOffset();
        this.offset = offset;
        this.pos = offset;
        this.length = buffer.getLength();
    }

    public void restart(int i) {
        byte[] bArr = this.buf;
        if (bArr == null || bArr.length < i) {
            this.buf = new byte[i];
        }
        restart(this.buf);
        this.length = i;
    }

    public DataByteArrayInputStream() {
        this(new byte[0]);
    }

    public int size() {
        return this.pos - this.offset;
    }

    public byte[] getRawData() {
        return this.buf;
    }

    public Buffer readBuffer(int i) {
        int i2 = this.offset;
        int i3 = this.length;
        int i4 = i2 + i3;
        int i5 = this.pos;
        if (i5 > i4) {
            return null;
        }
        if (i5 + i > i4) {
            i = i3 - i5;
        }
        Buffer buffer = new Buffer(this.buf, i5, i);
        this.pos += i;
        return buffer;
    }

    public void restart(byte[] bArr) {
        this.buf = bArr;
        this.pos = 0;
        this.length = bArr.length;
    }

    public void restart() {
        this.pos = 0;
        this.length = this.buf.length;
    }

    @Override // java.io.InputStream
    public int read() {
        int i = this.pos;
        if (i >= this.offset + this.length) {
            return -1;
        }
        byte[] bArr = this.buf;
        this.pos = i + 1;
        return bArr[i] & 255;
    }

    @Override // java.io.InputStream
    public int read(byte[] bArr, int i, int i2) {
        bArr.getClass();
        int i3 = this.offset;
        int i4 = this.length;
        int i5 = i3 + i4;
        int i6 = this.pos;
        if (i6 >= i5) {
            return -1;
        }
        if (i6 + i2 > i5) {
            i2 = i4 - i6;
        }
        if (i2 <= 0) {
            return 0;
        }
        System.arraycopy(this.buf, i6, bArr, i, i2);
        this.pos += i2;
        return i2;
    }

    @Override // java.io.InputStream
    public int available() {
        return (this.offset + this.length) - this.pos;
    }

    @Override // java.io.DataInput
    public void readFully(byte[] bArr) {
        read(bArr, 0, bArr.length);
    }

    @Override // java.io.DataInput
    public void readFully(byte[] bArr, int i, int i2) {
        read(bArr, i, i2);
    }

    public int skip(int i) {
        return skipBytes(i);
    }

    @Override // java.io.DataInput
    public int skipBytes(int i) {
        int i2 = this.offset + this.length;
        int i3 = this.pos;
        if (i3 + i > i2) {
            i = i2 - i3;
        }
        if (i < 0) {
            return 0;
        }
        this.pos = i3 + i;
        return i;
    }

    @Override // java.io.DataInput
    public boolean readBoolean() {
        return read() != 0;
    }

    @Override // java.io.DataInput
    public byte readByte() {
        return (byte) read();
    }

    @Override // java.io.DataInput
    public int readUnsignedByte() {
        return read();
    }

    @Override // java.io.DataInput
    public short readShort() {
        return (short) ((read() << 8) + read());
    }

    @Override // java.io.DataInput
    public int readUnsignedShort() {
        return (read() << 8) + read();
    }

    @Override // java.io.DataInput
    public char readChar() {
        return (char) ((read() << 8) + read());
    }

    @Override // java.io.DataInput
    public int readInt() {
        return (read() << 24) + (read() << 16) + (read() << 8) + read();
    }

    @Override // java.io.DataInput
    public long readLong() {
        byte[] bArr = this.buf;
        int i = this.pos;
        int i2 = i + 1;
        this.pos = i2;
        long j = ((long) bArr[i]) << 56;
        int i3 = i + 2;
        this.pos = i3;
        long j2 = j + (((long) (bArr[i2] & 255)) << 48);
        int i4 = i + 3;
        this.pos = i4;
        long j3 = j2 + (((long) (bArr[i3] & 255)) << 40);
        int i5 = i + 4;
        this.pos = i5;
        long j4 = j3 + (((long) (bArr[i4] & 255)) << 32);
        int i6 = i + 5;
        this.pos = i6;
        long j5 = j4 + (((long) (bArr[i5] & 255)) << 24);
        int i7 = i + 6;
        this.pos = i7;
        long j6 = j5 + ((long) ((bArr[i6] & 255) << 16));
        int i8 = i + 7;
        this.pos = i8;
        long j7 = j6 + ((long) ((bArr[i7] & 255) << 8));
        this.pos = i + 8;
        return j7 + ((long) (bArr[i8] & 255));
    }

    @Override // java.io.DataInput
    public float readFloat() throws IOException {
        return Float.intBitsToFloat(readInt());
    }

    @Override // java.io.DataInput
    public double readDouble() throws IOException {
        return Double.longBitsToDouble(readLong());
    }

    @Override // java.io.DataInput
    public String readLine() {
        int i;
        int i2 = this.pos;
        while (true) {
            if (this.pos >= this.offset + this.length || (i = read()) == 10) {
                break;
            }
            if (i == 13) {
                int i3 = read();
                if (i3 != 10 && i3 != -1) {
                    this.pos--;
                }
            }
        }
        return new String(this.buf, i2, this.pos);
    }

    /* JADX WARN: Code restructure failed: missing block: B:23:0x006b, code lost:
    
        throw new java.io.UTFDataFormatException("bad string");
     */
    @Override // java.io.DataInput
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public java.lang.String readUTF() throws java.io.IOException {
        /*
            Method dump skipped, instruction units count: 206
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: net.aihelp.core.net.mqtt.hawtbuf.DataByteArrayInputStream.readUTF():java.lang.String");
    }

    public int getPos() {
        return this.pos;
    }

    public void setPos(int i) {
        this.pos = i;
    }

    public int getLength() {
        return this.length;
    }

    public void setLength(int i) {
        this.length = i;
    }

    public int readVarInt() throws IOException {
        return this.helper.readVarInt();
    }

    public long readVarLong() throws IOException {
        return this.helper.readVarLong();
    }

    public int readVarSignedInt() throws IOException {
        return this.helper.readVarSignedInt();
    }

    public long readVarSignedLong() throws IOException {
        return this.helper.readVarSignedLong();
    }
}
