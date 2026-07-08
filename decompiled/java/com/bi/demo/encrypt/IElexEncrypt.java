package com.bi.demo.encrypt;

/* JADX INFO: loaded from: classes.dex */
public interface IElexEncrypt {
    String asymmetricEncryptType();

    String encryptDataEvent(String event);

    String encryptSymmetricKey(String publicKey);

    String symmetricEncryptType();
}
