package com.smartfoxserver.v2.protocol.binary;

/* JADX INFO: loaded from: classes5.dex */
public class ProcessedPacket {
    private byte[] data;
    private PacketReadState state;

    public ProcessedPacket(PacketReadState packetReadState, byte[] bArr) {
        this.state = packetReadState;
        this.data = bArr;
    }

    public byte[] getData() {
        return this.data;
    }

    public PacketReadState getState() {
        return this.state;
    }
}
