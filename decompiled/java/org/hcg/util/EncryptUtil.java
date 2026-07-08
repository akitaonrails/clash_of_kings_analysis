package org.hcg.util;

/* JADX INFO: loaded from: classes7.dex */
public class EncryptUtil {
    private static final int ENC_KEY = 16364413;
    private static int r_pkgKey = 16364413;
    private static int s_pkgKey = 16364413;

    public static byte[] encode(byte[] bArr) {
        if (bArr == null) {
            return null;
        }
        if (s_pkgKey == Integer.MAX_VALUE) {
            s_pkgKey = ENC_KEY;
        }
        byte b = (byte) ((~(s_pkgKey % 256)) & 255);
        int length = bArr.length;
        int i = 0;
        for (int i2 = 0; i2 < length; i2++) {
            byte b2 = bArr[i2];
            i += b2;
            bArr[i2] = encryptByte(b2, b);
        }
        byte[] bArr2 = new byte[bArr.length + 1];
        System.arraycopy(bArr, 0, bArr2, 1, bArr.length);
        bArr2[0] = encryptByte((byte) ((i % 256) & 255), b);
        return bArr2;
    }

    private static byte encryptByte(byte b, byte b2) {
        return (byte) ((((byte) ((~((((b & 255) + b2) % 256) & 255)) & 255)) ^ (b2 << 1)) & 255);
    }

    public static byte[] decode(byte[] bArr) {
        if (bArr == null) {
            return null;
        }
        if (r_pkgKey == Integer.MAX_VALUE) {
            r_pkgKey = ENC_KEY;
        }
        byte b = (byte) ((~(r_pkgKey % 256)) & 255);
        int length = bArr.length;
        int i = 0;
        for (int i2 = 1; i2 < length; i2++) {
            byte bDecryptByte = decryptByte(bArr[i2], b);
            bArr[i2] = bDecryptByte;
            i += bDecryptByte;
        }
        byte bDecryptByte2 = decryptByte(bArr[0], b);
        bArr[0] = bDecryptByte2;
        if (bDecryptByte2 != ((byte) ((i % 256) & 255))) {
            return null;
        }
        byte[] bArr2 = new byte[bArr.length - 1];
        System.arraycopy(bArr, 1, bArr2, 0, bArr.length - 1);
        return bArr2;
    }

    private static byte decryptByte(byte b, byte b2) {
        return (byte) (((((((byte) ((~((byte) ((b ^ (b2 << 1)) & 255))) & 255)) & 255) + 256) - b2) % 256) & 255);
    }
}
