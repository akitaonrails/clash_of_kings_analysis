package net.aihelp.core.net.mqtt.codec;

import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;
import java.io.IOException;
import java.net.ProtocolException;
import java.util.Arrays;
import net.aihelp.core.net.mqtt.codec.MessageSupport;
import net.aihelp.core.net.mqtt.hawtbuf.DataByteArrayInputStream;
import net.aihelp.core.net.mqtt.hawtbuf.DataByteArrayOutputStream;

/* JADX INFO: loaded from: classes6.dex */
public class SUBACK implements MessageSupport.Message {
    public static final byte[] NO_GRANTED_QOS = new byte[0];
    public static final byte TYPE = 9;
    private byte[] grantedQos = NO_GRANTED_QOS;
    private short messageId;

    @Override // net.aihelp.core.net.mqtt.codec.MessageSupport.Message
    public byte messageType() {
        return (byte) 9;
    }

    @Override // net.aihelp.core.net.mqtt.codec.MessageSupport.Message
    /* JADX INFO: renamed from: decode */
    public SUBACK mo2333decode(MQTTFrame mQTTFrame) throws ProtocolException {
        DataByteArrayInputStream dataByteArrayInputStream = new DataByteArrayInputStream(mQTTFrame.buffers[0]);
        this.messageId = dataByteArrayInputStream.readShort();
        this.grantedQos = dataByteArrayInputStream.readBuffer(dataByteArrayInputStream.available()).toByteArray();
        return this;
    }

    @Override // net.aihelp.core.net.mqtt.codec.MessageSupport.Message
    public MQTTFrame encode() {
        try {
            DataByteArrayOutputStream dataByteArrayOutputStream = new DataByteArrayOutputStream(this.grantedQos.length + 2);
            dataByteArrayOutputStream.writeShort(this.messageId);
            dataByteArrayOutputStream.write(this.grantedQos);
            MQTTFrame mQTTFrame = new MQTTFrame();
            mQTTFrame.commandType(9);
            return mQTTFrame.buffer(dataByteArrayOutputStream.toBuffer());
        } catch (IOException unused) {
            throw new RuntimeException("The impossible happened");
        }
    }

    public byte[] grantedQos() {
        return this.grantedQos;
    }

    public SUBACK grantedQos(byte[] bArr) {
        this.grantedQos = bArr;
        return this;
    }

    public short messageId() {
        return this.messageId;
    }

    public SUBACK messageId(short s) {
        this.messageId = s;
        return this;
    }

    public String toString() {
        return "SUBACK{grantedQos=" + Arrays.toString(this.grantedQos) + ", messageId=" + ((int) this.messageId) + DefaultObjectDumpFormatter.TOKEN_INDENT_CLOSE;
    }
}
