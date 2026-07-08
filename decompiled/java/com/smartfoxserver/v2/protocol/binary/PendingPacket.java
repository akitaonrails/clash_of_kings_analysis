package com.smartfoxserver.v2.protocol.binary;

/* JADX INFO: loaded from: classes5.dex */
public class PendingPacket {
    private Object buffer;
    private PacketHeader header;

    public PendingPacket(PacketHeader packetHeader) {
        this.header = packetHeader;
    }

    public PacketHeader getHeader() {
        return this.header;
    }

    public Object getBuffer() {
        return this.buffer;
    }

    public void setBuffer(Object obj) {
        this.buffer = obj;
    }

    public String toString() {
        return String.valueOf(this.header.toString()) + this.buffer.toString();
    }
}
