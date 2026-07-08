package com.elex.ecg.chatui.skin;

import android.content.Context;
import android.content.SharedPreferences;
import android.text.TextUtils;
import android.util.Log;
import com.elex.chatservice.chatui.file.FileMD5;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.manager.FriendManager;
import com.google.gson.Gson;
import java.io.File;
import java.util.Arrays;
import java.util.Comparator;
import skin.support.utils.SkinFileUtils;

/* JADX INFO: loaded from: classes3.dex */
public class SkinHelper {
    private static final String FILE_NAME = "skin_version_file";
    private static final String SKIN_USER = "default";
    private static final String TAG = "SkinHelper";
    private static Gson sGson = new Gson();

    public static String getSkinPath(Context context) {
        return getSkinFile(context, getCurrentSkin(context));
    }

    public static boolean checkSkin(Context context, SkinInfo skinInfo) {
        SkinInfo currentSkin = getCurrentSkin(context);
        if (currentSkin != null && isSameSkin(skinInfo, currentSkin)) {
            return checkSkinFile(context, skinInfo);
        }
        return false;
    }

    public static void saveCurrentSkin(Context context, SkinInfo skinInfo) {
        if (context == null || skinInfo == null) {
            return;
        }
        try {
            SharedPreferences.Editor editorEdit = context.getSharedPreferences(FILE_NAME, 0).edit();
            editorEdit.putString(getSkinUser(), sGson.toJson(skinInfo));
            editorEdit.apply();
        } catch (Exception e) {
            Log.e(TAG, "saveCurrentSkin", e);
        }
    }

    private static SkinInfo getCurrentSkin(Context context) {
        try {
            String string = context.getSharedPreferences(FILE_NAME, 0).getString(getSkinUser(), null);
            if (TextUtils.isEmpty(string)) {
                return null;
            }
            return (SkinInfo) sGson.fromJson(string, SkinInfo.class);
        } catch (Exception e) {
            Log.e(TAG, "getCurrentSkin", e);
            return null;
        }
    }

    public static String getSkinFile(Context context, SkinInfo skinInfo) {
        if (skinInfo == null || TextUtils.isEmpty(skinInfo.getMd5())) {
            return null;
        }
        String skinDir = SkinFileUtils.getSkinDir(context);
        if (TextUtils.isEmpty(skinDir)) {
            return null;
        }
        return skinDir + File.separator + skinInfo.getMd5();
    }

    private static boolean checkSkinFile(Context context, SkinInfo skinInfo) {
        String skinDir = SkinFileUtils.getSkinDir(context);
        if (TextUtils.isEmpty(skinDir)) {
            return false;
        }
        return checkFileMd5(new File(skinDir, skinInfo.getMd5()), skinInfo.getMd5());
    }

    private static boolean isSameSkin(SkinInfo skinInfo, SkinInfo skinInfo2) {
        if (skinInfo == null) {
            return skinInfo2 == null;
        }
        if (skinInfo2 != null && isSame(skinInfo.getMd5(), skinInfo2.getMd5())) {
            return isSame(skinInfo.getUiVersion(), skinInfo2.getUiVersion());
        }
        return false;
    }

    private static String getSkinUser() {
        IFriend currentFriend = FriendManager.getInstance().getCurrentFriend();
        return currentFriend == null ? "default" : currentFriend.getFriendId();
    }

    private static boolean checkFileMd5(File file, String str) {
        if (file == null || !file.exists() || TextUtils.isEmpty(str)) {
            return false;
        }
        return FileMD5.checkMD5(str, file);
    }

    private static boolean isSame(String str, String str2) {
        if (TextUtils.isEmpty(str)) {
            return TextUtils.isEmpty(str2);
        }
        return str.equals(str2);
    }

    private static File[] orderByDate(String str) {
        File[] fileArrListFiles = new File(str).listFiles();
        Arrays.sort(fileArrListFiles, new Comparator<File>() { // from class: com.elex.ecg.chatui.skin.SkinHelper.1
            @Override // java.util.Comparator
            public boolean equals(Object obj) {
                return true;
            }

            @Override // java.util.Comparator
            public int compare(File file, File file2) {
                long jLastModified = file.lastModified() - file2.lastModified();
                if (jLastModified > 0) {
                    return 1;
                }
                return jLastModified == 0 ? 0 : -1;
            }
        });
        return fileArrListFiles;
    }
}
