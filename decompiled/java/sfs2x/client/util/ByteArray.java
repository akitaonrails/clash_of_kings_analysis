package sfs2x.client.util;

import com.smartfoxserver.v2.entities.data.SFSDataType;
import com.smartfoxserver.v2.exceptions.SFSException;
import com.twitter.sdk.android.core.internal.network.UrlUtils;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.DataInputStream;
import java.io.DataOutputStream;
import java.io.IOException;
import java.io.UnsupportedEncodingException;
import java.nio.ByteBuffer;

/* JADX INFO: loaded from: classes7.dex */
public class ByteArray {
    private byte[] buffer;
    private boolean compressed;
    private int position;

    public byte[] reverseOrder(byte[] bArr) {
        return bArr;
    }

    public byte[] getBytes() {
        return this.buffer;
    }

    public void setBuffer(byte[] bArr) {
        this.buffer = bArr;
        this.compressed = false;
    }

    public int getLength() {
        return this.buffer.length;
    }

    public int getPosition() {
        return this.position;
    }

    public void setPosition(int i) {
        this.position = i;
    }

    public int getBytesAvailable() {
        byte[] bArr = this.buffer;
        int length = bArr.length - this.position;
        if (length > bArr.length || length < 0) {
            return 0;
        }
        return length;
    }

    public boolean isCompressed() {
        return this.compressed;
    }

    public void setCompressed(boolean z) {
        this.compressed = z;
    }

    public ByteArray() {
        this.position = 0;
        this.compressed = false;
        this.buffer = new byte[0];
    }

