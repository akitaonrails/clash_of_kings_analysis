package sfs2x.client.requests.cluster;

/* JADX INFO: loaded from: classes7.dex */
public class ClusterTarget {
    protected final int roomId;
    protected final String serverId;

    public ClusterTarget(String str, int i) {
        this.serverId = str;
        this.roomId = i;
    }

    public String getServerId() {
        return this.serverId;
    }

    public int getRoomId() {
        return this.roomId;
    }
}
