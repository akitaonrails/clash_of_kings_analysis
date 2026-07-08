package net.aihelp.core.net.mqtt.tansport;

import java.io.IOException;

/* JADX INFO: loaded from: classes6.dex */
public interface TransportListener {
    void onRefill();

    void onTransportCommand(Object obj);

    void onTransportConnected();

    void onTransportDisconnected();

    void onTransportFailure(IOException iOException);
}
