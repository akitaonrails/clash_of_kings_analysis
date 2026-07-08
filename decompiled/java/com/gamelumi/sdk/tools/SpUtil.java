package com.gamelumi.sdk.tools;

import android.content.Context;
import android.content.SharedPreferences;
import android.text.TextUtils;
import com.gamelumi.sdk.config.GameConfig;
import com.gamelumi.sdk.config.GameConst;
import com.gamelumi.sdk.mvp.model.MemberInfo;
import com.gamelumi.sdk.mvp.model.RegResult;
import com.google.gson.Gson;

/* JADX INFO: loaded from: classes3.dex */
public class SpUtil {
    private static final String NAME = "game100dSdk_prefers";
    private static GameConfig sGameConfig;
    private static SharedPreferences sSp;

    public static boolean init(Context context) {
        SharedPreferences sharedPreferences = context.getSharedPreferences(NAME, 0);
        sSp = sharedPreferences;
        return sharedPreferences != null;
    }

    public static void setBoolean(String str, boolean z) {
        sSp.edit().putBoolean(str, z).commit();
    }

    public static boolean getBoolean(String str) {
        return sSp.getBoolean(str, false);
    }

    public static void setInt(String str, int i) {
        sSp.edit().putInt(str, i).commit();
    }

    public static int getInt(String str, int i) {
        return sSp.getInt(str, i);
    }

    static boolean setString(String str, String str2) {
        return sSp.edit().putString(str, str2).commit();
    }

    private static String getString(String str) {
        return sSp.getString(str, null);
    }

    public static boolean setUserInfo(String str) {
        return setString(GameConst.GAME_SDK_USER_INFO, str);
    }

    public static MemberInfo getMemberInfo() {
        String string = getString(GameConst.GAME_SDK_USER_INFO);
        if (TextUtils.isEmpty(string)) {
            return null;
        }
        return ((RegResult) new Gson().fromJson(string, RegResult.class)).getMemberInfo();
    }

    public static boolean clear() {
        return setUserInfo("");
    }

    public static void persistConfig(GameConfig gameConfig) {
        sGameConfig = gameConfig;
        setString(GameConst.GAME_SDK_CONFIGURATION, GsonUtils.toJson(gameConfig));
    }

    public static GameConfig obtainConfig() {
        GameConfig gameConfig = sGameConfig;
        return gameConfig != null ? gameConfig : (GameConfig) GsonUtils.GsonToBean(getString(GameConst.GAME_SDK_CONFIGURATION), GameConfig.class);
    }
}
