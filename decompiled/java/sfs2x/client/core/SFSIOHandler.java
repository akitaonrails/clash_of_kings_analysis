package sfs2x.client.core;

import com.google.common.base.Ascii;
import com.google.common.primitives.SignedBytes;
import com.smartfoxserver.bitswarm.util.ByteUtils;
import com.smartfoxserver.v2.exceptions.SFSCodecException;
import com.smartfoxserver.v2.exceptions.SFSException;
import com.smartfoxserver.v2.protocol.binary.PacketHeader;
import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;
import java.nio.ByteBuffer;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import sfs2x.client.bitswarm.BitSwarmClient;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.bitswarm.IOHandler;
import sfs2x.client.bitswarm.IProtocolCodec;
import sfs2x.client.bitswarm.PendingPacket;
import sfs2x.client.util.ByteArray;
import sfs2x.fsm.FiniteStateMachine;

/* JADX INFO: loaded from: classes7.dex */
public class SFSIOHandler implements IOHandler {
    public static final int INT_BYTE_SIZE = 4;
    public static final int SHORT_BYTE_SIZE = 2;
    private BitSwarmClient bitSwarm;
    private FiniteStateMachine fsm;
    private boolean isDebugMode;
    IPacketEncrypter packetEncrypter;
    private PendingPacket pendingPacket;
    private IProtocolCodec protocolCodec;
    private final ByteArray EMPTY_BUFFER = new ByteArray();
    private int skipBytes = 0;
    private Logger log = LoggerFactory.getLogger(getClass());

    @Override // sfs2x.client.bitswarm.IOHandler
    public final IProtocolCodec getCodec() {
        return this.protocolCodec;
    }

    private int getReadState() {
        return this.fsm.getCurrentState();
    }

    public SFSIOHandler(BitSwarmClient bitSwarmClient) {
        this.isDebugMode = false;
        this.bitSwarm = bitSwarmClient;
        this.protocolCodec = new SFSProtocolCodec(this, bitSwarmClient);
        this.packetEncrypter = new DefaultPacketEncrypter(bitSwarmClient);
        InitStates();
        this.isDebugMode = bitSwarmClient.getSfs().isDebug();
    }

    private void InitStates() {
        FiniteStateMachine finiteStateMachine = new FiniteStateMachine();
        this.fsm = finiteStateMachine;
        finiteStateMachine.addState(4);
        this.fsm.addState(3);
        this.fsm.addState(1);
        this.fsm.addState(2);
        this.fsm.addState(0);
        this.fsm.addStateTransition(0, 1, 0);
        this.fsm.addStateTransition(1, 3, 1);
        this.fsm.addStateTransition(1, 2, 2);
        this.fsm.addStateTransition(2, 3, 3);
        this.fsm.addStateTransition(3, 0, 4);
        this.fsm.addStateTransition(3, 4, 5);
        this.fsm.addStateTransition(4, 0, 6);
        this.fsm.setCurrentState(0);
    }

    @Override // sfs2x.client.bitswarm.IOHandler
    public void onDataRead(ByteArray byteArray) throws SFSException {
        if (byteArray.getLength() == 0) {
            throw new SFSException("Unexpected empty packet data: no readable bytes available!");
        }
        if (this.bitSwarm != null && this.isDebugMode) {
            if (byteArray.getLength() > 1024) {
                this.log.info("Data Read: Size > 1024, dump omitted");
            } else {
                this.log.info("Data Read: " + ByteUtils.fullHexDump(byteArray.getBytes()));
            }
        }
        byteArray.setPosition(0);
        while (byteArray.getLength() > 0) {
            if (getReadState() == 0) {
                byteArray = handleNewPacket(byteArray);
            } else if (getReadState() == 1) {
                byteArray = handleDataSize(byteArray);
            } else if (getReadState() == 2) {
                byteArray = handleDataSizeFragment(byteArray);
            } else if (getReadState() == 3) {
                byteArray = handlePacketData(byteArray);
            } else if (getReadState() == 4) {
                byteArray = handleInvalidData(byteArray);
            }
        }
    }

    private ByteArray handleNewPacket(ByteArray byteArray) throws SFSException {
        if (this.isDebugMode) {
            this.log.info("Handling New Packet of size " + byteArray.getLength());
        }
        byte b = byteArray.readByte();
        if ((~(b & 128)) > 0) {
            throw new SFSException("Unexpected header byte: " + ((int) b) + "\n" + DefaultObjectDumpFormatter.prettyPrintByteArray(byteArray.getBytes()));
        }
        this.pendingPacket = new PendingPacket(createPacketHeader(b));
        this.fsm.applyTransition(0);
        return resizeByteArray(byteArray, 1, byteArray.getLength() - 1);
    }

