package net.aihelp.core.net.mqtt.tansport;

/* JADX INFO: loaded from: classes6.dex */
public interface WrappingProtocolCodec extends ProtocolCodec {
    ProtocolCodec getNext();

    void setNext(ProtocolCodec protocolCodec);
}
