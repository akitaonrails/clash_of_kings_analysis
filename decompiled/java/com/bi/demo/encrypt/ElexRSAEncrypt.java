package com.bi.demo.encrypt;

import com.amazonaws.services.s3.internal.crypto.JceEncryptionConstants;

/* JADX INFO: loaded from: classes.dex */
public class ElexRSAEncrypt implements IElexEncrypt {
    String aesKey;
    String mEncryptKey;

    @Override // com.bi.demo.encrypt.IElexEncrypt
    public String symmetricEncryptType() {
        return JceEncryptionConstants.SYMMETRIC_KEY_ALGORITHM;
    }

    @Override // com.bi.demo.encrypt.IElexEncrypt
    public String encryptDataEvent(String event) {
        return ElexEncryptUtils.aesEncrypt(this.aesKey, event);
    }

    @Override // com.bi.demo.encrypt.IElexEncrypt
    public String asymmetricEncryptType() {
        return "RSA";
    }

    @Override // com.bi.demo.encrypt.IElexEncrypt
    public String encryptSymmetricKey(String publicKey) {
        try {
            String strGenerateAESKey = ElexEncryptUtils.generateAESKey(16);
            this.aesKey = strGenerateAESKey;
            String strRsaEncrypt = ElexEncryptUtils.rsaEncrypt(publicKey, strGenerateAESKey);
            this.mEncryptKey = strRsaEncrypt;
            return strRsaEncrypt;
        } catch (Exception unused) {
            return null;
        }
    }
}
