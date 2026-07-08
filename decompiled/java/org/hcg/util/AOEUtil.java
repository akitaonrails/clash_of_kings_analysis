package org.hcg.util;

import android.app.ActivityManager;
import android.content.Context;
import android.net.ConnectivityManager;
import android.net.NetworkInfo;
import android.text.format.Formatter;
import android.util.Log;
import java.io.BufferedReader;
import java.io.FileReader;
import java.io.UnsupportedEncodingException;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.text.SimpleDateFormat;
import java.util.Date;

/* JADX INFO: loaded from: classes7.dex */
public class AOEUtil {
    public static boolean isNetworkAvailable(Context context) {
        NetworkInfo activeNetworkInfo;
        ConnectivityManager connectivityManager = (ConnectivityManager) context.getApplicationContext().getSystemService("connectivity");
        if (connectivityManager != null && (activeNetworkInfo = connectivityManager.getActiveNetworkInfo()) != null && activeNetworkInfo.isAvailable()) {
            try {
                if (context.getPackageManager().checkPermission("android.permission.INTERNET", context.getPackageName()) == 0) {
                    return true;
                }
                Log.d("AOEUTIL", "NetworkPermisionDenied");
                return false;
            } catch (Exception unused) {
                Log.d("AOEUTIL", "NetworkPermisionDenied");
            }
        }
        return false;
    }

    public static String getDeviceTotalMemory(Context context) {
        long jIntValue = 0;
        try {
            BufferedReader bufferedReader = new BufferedReader(new FileReader("/proc/meminfo"), 8192);
            jIntValue = Integer.valueOf(bufferedReader.readLine().split("\\s+")[1]).intValue() * 1024;
            bufferedReader.close();
        } catch (Exception unused) {
        }
        return Formatter.formatFileSize(context, jIntValue);
    }

    public static String getDeviceAvaialbeMemorySize(Context context) {
        return formateFileSize(context, getDeviceAvaiableMemory(context));
    }

    private static long getDeviceAvaiableMemory(Context context) {
        ActivityManager activityManager = (ActivityManager) context.getSystemService("activity");
        ActivityManager.MemoryInfo memoryInfo = new ActivityManager.MemoryInfo();
        activityManager.getMemoryInfo(memoryInfo);
        return memoryInfo.availMem;
    }

    private static String formateFileSize(Context context, long j) {
        return Formatter.formatFileSize(context, j);
    }

    public static class MD5 {
        public static String getMD5Str(String str) {
            try {
                MessageDigest messageDigest = MessageDigest.getInstance("MD5");
                messageDigest.reset();
                messageDigest.update(str.getBytes("UTF-8"));
                byte[] bArrDigest = messageDigest.digest();
                StringBuffer stringBuffer = new StringBuffer();
                for (int i = 0; i < bArrDigest.length; i++) {
                    if (Integer.toHexString(bArrDigest[i] & 255).length() == 1) {
                        stringBuffer.append("0").append(Integer.toHexString(bArrDigest[i] & 255));
                    } else {
                        stringBuffer.append(Integer.toHexString(bArrDigest[i] & 255));
                    }
                }
                return stringBuffer.toString();
            } catch (UnsupportedEncodingException e) {
                throw new RuntimeException(e);
            } catch (NoSuchAlgorithmException e2) {
                throw new RuntimeException(e2);
            }
        }
    }

    public static String TimeStampDate(String str, String str2) {
        long j = Long.parseLong(str) * 1000;
        Long lValueOf = Long.valueOf(j);
        SimpleDateFormat simpleDateFormat = new SimpleDateFormat(str2);
        lValueOf.getClass();
        return simpleDateFormat.format(new Date(j));
    }

    public static String TimeStampDate(Long l, String str) {
        return TimeStampDate(l, str, true);
    }

    public static String TimeStampDate(Long l, String str, boolean z) {
        return new SimpleDateFormat(str).format(new Date(l.longValue()));
    }
}
