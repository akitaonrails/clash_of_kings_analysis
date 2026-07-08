package com.smartfoxserver.v2.protocol.binary;

/* JADX INFO: loaded from: classes5.dex */
public class PacketHeader {
    private final boolean bigSized;
    private final boolean binary;
    private final boolean blueBoxed;
    private final boolean compressed;
    private final boolean encrypted;
    private int expectedLen = -1;

    public PacketHeader(boolean z, boolean z2, boolean z3, boolean z4, boolean z5) {
        this.binary = z;
        this.compressed = z3;
        this.encrypted = z2;
        this.blueBoxed = z4;
        this.bigSized = z5;
    }

    public int getExpectedLen() {
        return this.expectedLen;
    }

    public void setExpectedLen(int i) {
        this.expectedLen = i;
    }

    public boolean isBinary() {
        return this.binary;
    }

    public boolean isCompressed() {
        return this.compressed;
    }

    public boolean isEncrypted() {
        return this.encrypted;
    }

    public boolean isBlueBoxed() {
        return this.blueBoxed;
    }

    public boolean isBigSized() {
        return this.bigSized;
    }

    public String toString() {
        StringBuilder sb = new StringBuilder("\n---------------------------------------------\n");
        sb.append("Binary:  \t" + isBinary() + "\n");
        sb.append("Compressed:\t" + isCompressed() + "\n");
        sb.append("Encrypted:\t" + isEncrypted() + "\n");
        sb.append("BlueBoxed:\t" + isBlueBoxed() + "\n");
        sb.append("BigSized:\t" + isBigSized() + "\n");
        sb.append("---------------------------------------------\n");
        return sb.toString();
    }
}
