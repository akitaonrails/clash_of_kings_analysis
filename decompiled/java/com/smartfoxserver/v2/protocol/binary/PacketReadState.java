package com.smartfoxserver.v2.protocol.binary;

/* JADX INFO: loaded from: classes5.dex */
public enum PacketReadState {
    WAIT_NEW_PACKET,
    WAIT_DATA_SIZE,
    WAIT_DATA_SIZE_FRAGMENT,
    WAIT_DATA;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static PacketReadState[] valuesCustom() {
        PacketReadState[] packetReadStateArrValuesCustom = values();
        int length = packetReadStateArrValuesCustom.length;
        PacketReadState[] packetReadStateArr = new PacketReadState[length];
        System.arraycopy(packetReadStateArrValuesCustom, 0, packetReadStateArr, 0, length);
        return packetReadStateArr;
    }
}