    public ByteArray(byte[] bArr) {
        this.position = 0;
        this.compressed = false;
        this.buffer = bArr;
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:28:0x0051  */
    /* JADX WARN: Removed duplicated region for block: B:30:0x0057  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void compress() throws com.smartfoxserver.v2.exceptions.SFSException {
        /*
            r7 = this;
            boolean r0 = r7.compressed
            if (r0 != 0) goto L69
            r0 = 0
            java.io.ByteArrayOutputStream r1 = new java.io.ByteArrayOutputStream     // Catch: java.lang.Throwable -> L4d
            r1.<init>()     // Catch: java.lang.Throwable -> L4d
            java.util.zip.Deflater r2 = new java.util.zip.Deflater     // Catch: java.lang.Throwable -> L43
            r2.<init>()     // Catch: java.lang.Throwable -> L43
            r3 = 9
            r2.setLevel(r3)     // Catch: java.lang.Throwable -> L41
            byte[] r3 = r7.buffer     // Catch: java.lang.Throwable -> L41
            r2.setInput(r3)     // Catch: java.lang.Throwable -> L41
            r2.finish()     // Catch: java.lang.Throwable -> L41
            r3 = 1024(0x400, float:1.435E-42)
            byte[] r3 = new byte[r3]     // Catch: java.lang.Throwable -> L41
        L20:
            boolean r4 = r2.finished()     // Catch: java.lang.Throwable -> L41
            r5 = 0
            if (r4 == 0) goto L39
            byte[] r3 = r1.toByteArray()     // Catch: java.lang.Throwable -> L41
            r7.buffer = r3     // Catch: java.lang.Throwable -> L41
            r7.position = r5     // Catch: java.lang.Throwable -> L41
            r3 = 1
            r7.compressed = r3     // Catch: java.lang.Throwable -> L41
            r1.close()     // Catch: java.lang.Throwable -> L4b
            r2.end()
            return
        L39:
            int r4 = r2.deflate(r3)     // Catch: java.lang.Throwable -> L41
            r1.write(r3, r5, r4)     // Catch: java.lang.Throwable -> L41
            goto L20
        L41:
            r0 = move-exception
            goto L47
        L43:
            r2 = move-exception
            r6 = r2
            r2 = r0
            r0 = r6
        L47:
            r1.close()     // Catch: java.lang.Throwable -> L4b
            throw r0     // Catch: java.lang.Throwable -> L4b
        L4b:
            r1 = move-exception
            goto L4f
        L4d:
            r1 = move-exception
            r2 = r0
        L4f:
            if (r0 == 0) goto L57
            if (r0 == r1) goto L58
            r0.addSuppressed(r1)     // Catch: java.lang.Throwable -> L59 java.io.IOException -> L5b
            goto L58
        L57:
            r0 = r1
        L58:
            throw r0     // Catch: java.lang.Throwable -> L59 java.io.IOException -> L5b
        L59:
            r0 = move-exception
            goto L63
        L5b:
            com.smartfoxserver.v2.exceptions.SFSException r0 = new com.smartfoxserver.v2.exceptions.SFSException     // Catch: java.lang.Throwable -> L59
            java.lang.String r1 = "Error closing buffer during packet compression!"
            r0.<init>(r1)     // Catch: java.lang.Throwable -> L59
            throw r0     // Catch: java.lang.Throwable -> L59
        L63:
            if (r2 == 0) goto L68
            r2.end()
        L68:
            throw r0
        L69:
            com.smartfoxserver.v2.exceptions.SFSException r0 = new com.smartfoxserver.v2.exceptions.SFSException
            java.lang.String r1 = "Buffer is already compressed"
            r0.<init>(r1)
            throw r0
        */
        throw new UnsupportedOperationException("Method not decompiled: sfs2x.client.util.ByteArray.compress():void");
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Removed duplicated region for block: B:25:0x0044  */
    /* JADX WARN: Removed duplicated region for block: B:27:0x004a  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void uncompress() throws com.smartfoxserver.v2.exceptions.SFSException {
        /*
            r7 = this;
            r0 = 0
            java.io.ByteArrayOutputStream r1 = new java.io.ByteArrayOutputStream     // Catch: java.lang.Throwable -> L40
            r1.<init>()     // Catch: java.lang.Throwable -> L40
            java.util.zip.Inflater r2 = new java.util.zip.Inflater     // Catch: java.lang.Throwable -> L36
            r2.<init>()     // Catch: java.lang.Throwable -> L36
            byte[] r3 = r7.buffer     // Catch: java.lang.Throwable -> L34
            r2.setInput(r3)     // Catch: java.lang.Throwable -> L34
            r3 = 1024(0x400, float:1.435E-42)
            byte[] r3 = new byte[r3]     // Catch: java.lang.Throwable -> L34
        L14:
            boolean r4 = r2.finished()     // Catch: java.lang.Throwable -> L34
            r5 = 0
            if (r4 == 0) goto L2c
            byte[] r3 = r1.toByteArray()     // Catch: java.lang.Throwable -> L34
            r7.buffer = r3     // Catch: java.lang.Throwable -> L34
            r7.position = r5     // Catch: java.lang.Throwable -> L34
            r7.compressed = r5     // Catch: java.lang.Throwable -> L34
            r1.close()     // Catch: java.lang.Throwable -> L3e
            r2.end()
            return
        L2c:
            int r4 = r2.inflate(r3)     // Catch: java.lang.Throwable -> L34
            r1.write(r3, r5, r4)     // Catch: java.lang.Throwable -> L34
            goto L14
        L34:
            r0 = move-exception
            goto L3a
        L36:
            r2 = move-exception
            r6 = r2
            r2 = r0
            r0 = r6
        L3a:
            r1.close()     // Catch: java.lang.Throwable -> L3e
            throw r0     // Catch: java.lang.Throwable -> L3e
        L3e:
            r1 = move-exception
            goto L42
        L40:
            r1 = move-exception
            r2 = r0
        L42:
            if (r0 == 0) goto L4a
            if (r0 == r1) goto L4b
            r0.addSuppressed(r1)     // Catch: java.lang.Throwable -> L4c java.io.IOException -> L4e java.util.zip.DataFormatException -> L56
            goto L4b
        L4a:
            r0 = r1
        L4b:
            throw r0     // Catch: java.lang.Throwable -> L4c java.io.IOException -> L4e java.util.zip.DataFormatException -> L56
        L4c:
            r0 = move-exception
            goto L5e
        L4e:
            com.smartfoxserver.v2.exceptions.SFSException r0 = new com.smartfoxserver.v2.exceptions.SFSException     // Catch: java.lang.Throwable -> L4c
            java.lang.String r1 = "Error decompressing data"
            r0.<init>(r1)     // Catch: java.lang.Throwable -> L4c
            throw r0     // Catch: java.lang.Throwable -> L4c
        L56:
            com.smartfoxserver.v2.exceptions.SFSException r0 = new com.smartfoxserver.v2.exceptions.SFSException     // Catch: java.lang.Throwable -> L4c
            java.lang.String r1 = "Data format exception decompressing buffer"
            r0.<init>(r1)     // Catch: java.lang.Throwable -> L4c
            throw r0     // Catch: java.lang.Throwable -> L4c
        L5e:
            if (r2 == 0) goto L63
            r2.end()
        L63:
            throw r0
        */
        throw new UnsupportedOperationException("Method not decompiled: sfs2x.client.util.ByteArray.uncompress():void");
    }

