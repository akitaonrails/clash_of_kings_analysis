package com.elex.chatservice.chatui.file;

import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.IOException;
import java.math.BigInteger;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

/* JADX INFO: loaded from: classes.dex */
public class FileMD5 {
    private static final String TAG = "FileMD5";

    public static boolean checkMD5(String str, File file) {
        if (TextUtils.isEmpty(str) || file == null) {
            SDKLog.e(TAG, "FileMD5 string empty or updateFile null");
            return false;
        }
        String strCalculateMD5 = calculateMD5(file);
        if (strCalculateMD5 == null) {
            SDKLog.e(TAG, "calculatedDigest null");
            return false;
        }
        SDKLog.v(TAG, "Calculated digest: " + strCalculateMD5);
        SDKLog.v(TAG, "Provided digest: " + str);
        return strCalculateMD5.equalsIgnoreCase(str);
    }

    public static String calculateMD5(File file) {
        try {
            MessageDigest messageDigest = MessageDigest.getInstance("MD5");
            try {
                FileInputStream fileInputStream = new FileInputStream(file);
                byte[] bArr = new byte[8192];
                while (true) {
                    try {
                        try {
                            int i = fileInputStream.read(bArr);
                            if (i <= 0) {
                                break;
                            }
                            messageDigest.update(bArr, 0, i);
                        } catch (IOException e) {
                            throw new RuntimeException("Unable to process file for FileMD5", e);
                        }
                    } finally {
                        try {
                            fileInputStream.close();
                        } catch (IOException e2) {
                            SDKLog.e(TAG, "Exception on closing FileMD5 input stream", e2);
                        }
                    }
                }
                return String.format("%32s", new BigInteger(1, messageDigest.digest()).toString(16)).replace(' ', '0');
            } catch (FileNotFoundException e3) {
                SDKLog.e(TAG, "Exception while getting FileInputStream", e3);
                return null;
            }
        } catch (NoSuchAlgorithmException e4) {
            SDKLog.e(TAG, "Exception while getting digest", e4);
            return null;
        }
    }
}
