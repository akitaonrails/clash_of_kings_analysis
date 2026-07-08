package com.clash.of.twitter;

import android.content.Context;
import android.graphics.Bitmap;
import android.os.Environment;
import android.util.Log;
import com.hcg.cok.StorageAdapter;
import java.io.File;
import java.text.SimpleDateFormat;
import java.util.Date;

/* JADX INFO: loaded from: classes.dex */
public class ImageHelper {
    private static boolean DEBUG = true;
    private static String SHARE_DIR = "share_image";
    private static final String TAG = "ImageHelper";
    private static SimpleDateFormat sFormat = new SimpleDateFormat("yyyyMMdd-HHmmss");
    private static String SHARE_FORMAT = "share_%s.jpg";

    public static String saveImageToFile(Context context, Bitmap bitmap) {
        try {
            if (!"mounted".equals(Environment.getExternalStorageState())) {
                if (DEBUG) {
                    Log.e(TAG, "SD card is not avaiable/writeable right now.");
                }
                return null;
            }
            return saveBitmapToFile(bitmap, getShareFilePath(context), false);
        } catch (Exception e) {
            if (DEBUG) {
                Log.e(TAG, "saveImageToFile", e);
            }
            return null;
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:109:0x00ca A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:116:? A[ADDED_TO_REGION, REMOVE, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:88:0x00de A[ADDED_TO_REGION] */
    /* JADX WARN: Removed duplicated region for block: B:97:0x00d4 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static java.lang.String saveBitmapToFile(android.graphics.Bitmap r7, java.lang.String r8, boolean r9) throws java.lang.Throwable {
        /*
            Method dump skipped, instruction units count: 234
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.clash.of.twitter.ImageHelper.saveBitmapToFile(android.graphics.Bitmap, java.lang.String, boolean):java.lang.String");
    }

    private static String getShareFilePath(Context context) {
        String localDirectoryPath = getLocalDirectoryPath(context, SHARE_DIR);
        if (!new File(localDirectoryPath).exists()) {
            new File(localDirectoryPath).mkdir();
        }
        return localDirectoryPath + getShareFileName();
    }

    private static String getShareFileName() {
        return String.format(SHARE_FORMAT, sFormat.format(new Date()));
    }

    public static String getLocalDirectoryPath(Context context, String str) {
        if (Environment.getExternalStorageState().equals("mounted")) {
            return StorageAdapter.getExternalStorageDirectory() + "/data/data/" + context.getPackageName() + "/" + str + "/";
        }
        return context.getCacheDir().getAbsolutePath() + "/" + str + "/";
    }
}