    private ByteArray handleDataSize(ByteArray byteArray) throws SFSException {
        int uShort;
        int i;
        if (this.isDebugMode && this.log.isDebugEnabled()) {
            Logger logger = this.log;
            StringBuilder sb = new StringBuilder("Handling Header Size. Length: ");
            sb.append(byteArray.getLength());
            sb.append(" (");
            sb.append(this.pendingPacket.getHeader().isBigSized() ? "big" : "small");
            sb.append(")");
            logger.debug(sb.toString());
        }
        if (this.pendingPacket.getHeader().isBigSized()) {
            i = 4;
            uShort = byteArray.getLength() >= 4 ? byteArray.readInt() : -1;
        } else {
            uShort = byteArray.getLength() >= 2 ? byteArray.readUShort() : -1;
            i = 2;
        }
        if (this.isDebugMode && this.log.isDebugEnabled()) {
            this.log.debug("Data size is " + uShort);
        }
        if (uShort != -1) {
            this.pendingPacket.getHeader().setExpectedLen(uShort);
            ByteArray byteArrayResizeByteArray = resizeByteArray(byteArray, i, byteArray.getLength() - i);
            this.fsm.applyTransition(1);
            return byteArrayResizeByteArray;
        }
        this.fsm.applyTransition(2);
        writeBytes(this.pendingPacket, byteArray);
        return this.EMPTY_BUFFER;
    }

    private ByteArray handleDataSizeFragment(ByteArray byteArray) throws SFSException {
        if (this.isDebugMode && this.log.isDebugEnabled()) {
            this.log.debug("Handling Size fragment. Data: " + byteArray.getLength());
        }
        int length = this.pendingPacket.getHeader().isBigSized() ? 4 - this.pendingPacket.getBuffer().getLength() : 2 - this.pendingPacket.getBuffer().getLength();
        if (byteArray.getLength() >= length) {
            writeBytes(this.pendingPacket, byteArray, length);
            int i = this.pendingPacket.getHeader().isBigSized() ? 4 : 2;
            ByteArray byteArray2 = new ByteArray();
            byteArray2.writeBytes(this.pendingPacket.getBuffer().getBytes(), i);
            byteArray2.setPosition(0);
            int i2 = this.pendingPacket.getHeader().isBigSized() ? byteArray2.readInt() : byteArray2.readShort();
            if (this.isDebugMode && this.log.isDebugEnabled()) {
                this.log.debug("DataSize is ready: " + i2 + " bytes");
            }
            this.pendingPacket.getHeader().setExpectedLen(i2);
            this.pendingPacket.setBuffer(new ByteArray());
            this.fsm.applyTransition(3);
            if (byteArray.getLength() > length) {
                return resizeByteArray(byteArray, length, byteArray.getLength() - length);
            }
            return this.EMPTY_BUFFER;
        }
        writeBytes(this.pendingPacket, byteArray);
        return this.EMPTY_BUFFER;
    }

    private ByteArray handlePacketData(ByteArray byteArray) throws SFSException {
        int expectedLen = this.pendingPacket.getHeader().getExpectedLen() - this.pendingPacket.getBuffer().getLength();
        boolean z = byteArray.getLength() > expectedLen;
        ByteArray byteArray2 = new ByteArray(byteArray.getBytes());
        try {
            if (this.isDebugMode) {
                this.log.info("Handling Data: " + byteArray.getLength() + ", previous state: " + this.pendingPacket.getBuffer().getLength() + "/" + this.pendingPacket.getHeader().getExpectedLen());
            }
            if (byteArray.getLength() >= expectedLen) {
                writeBytes(this.pendingPacket, byteArray, expectedLen);
                if (this.isDebugMode) {
                    this.log.info("<<< Packet Complete >>>");
                }
                if (this.pendingPacket.getHeader().isEncrypted()) {
                    try {
                        this.pendingPacket.getBuffer().setBuffer(this.packetEncrypter.decrypt(this.pendingPacket.getBuffer().getBytes()));
                    } catch (Exception e) {
                        throw new SFSException(e);
                    }
                }
                if (this.pendingPacket.getHeader().isCompressed()) {
                    uncompress(this.pendingPacket);
                }
                this.protocolCodec.onPacketRead(this.pendingPacket.getBuffer());
                this.fsm.applyTransition(4);
            } else {
                writeBytes(this.pendingPacket, byteArray);
            }
            if (z) {
                return resizeByteArray(byteArray, expectedLen, byteArray.getLength() - expectedLen);
            }
            return this.EMPTY_BUFFER;
        } catch (RuntimeException e2) {
            this.log.error("Error handling data: " + e2.getMessage(), (Throwable) e2);
            this.skipBytes = expectedLen;
            this.fsm.applyTransition(5);
            return byteArray2;
        }
    }

