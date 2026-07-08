package net.aihelp.core.net.mqtt.hawtbuf.codec;

import java.io.DataInput;
import java.io.DataOutput;
import java.io.IOException;
import net.aihelp.core.net.mqtt.hawtbuf.Buffer;

/* JADX INFO: loaded from: classes6.dex */
public class FixedBufferCodec implements Codec<Buffer> {
    private final int size;

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public boolean isDeepCopySupported() {
        return true;
    }

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public boolean isEstimatedSizeSupported() {
        return true;
    }

    public FixedBufferCodec(int i) {
        this.size = i;
    }

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public void encode(Buffer buffer, DataOutput dataOutput) throws IOException {
        dataOutput.write(buffer.data, buffer.offset, this.size);
    }

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public Buffer decode(DataInput dataInput) throws IOException {
        byte[] bArr = new byte[this.size];
        dataInput.readFully(bArr);
        return new Buffer(bArr);
    }

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public int getFixedSize() {
        return this.size;
    }

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public Buffer deepCopy(Buffer buffer) {
        return buffer.deepCopy();
    }

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public int estimatedSize(Buffer buffer) {
        return this.size;
    }
}
