package sfs2x.client.bitswarm;

import com.smartfoxserver.v2.protocol.binary.PacketHeader;
import sfs2x.client.util.ByteArray;

/* JADX INFO: loaded from: classes7.dex */
public class PendingPacket {
    private ByteArray buffer;
    private PacketHeader header;

    public PendingPacket(PacketHeader packetHeader) {
        this.header = packetHeader;
        ByteArray byteArray = new ByteArray();
        this.buffer = byteArray;
        byteArray.setCompressed(packetHeader.isCompressed());
    }

    public PacketHeader getHeader() {
        return this.header;
    }

    public ByteArray getBuffer() {
        return this.buffer;
    }

    public void setBuffer(ByteArray byteArray) {
        this.buffer = byteArray;
    }
}