    private ByteArray handleInvalidData(ByteArray byteArray) {
        if (this.skipBytes == 0) {
            this.fsm.applyTransition(6);
            return byteArray;
        }
        int iMin = Math.min(byteArray.getLength(), this.skipBytes);
        ByteArray byteArrayResizeByteArray = resizeByteArray(byteArray, iMin, byteArray.getLength() - iMin);
        this.skipBytes -= iMin;
        return byteArrayResizeByteArray;
    }

    private ByteArray resizeByteArray(ByteArray byteArray, int i, int i2) {
        ByteBuffer byteBufferAllocate = ByteBuffer.allocate(i2);
        byteBufferAllocate.put(byteArray.getBytes(), i, i2);
        return new ByteArray(byteBufferAllocate.array());
    }

    @Override // sfs2x.client.bitswarm.IOHandler
    public void onDataWrite(IMessage iMessage) throws SFSException {
        boolean z;
        boolean z2;
        ByteArray byteArray = new ByteArray();
        ByteArray byteArray2 = new ByteArray(iMessage.getContent().toBinary());
        if (byteArray2.getLength() > this.bitSwarm.getCompressionThreshold()) {
            byteArray2.compress();
            z = true;
        } else {
            z = false;
        }
        if (byteArray2.getLength() > this.bitSwarm.getMaxMessageSize()) {
            throw new SFSCodecException("Message size is too big: " + byteArray2.getLength() + ", the server limit is: " + this.bitSwarm.getMaxMessageSize());
        }
        if (this.bitSwarm.getCryptoKey() == null || this.bitSwarm.isReconnecting()) {
            z2 = false;
        } else {
            try {
                byteArray2.setBuffer(this.packetEncrypter.encrypt(byteArray2.getBytes()));
                z2 = true;
            } catch (Exception e) {
                throw new SFSException(e);
            }
        }
        char c = byteArray2.getLength() > 65535 ? (char) 4 : (char) 2;
        byteArray.writeByte(encodePacketHeader(new PacketHeader(true, z2, z, this.bitSwarm.getUseBlueBox(), c == 4)));
        if (c > 2) {
            byteArray.writeInt(byteArray2.getLength());
        } else {
            byteArray.writeUShort(byteArray2.getLength());
        }
        byteArray.writeBytes(byteArray2.getBytes());
        if (this.bitSwarm.getUseBlueBox()) {
            this.bitSwarm.getHttpClient().send(byteArray);
        } else if (this.bitSwarm.getSocket().isConnected()) {
            if (iMessage.isUDP()) {
                writeUDP(iMessage, byteArray);
            } else {
                writeTCP(iMessage, byteArray);
            }
        }
    }

    private void writeTCP(IMessage iMessage, ByteArray byteArray) {
        this.bitSwarm.getSocket().write(byteArray.getBytes());
        if (this.isDebugMode) {
            this.log.info("Data written: " + iMessage.getContent().getHexDump());
        }
    }

    private void writeUDP(IMessage iMessage, ByteArray byteArray) {
        this.bitSwarm.getUdpManager().send(byteArray);
    }

    private PacketHeader createPacketHeader(byte b) {
        return new PacketHeader(true, (b & SignedBytes.MAX_POWER_OF_TWO) > 0, (b & 32) > 0, (b & Ascii.DLE) > 0, (b & 8) > 0);
    }

    private byte encodePacketHeader(PacketHeader packetHeader) {
        byte b = packetHeader.isBinary() ? (byte) 128 : (byte) 0;
        if (packetHeader.isEncrypted()) {
            b = (byte) (b | SignedBytes.MAX_POWER_OF_TWO);
        }
        if (packetHeader.isCompressed()) {
            b = (byte) (b | 32);
        }
        if (packetHeader.isBlueBoxed()) {
            b = (byte) (b | Ascii.DLE);
        }
        return packetHeader.isBigSized() ? (byte) (b | 8) : b;
    }

    private void writeBytes(PendingPacket pendingPacket, ByteArray byteArray) {
        ByteArray buffer = pendingPacket.getBuffer();
        buffer.writeBytes(byteArray.getBytes());
        pendingPacket.setBuffer(buffer);
    }

    private void writeBytes(PendingPacket pendingPacket, ByteArray byteArray, int i) {
        ByteArray buffer = pendingPacket.getBuffer();
        buffer.writeBytes(byteArray.getBytes(), i);
        pendingPacket.setBuffer(buffer);
    }

    private void uncompress(PendingPacket pendingPacket) throws SFSException {
        ByteArray buffer = pendingPacket.getBuffer();
        buffer.uncompress();
        pendingPacket.setBuffer(buffer);
    }
}
