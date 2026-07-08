package com.ksyun.ks3.util;

import android.util.Log;
import java.io.BufferedInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

/* JADX INFO: loaded from: classes5.dex */
public class Md5Utils {
    private static final int SIXTEEN_K = 16384;

    public static byte[] computeMD5Hash(InputStream inputStream) throws IOException {
        BufferedInputStream bufferedInputStream = new BufferedInputStream(inputStream);
        try {
            try {
                MessageDigest messageDigest = MessageDigest.getInstance("MD5");
                byte[] bArr = new byte[16384];
                while (true) {
                    int i = bufferedInputStream.read(bArr, 0, 16384);
                    if (i == -1) {
                        break;
                    }
                    messageDigest.update(bArr, 0, i);
                }
                return messageDigest.digest();
            } finally {
                try {
                    bufferedInputStream.close();
                } catch (Exception e) {
                    Log.e("ks3", "Unable to close input stream of hash candidate: " + e);
                }
            }
        } catch (NoSuchAlgorithmException e2) {
            throw new IllegalStateException(e2);
        }
    }

    public static String md5AsBase64(InputStream inputStream) throws IOException {
        return android.util.Base64.encodeToString(computeMD5Hash(inputStream), 0).trim();
    }

    public static byte[] computeMD5Hash(byte[] bArr) {
        try {
            return MessageDigest.getInstance("MD5").digest(bArr);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }

    public static String md5AsBase64(byte[] bArr) {
        return android.util.Base64.encodeToString(computeMD5Hash(bArr), 0).trim();
    }

    public static byte[] computeMD5Hash(File file) throws IOException {
        return computeMD5Hash(new FileInputStream(file));
    }

    public static String md5AsBase64(File file) throws IOException {
        return android.util.Base64.encodeToString(computeMD5Hash(file), 0).trim();
    }

    public static String MD52ETag(String str) {
        String str2 = String.format("\"%s\"", Hex.encodeHexString(android.util.Base64.decode(str, 0)));
        Log.i("ks3", "md5 we calculated is :" + str + ",convert to etag is :" + str2);
        return str2;
    }

    public static String ETag2MD5(String str) {
        String str2 = null;
        if (str.length() >= 2) {
            if (str.charAt(0) == '\"') {
                str = str.substring(1, str.length() - 1);
            }
            try {
                str2 = new String(android.util.Base64.encode(Hex.decodeHex(str.toCharArray()), 0), "UTF-8");
            } catch (Exception unused) {
                Log.e("ks3", "Something Wrong when converter eTag to md5 :" + str);
            }
        }
        Log.i("ks3", "etag we calculated is :" + str + ",convert to md5 is :" + str2);
        return str2;
    }
}