    private void checkCompressedWrite() throws SFSException {
        if (this.compressed) {
            throw new SFSException("Only raw bytes can be written a compressed array. Call Uncompress first.");
        }
    }

    private void checkCompressedRead() throws SFSException {
        if (this.compressed) {
            throw new SFSException("Only raw bytes can be read from a compressed array.");
        }
    }

    public void writeByte(SFSDataType sFSDataType) {
        writeByte((byte) sFSDataType.getTypeID());
    }

    public void writeByte(byte b) {
        writeBytes(new byte[]{b});
    }

    public void writeBytes(byte[] bArr) {
        writeBytes(bArr, bArr.length);
    }

    public void writeBytes(byte[] bArr, int i) {
        ByteBuffer byteBufferAllocate = ByteBuffer.allocate(this.buffer.length + i);
        byteBufferAllocate.put(this.buffer);
        byte[] bArr2 = new byte[i];
        ByteBuffer.wrap(bArr).get(bArr2, 0, i);
        byteBufferAllocate.put(bArr2);
        this.buffer = byteBufferAllocate.array();
    }

    public void writeBool(boolean z) throws SFSException {
        checkCompressedWrite();
        try {
            ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
            new DataOutputStream(byteArrayOutputStream).writeByte(z ? 1 : 0);
            writeBytes(byteArrayOutputStream.toByteArray());
        } catch (IOException unused) {
            throw new SFSException("Error writing to data buffer");
        }
    }

    public void writeInt(int i) throws SFSException {
        checkCompressedWrite();
        try {
            ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
            new DataOutputStream(byteArrayOutputStream).writeInt(i);
            writeBytes(reverseOrder(byteArrayOutputStream.toByteArray()));
        } catch (IOException unused) {
            throw new SFSException("Error writing to data buffer");
        }
    }

    public void writeShort(short s) throws SFSException {
        checkCompressedWrite();
        try {
            ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
            new DataOutputStream(byteArrayOutputStream).writeShort(s);
            writeBytes(reverseOrder(byteArrayOutputStream.toByteArray()));
        } catch (IOException unused) {
            throw new SFSException("Error writing to data buffer");
        }
    }

    public void writeUShort(int i) throws SFSException {
        checkCompressedWrite();
        try {
            ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
            DataOutputStream dataOutputStream = new DataOutputStream(byteArrayOutputStream);
            dataOutputStream.writeByte((byte) ((65280 & i) >> 8));
            dataOutputStream.writeByte((byte) (i & 255));
            writeBytes(byteArrayOutputStream.toByteArray());
        } catch (IOException unused) {
            throw new SFSException("Error writing to data buffer");
        }
    }

    public void writeLong(long j) throws SFSException {
        checkCompressedWrite();
        try {
            ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
            new DataOutputStream(byteArrayOutputStream).writeLong(j);
            writeBytes(reverseOrder(byteArrayOutputStream.toByteArray()));
        } catch (IOException unused) {
            throw new SFSException("Error writing to data buffer");
        }
    }

    public void writeFloat(float f) throws SFSException {
        checkCompressedWrite();
        try {
            ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
            new DataOutputStream(byteArrayOutputStream).writeFloat(f);
            writeBytes(reverseOrder(byteArrayOutputStream.toByteArray()));
        } catch (IOException unused) {
            throw new SFSException("Error writing to data buffer");
        }
    }

