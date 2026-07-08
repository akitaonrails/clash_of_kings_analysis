package sfs2x.client.bitswarm;

/* JADX INFO: loaded from: classes7.dex */
public enum ConnectionMode {
    SOCKET,
    HTTP;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static ConnectionMode[] valuesCustom() {
        ConnectionMode[] connectionModeArrValuesCustom = values();
        int length = connectionModeArrValuesCustom.length;
        ConnectionMode[] connectionModeArr = new ConnectionMode[length];
        System.arraycopy(connectionModeArrValuesCustom, 0, connectionModeArr, 0, length);
        return connectionModeArr;
    }
}
