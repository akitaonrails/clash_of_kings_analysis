package sfs2x.client.util;

/* JADX INFO: loaded from: classes7.dex */
public interface ICryptoStorage {
    String getHttpHost();

    int getHttpPort();

    CryptoKey getKey();

    void setKey(CryptoKey cryptoKey);
}
