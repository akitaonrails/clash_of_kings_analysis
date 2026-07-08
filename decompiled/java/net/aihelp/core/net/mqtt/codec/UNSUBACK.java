package net.aihelp.core.net.mqtt.codec;

import java.net.ProtocolException;
import net.aihelp.core.net.mqtt.codec.MessageSupport;

/* JADX INFO: loaded from: classes6.dex */
public class UNSUBACK extends MessageSupport.AckBase implements MessageSupport.Message {
    public static final byte TYPE = 11;

    @Override // net.aihelp.core.net.mqtt.codec.MessageSupport.AckBase, net.aihelp.core.net.mqtt.codec.MessageSupport.Message
    public byte messageType() {
        return (byte) 11;
    }

    @Override // net.aihelp.core.net.mqtt.codec.MessageSupport.Message
    /* JADX INFO: renamed from: decode */
    public UNSUBACK mo2333decode(MQTTFrame mQTTFrame) throws ProtocolException {
        return (UNSUBACK) super.mo2333decode(mQTTFrame);
    }

    @Override // net.aihelp.core.net.mqtt.codec.MessageSupport.AckBase
    public UNSUBACK messageId(short s) {
        return (UNSUBACK) super.messageId(s);
    }
}
