package sfs2x.client.core;

import com.amazonaws.services.s3.internal.crypto.JceEncryptionConstants;
import javax.crypto.Cipher;
import javax.crypto.spec.IvParameterSpec;
import javax.crypto.spec.SecretKeySpec;
import sfs2x.client.bitswarm.BitSwarmClient;
import sfs2x.client.util.CryptoKey;

/* JADX INFO: loaded from: classes7.dex */
public class DefaultPacketEncrypter implements IPacketEncrypter {
    private final String ALGORITHM = JceEncryptionConstants.SYMMETRIC_KEY_ALGORITHM;
    private final String ALGORITHM_MODE = "AES/CBC/PKCS5PADDING";
    private final BitSwarmClient bitSwarm;

    public DefaultPacketEncrypter(BitSwarmClient bitSwarmClient) {
        this.bitSwarm = bitSwarmClient;
    }

    @Override // sfs2x.client.core.IPacketEncrypter
    public byte[] encrypt(byte[] bArr) throws Exception {
        return execute(1, bArr);
    }

    @Override // sfs2x.client.core.IPacketEncrypter
    public byte[] decrypt(byte[] bArr) throws Exception {
        return execute(2, bArr);
    }

    private byte[] execute(int i, byte[] bArr) throws Exception {
        CryptoKey cryptoKey = this.bitSwarm.getCryptoKey();
        IvParameterSpec ivParameterSpec = new IvParameterSpec(cryptoKey.getInitVector());
        SecretKeySpec secretKeySpec = new SecretKeySpec(cryptoKey.getSecretKey(), JceEncryptionConstants.SYMMETRIC_KEY_ALGORITHM);
        Cipher cipher = Cipher.getInstance("AES/CBC/PKCS5PADDING");
        cipher.init(i, secretKeySpec, ivParameterSpec);
        return cipher.doFinal(bArr);
    }
}
