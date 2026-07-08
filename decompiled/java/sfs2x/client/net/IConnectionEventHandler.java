package sfs2x.client.net;

/* JADX INFO: loaded from: classes7.dex */
public interface IConnectionEventHandler {
    void onConnect(Exception exc);

    void onData(Object obj);

    void onDisconnect();

    void onError(Throwable th);
}
