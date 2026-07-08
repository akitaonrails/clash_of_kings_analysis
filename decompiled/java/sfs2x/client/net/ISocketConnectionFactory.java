package sfs2x.client.net;

/* JADX INFO: loaded from: classes7.dex */
public interface ISocketConnectionFactory {
    ISocketConnection newConnection();

    void releaseResources();
}