    public void writeDouble(double d) throws SFSException {
        checkCompressedWrite();
        try {
            ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
            new DataOutputStream(byteArrayOutputStream).writeDouble(d);
            writeBytes(reverseOrder(byteArrayOutputStream.toByteArray()));
        } catch (IOException unused) {
            throw new SFSException("Error writing to data buffer");
        }
    }

    public void writeUTF(String str) throws SFSException {
        checkCompressedWrite();
        int i = 0;
        for (int i2 = 0; i2 < str.length(); i2++) {
            char cCharAt = str.charAt(i2);
            i = (cCharAt < 1 || cCharAt > 127) ? cCharAt > 2047 ? i + 3 : i + 2 : i + 1;
        }
        if (i > 32768) {
            throw new SFSException("String length cannot be greater then 32768 !");
        }
        try {
            writeShort((short) i);
            writeBytes(str.getBytes(UrlUtils.UTF8));
        } catch (UnsupportedEncodingException unused) {
            throw new SFSException("Error writing to data buffer");
        }
    }

    public byte readByte() throws SFSException {
        checkCompressedRead();
        byte[] bArr = this.buffer;
        int i = this.position;
        this.position = i + 1;
        return bArr[i];
    }

    public byte[] readBytes(int i) {
        byte[] bArr = new byte[i];
        ByteBuffer byteBufferWrap = ByteBuffer.wrap(this.buffer);
        byteBufferWrap.position(this.position);
        byteBufferWrap.get(bArr);
        this.position += i;
        return bArr;
    }

    public boolean readBool() throws SFSException {
        checkCompressedRead();
        byte[] bArr = this.buffer;
        int i = this.position;
        this.position = i + 1;
        return bArr[i] == 1;
    }

    public int readInt() throws SFSException {
        checkCompressedRead();
        try {
            return new DataInputStream(new ByteArrayInputStream(reverseOrder(readBytes(4)))).readInt();
        } catch (IOException unused) {
            throw new SFSException("Error reading from data buffer");
        }
    }

    public short readShort() throws SFSException {
        checkCompressedRead();
        try {
            return new DataInputStream(new ByteArrayInputStream(reverseOrder(readBytes(2)))).readShort();
        } catch (IOException unused) {
            throw new SFSException("Error reading from data buffer");
        }
    }

    public int readUShort() throws SFSException {
        checkCompressedRead();
        byte[] bArrReverseOrder = reverseOrder(readBytes(2));
        int iIntValue = new Integer(bArrReverseOrder[0]).intValue();
        if (iIntValue < 0) {
            byte b = bArrReverseOrder[0];
            iIntValue = (b & 127) + (b & 128);
        }
        int iIntValue2 = new Integer(bArrReverseOrder[1]).intValue();
        if (iIntValue2 < 0) {
            byte b2 = bArrReverseOrder[1];
            iIntValue2 = (b2 & 128) + (b2 & 127);
        }
        return (iIntValue * 256) + iIntValue2;
    }

    public long readLong() throws SFSException {
        checkCompressedRead();
        try {
            return new DataInputStream(new ByteArrayInputStream(reverseOrder(readBytes(8)))).readLong();
        } catch (IOException unused) {
            throw new SFSException("Error reading from data buffer");
        }
    }

    public float readFloat() throws SFSException {
        checkCompressedRead();
        try {
            return new DataInputStream(new ByteArrayInputStream(reverseOrder(readBytes(4)))).readFloat();
        } catch (IOException unused) {
            throw new SFSException("Error reading from data buffer");
        }
    }

    public double readDouble() throws SFSException {
        checkCompressedRead();
        try {
            return new DataInputStream(new ByteArrayInputStream(reverseOrder(readBytes(8)))).readDouble();
        } catch (IOException unused) {
            throw new SFSException("Error reading from data buffer");
        }
    }

    public String readUTF() throws SFSException {
        try {
            checkCompressedRead();
            return new String(readBytes(readShort()), "UTF-8");
        } catch (UnsupportedEncodingException unused) {
            throw new SFSException("Error reading from data buffer");
        }
    }
}
