package net.aihelp.core.net.mqtt.hawtbuf;

import java.io.IOException;
import java.io.InputStream;

/* JADX INFO: loaded from: classes6.dex */
public final class BufferInputStream extends InputStream {
    byte[] buffer;
    int limit;
    int mark;
    int pos;

    @Override // java.io.InputStream
    public boolean markSupported() {
        return true;
    }

    public BufferInputStream(byte[] bArr) {
        this(bArr, 0, bArr.length);
    }

    public BufferInputStream(Buffer buffer) {
        this(buffer.getData(), buffer.getOffset(), buffer.getLength());
    }

    public BufferInputStream(byte[] bArr, int i, int i2) {
        this.buffer = bArr;
        this.mark = i;
        this.pos = i;
        this.limit = i + i2;
    }

    @Override // java.io.InputStream
    public int read() throws IOException {
        int i = this.pos;
        if (i >= this.limit) {
            return -1;
        }
        byte[] bArr = this.buffer;
        this.pos = i + 1;
        return bArr[i] & 255;
    }

    @Override // java.io.InputStream
    public int read(byte[] bArr) throws IOException {
        return read(bArr, 0, bArr.length);
    }

    @Override // java.io.InputStream
    public int read(byte[] bArr, int i, int i2) {
        int i3 = this.pos;
        int i4 = this.limit;
        if (i3 >= i4) {
            return -1;
        }
        int iMin = Math.min(i2, i4 - i3);
        System.arraycopy(this.buffer, this.pos, bArr, i, iMin);
        this.pos += iMin;
        return iMin;
    }

    public Buffer readBuffer(int i) {
        int i2 = this.pos;
        int i3 = this.limit;
        if (i2 >= i3) {
            return null;
        }
        int iMin = Math.min(i, i3 - i2);
        Buffer buffer = new Buffer(this.buffer, this.pos, iMin);
        this.pos += iMin;
        return buffer;
    }

    @Override // java.io.InputStream
    public long skip(long j) throws IOException {
        if (this.pos >= this.limit) {
            return -1L;
        }
        long jMin = Math.min(j, r1 - r0);
        if (jMin > 0) {
            this.pos = (int) (((long) this.pos) + jMin);
        }
        return jMin;
    }

    @Override // java.io.InputStream
    public int available() {
        return this.limit - this.pos;
    }

    @Override // java.io.InputStream
    public void mark(int i) {
        this.mark = this.pos;
    }

    @Override // java.io.InputStream
    public void reset() {
        this.pos = this.mark;
    }
}
