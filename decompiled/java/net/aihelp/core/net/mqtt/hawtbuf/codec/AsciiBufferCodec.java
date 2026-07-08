package net.aihelp.core.net.mqtt.hawtbuf.codec;

import net.aihelp.core.net.mqtt.hawtbuf.AsciiBuffer;

/* JADX INFO: loaded from: classes6.dex */
public class AsciiBufferCodec extends AbstractBufferCodec<AsciiBuffer> {
    public static final AsciiBufferCodec INSTANCE = new AsciiBufferCodec();

    /* JADX INFO: Access modifiers changed from: protected */
    @Override // net.aihelp.core.net.mqtt.hawtbuf.codec.AbstractBufferCodec
    public AsciiBuffer createBuffer(byte[] bArr) {
        return new AsciiBuffer(bArr);
    }
}
