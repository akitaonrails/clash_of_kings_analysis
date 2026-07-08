package com.elex.ecg.chatui.skin;

import android.content.Context;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import java.io.File;
import skin.support.load.SkinSDCardLoader;

/* JADX INFO: loaded from: classes3.dex */
public class SkinCustomLoader extends SkinSDCardLoader {
    public static final int SKIN_LOADER_STRATEGY_SDCARD = Integer.MAX_VALUE;
    private static final String TAG = "SkinCustomLoader";

    @Override // skin.support.SkinCompatManager.SkinLoaderStrategy
    public int getType() {
        return Integer.MAX_VALUE;
    }

    @Override // skin.support.load.SkinSDCardLoader, skin.support.SkinCompatManager.SkinLoaderStrategy
    public String loadSkinInBackground(Context context, String str) {
        return super.loadSkinInBackground(context, str);
    }

    @Override // skin.support.load.SkinSDCardLoader
    protected String getSkinPath(Context context, String str) {
        String skinPath = SkinHelper.getSkinPath(context);
        StringBuilder sb = new StringBuilder("skinPath: ");
        sb.append(skinPath == null ? "NULL" : skinPath);
        SDKLog.d(TAG, sb.toString());
        if (TextUtils.isEmpty(skinPath)) {
            return null;
        }
        return new File(skinPath).getAbsolutePath();
    }
}
