package org.hcg.util;

import android.net.Uri;
import android.os.Environment;
import android.util.Log;
import com.hcg.cok.StorageAdapter;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;

/* JADX INFO: loaded from: classes7.dex */
public class CommonUtil {
    public static volatile int APP_COUNT = 0;
    private static final String SHARE_IMG_DIR = "share_img";

    public static String getStringName(int i) {
        return (GameContext.getActivityInstance() == null || GameContext.getActivityInstance().getResources() == null) ? "" : GameContext.getActivityInstance().getResources().getString(i);
    }

    public static boolean isEmpty(String str) {
        return str == null || str.equals("");
    }

    public static final byte[] getAssetBitmap(String str) {
        try {
            InputStream inputStreamOpen = GameContext.getActivityInstance().getAssets().open(str);
            int iAvailable = inputStreamOpen.available();
            byte[] bArr = new byte[iAvailable];
            inputStreamOpen.read(bArr, 0, iAvailable);
            return bArr;
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public static final Uri getAssetsBitmapForUri(String str) {
        try {
            if (!isAvaiableSDcard()) {
                return null;
            }
            File file = new File(getSDcardPath() + File.separator + SHARE_IMG_DIR);
            if (!file.exists()) {
                file.mkdir();
            }
            File file2 = new File(file.getCanonicalPath() + File.separator + str);
            if (!file2.exists()) {
                byte[] assetBitmap = getAssetBitmap(str);
                if (assetBitmap == null) {
                    return null;
                }
                FileOutputStream fileOutputStream = new FileOutputStream(file2);
                fileOutputStream.write(assetBitmap);
                fileOutputStream.flush();
                fileOutputStream.close();
            }
            return Uri.fromFile(file2);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public static boolean isAvaiableSDcard() {
        try {
            return "mounted".equals(Environment.getExternalStorageState());
        } catch (Exception unused) {
            return false;
        }
    }

    public static String getSDcardPath() {
        try {
            return StorageAdapter.getExternalStorageDirectory().getCanonicalPath();
        } catch (IOException unused) {
            return "";
        }
    }

    public static boolean isAppInForeground() {
        Log.d("CMU", APP_COUNT + "--");
        return APP_COUNT > 0;
    }
}
