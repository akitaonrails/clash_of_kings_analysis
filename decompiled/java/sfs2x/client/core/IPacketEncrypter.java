package sfs2x.client.core;

/* JADX INFO: loaded from: classes7.dex */
public interface IPacketEncrypter {
    byte[] decrypt(byte[] bArr) throws Exception;

    byte[] encrypt(byte[] bArr) throws Exception;
}
