package net.aihelp.core.net.mqtt.tansport;

/* JADX INFO: loaded from: classes6.dex */
public interface TransportServerListener {
    void onAccept(Transport transport) throws Exception;

    void onAcceptError(Exception exc);
}
