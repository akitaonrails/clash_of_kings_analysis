package com.bi.demo.encrypt;

/* JADX INFO: loaded from: classes.dex */
public class ElexSecreteKey {
    public String asymmetricEncryption;
    public String publicKey;
    public String symmetricEncryption;
    public int version;

    public ElexSecreteKey() {
    }

    public ElexSecreteKey(String publicKey, int version, String symmetricEncryption, String asymmetricEncryption) {
        this.publicKey = publicKey;
        this.version = version;
        this.symmetricEncryption = symmetricEncryption;
        this.asymmetricEncryption = asymmetricEncryption;
    }
}
