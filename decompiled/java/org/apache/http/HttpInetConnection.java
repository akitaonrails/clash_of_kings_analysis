package org.apache.http;

import java.net.InetAddress;

/* JADX INFO: loaded from: classes7.dex */
public interface HttpInetConnection extends HttpConnection {
    InetAddress getLocalAddress();

    int getLocalPort();

    InetAddress getRemoteAddress();

    int getRemotePort();
}
