package com.clash.of.util;

import android.util.Log;
import org.hcg.IF.IF;
import org.hcg.stac.empire.core.util.DebugLog;

/* JADX INFO: loaded from: classes.dex */
public class MyGooglePlusUtil {
    public static void openLeaderBoards() {
        Log.d(DebugLog.GAME_TAG, "COK openLeaderBoards");
        IF.getInstance().openLeaderBoards();
    }

    public static void openAchievements() {
        Log.d(DebugLog.GAME_TAG, "COK openAchievements");
        IF.getInstance().openAchievements();
    }

    public static void submitScore(int i) {
        Log.d(DebugLog.GAME_TAG, "COK submitScore " + i);
        IF.getInstance().submitScore(i);
    }

    public static void unlockAchievements(String str) {
        Log.d(DebugLog.GAME_TAG, "COK unlockAchievements " + str);
        IF.getInstance().unlockAchievements(str);
    }
}
