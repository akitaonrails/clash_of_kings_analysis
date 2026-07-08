package com.ksyun.ks3.model.transfer;

import java.io.IOException;
import java.io.InputStream;

/* JADX INFO: loaded from: classes5.dex */
public class RepeatableInputStream extends InputStream {
    private byte[] buffer;
    private int bufferOffset;
    private int bufferSize;
    private long bytesReadPastMark;
    private boolean hasWarnedBufferOverflow;
    private InputStream is;

    @Override // java.io.InputStream
    public boolean markSupported() {
        return true;
    }

    public RepeatableInputStream(InputStream inputStream, int i) {
        if (inputStream == null) {
            throw new IllegalArgumentException("InputStream cannot be null");
        }
        this.is = inputStream;
        this.bufferSize = i;
        this.buffer = new byte[i];
    }

    @Override // java.io.InputStream
    public void reset() throws IOException {
        if (this.bytesReadPastMark <= this.bufferSize) {
            this.bufferOffset = 0;
            return;
        }
        throw new IOException("Input stream cannot be reset as " + this.bytesReadPastMark + " bytes have been written, exceeding the available buffer size of " + this.bufferSize);
    }

    @Override // java.io.InputStream
    public synchronized void mark(int i) {
        byte[] bArr;
        long j = this.bytesReadPastMark;
        int i2 = this.bufferSize;
        if (j <= i2 && (bArr = this.buffer) != null) {
            byte[] bArr2 = new byte[i2];
            int i3 = this.bufferOffset;
            System.arraycopy(bArr, i3, bArr2, 0, (int) (j - ((long) i3)));
            this.buffer = bArr2;
            this.bytesReadPastMark -= (long) this.bufferOffset;
            this.bufferOffset = 0;
        } else {
            this.bufferOffset = 0;
            this.bytesReadPastMark = 0L;
            this.buffer = new byte[i2];
        }
    }

    @Override // java.io.InputStream
    public int available() throws IOException {
        return this.is.available();
    }

    @Override // java.io.InputStream, java.io.Closeable, java.lang.AutoCloseable
    public void close() throws IOException {
        this.is.close();
    }

    @Override // java.io.InputStream
    public int read(byte[] bArr, int i, int i2) throws IOException {
        byte[] bArr2;
        int i3 = this.bufferOffset;
        long j = i3;
        long j2 = this.bytesReadPastMark;
        if (j < j2 && (bArr2 = this.buffer) != null) {
            if (i3 + i2 > j2) {
                i2 = ((int) j2) - i3;
            }
            System.arraycopy(bArr2, i3, bArr, i, i2);
            this.bufferOffset += i2;
            return i2;
        }
        int i4 = this.is.read(bArr, i, i2);
        if (i4 <= 0) {
            return i4;
        }
        long j3 = this.bytesReadPastMark;
        long j4 = i4;
        if (j3 + j4 <= this.bufferSize) {
            System.arraycopy(bArr, i, this.buffer, (int) j3, i4);
            this.bufferOffset += i4;
        } else {
            if (!this.hasWarnedBufferOverflow) {
                this.hasWarnedBufferOverflow = true;
            }
            this.buffer = null;
        }
        this.bytesReadPastMark += j4;
        return i4;
    }

    @Override // java.io.InputStream
    public int read() throws IOException {
        byte[] bArr = new byte[1];
        int i = read(bArr);
        return i != -1 ? bArr[0] & 255 : i;
    }
}
