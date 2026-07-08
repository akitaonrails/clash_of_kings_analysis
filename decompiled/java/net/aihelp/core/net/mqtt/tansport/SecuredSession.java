package net.aihelp.core.net.mqtt.tansport;

import java.security.cert.X509Certificate;

/* JADX INFO: loaded from: classes6.dex */
public interface SecuredSession {
    X509Certificate[] getPeerX509Certificates();
}
