package com.hcg.cok;

import android.content.Context;
import android.os.Build;
import android.os.Environment;
import android.util.Log;
import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.Arrays;
import org.cocos2dx.ext.Udid;

/* JADX INFO: loaded from: classes5.dex */
public class StorageAdapter {
    private static final String TAG = "COK_IF_StorageAdapter";
    private static Context context;

    public static void setContext(Context context2) {
        context = context2;
    }

    public static File getExternalStorageDirectory() {
        if (context == null) {
            Log.e(TAG, "context null 1!");
            System.exit(666);
        }
        if (shouldUseAndroidElevenMode()) {
            return context.getExternalFilesDir(null);
        }
        return Environment.getExternalStorageDirectory();
    }

    public static File getPublicStorageDirectory() {
        if (context == null) {
            Log.e(TAG, "context null 2!");
            System.exit(666);
        }
        if (shouldUseAndroidElevenMode()) {
            return context.getExternalFilesDir(null);
        }
        return Environment.getExternalStorageDirectory();
    }

    public static boolean shouldUseAndroidElevenMode() {
        if (context.getApplicationInfo().targetSdkVersion >= 29 && Build.VERSION.SDK_INT >= 29 && !Environment.isExternalStorageLegacy()) {
            Log.i(TAG, "shouldUseAndroidElevenMode:yes");
            return true;
        }
        if (Build.VERSION.SDK_INT >= 33) {
            Log.i(TAG, "build sdk >=33：shouldUseAndroidElevenMode:yes");
            return true;
        }
        Log.i(TAG, "shouldUseAndroidElevenMode:no");
        return false;
    }

    public static void arrangeOldFiles() {
        if (!shouldUseAndroidElevenMode()) {
            Log.d(TAG, "still use old mode.");
            return;
        }
        Log.d(TAG, "will use new mode.");
        File externalStorageDirectory = Environment.getExternalStorageDirectory();
        Log.d(TAG, String.format("old permission status. read=%b, write=%b", Boolean.valueOf(externalStorageDirectory.canRead()), Boolean.valueOf(externalStorageDirectory.canWrite())));
        if (!externalStorageDirectory.canRead() || !externalStorageDirectory.canWrite()) {
            Log.d(TAG, "no old permission, stop processing.");
            return;
        }
        Log.d(TAG, "has old permission, start processing.");
        String str = Environment.getExternalStorageDirectory().getAbsolutePath() + "/system/identity/" + context.getPackageName() + "-SeeYou.bin";
        if (judgeMark(str)) {
            return;
        }
        String str2 = Environment.getExternalStorageDirectory().getAbsolutePath() + "/system/identity/" + context.getPackageName();
        String str3 = Environment.getExternalStorageDirectory().getAbsolutePath() + "/system/identity/" + context.getPackageName() + Udid.EXT_PACK;
        String str4 = context.getExternalFilesDir(null).getAbsolutePath() + "/system/identity/";
        try {
            Log.d(TAG, "copyFile process.");
            copyFile(str2, str4);
            copyFile(str3, str4);
            createMark(str);
            Log.d(TAG, "copyFile process ok.");
        } catch (Exception e) {
            Log.d(TAG, "copyFile exception! " + e);
        }
    }

    public static boolean judgeMark(String str) {
        return new File(str).exists();
    }

    public static void createMark(String str) {
        File file = new File(str);
        if (file.exists()) {
            return;
        }
        try {
            file.createNewFile();
        } catch (IOException e) {
            Log.d(TAG, "createMark exception! " + e);
        }
    }

    public static void copyFolder(String str, String str2) throws Exception {
        File file = new File(str);
        File file2 = new File(str2);
        if (file.exists()) {
            if (!file.isDirectory()) {
                throw new Exception("sourceFile is not dir.");
            }
            if (!file2.exists()) {
                file2.mkdirs();
            }
            if (!file2.isDirectory()) {
                throw new Exception("targetFile is not dir.");
            }
            File[] fileArrListFiles = file.listFiles();
            if (fileArrListFiles == null || fileArrListFiles.length == 0) {
                return;
            }
            byte[] bArr = new byte[2048];
            for (File file3 : fileArrListFiles) {
                String str3 = file2 + File.separator + file3.getName();
                if (file3.isDirectory()) {
                    copyFolder(file3.getAbsolutePath(), str3);
                } else {
                    BufferedInputStream bufferedInputStream = new BufferedInputStream(new FileInputStream(file3));
                    BufferedOutputStream bufferedOutputStream = new BufferedOutputStream(new FileOutputStream(str3));
                    while (true) {
                        int i = bufferedInputStream.read(bArr);
                        if (i == -1) {
                            break;
                        } else {
                            bufferedOutputStream.write(bArr, 0, i);
                        }
                    }
                    bufferedOutputStream.close();
                    bufferedInputStream.close();
                    Arrays.fill(bArr, (byte) 0);
                }
            }
        }
    }

    public static void copyFile(String str, String str2) throws Exception {
        File file = new File(str);
        File file2 = new File(str2);
        if (!file.exists()) {
            return;
        }
        if (file.isDirectory()) {
            throw new Exception("sourceFile is not file.");
        }
        if (!file2.exists()) {
            file2.mkdirs();
        }
        if (!file2.isDirectory()) {
            throw new Exception("targetFile is not dir.");
        }
        byte[] bArr = new byte[2048];
        String str3 = file2 + File.separator + file.getName();
        BufferedInputStream bufferedInputStream = new BufferedInputStream(new FileInputStream(file));
        BufferedOutputStream bufferedOutputStream = new BufferedOutputStream(new FileOutputStream(str3));
        while (true) {
            int i = bufferedInputStream.read(bArr);
            if (i != -1) {
                bufferedOutputStream.write(bArr, 0, i);
            } else {
                bufferedOutputStream.close();
                bufferedInputStream.close();
                Arrays.fill(bArr, (byte) 0);
                return;
            }
        }
    }
}
