package net.aihelp.core.net.mqtt.hawtbuf.codec;

import java.io.DataInput;
import java.io.DataOutput;
import java.io.IOException;

/* JADX INFO: loaded from: classes6.dex */
public class StringCodec implements Codec<String> {
    public static final StringCodec INSTANCE = new StringCodec();

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public String deepCopy(String str) {
        return str;
    }

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public int getFixedSize() {
        return -1;
    }

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public boolean isDeepCopySupported() {
        return true;
    }

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public boolean isEstimatedSizeSupported() {
        return true;
    }

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public void encode(String str, DataOutput dataOutput) throws IOException {
        dataOutput.writeUTF(str);
    }

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public String decode(DataInput dataInput) throws IOException {
        return dataInput.readUTF();
    }

    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.Codec
    public int estimatedSize(String str) {
        return str.length() + 2;
    }
}
