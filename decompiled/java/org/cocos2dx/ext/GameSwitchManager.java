package org.cocos2dx.ext;

import android.content.Context;
import android.content.SharedPreferences;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/* JADX INFO: loaded from: classes7.dex */
public class GameSwitchManager {
    private static final String PREF_NAME = "game_switch_pref";
    private static final String TAG = "GameSwitchManager";
    private static final String TRUE_VALUE = "true";
    private static Context appContext;
    private static final List<GameSwitchResultChangedListener> listeners = new ArrayList();
    private static final Map<String, Boolean> mGameSwitch = new ConcurrentHashMap();
    private static boolean hasLocalInit = false;

    public interface GameSwitchResultChangedListener {
        void onSwitchResult();
    }

    public static void init(Context context) {
        appContext = context.getApplicationContext();
        restoreFromPrefs();
    }

    public static void setmGameSwitch(Object obj) {
        if (obj != null) {
            try {
                if (obj instanceof HashMap) {
                    HashMap map = (HashMap) obj;
                    if (map.isEmpty()) {
                        SDKLog.d(TAG, "setmGameSwitch: empty map, skip.");
                        return;
                    }
                    mGameSwitch.clear();
                    for (Map.Entry entry : map.entrySet()) {
                        Boolean boolValueOf = Boolean.valueOf("true".equalsIgnoreCase((String) entry.getValue()));
                        SDKLog.d(TAG, "setmGameSwitch key:" + ((String) entry.getKey()) + " value:" + boolValueOf);
                        mGameSwitch.put((String) entry.getKey(), boolValueOf);
                    }
                    hasLocalInit = true;
                    saveToPrefs();
                    publishAllListener();
                    return;
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "setmGameSwitch err:", e);
                return;
            }
        }
        SDKLog.d(TAG, "setmGameSwitch: switches is null or not Map, skip.");
    }

    private static void saveToPrefs() {
        Context context = appContext;
        if (context == null) {
            return;
        }
        SharedPreferences.Editor editorEdit = context.getSharedPreferences(PREF_NAME, 0).edit();
        for (Map.Entry<String, Boolean> entry : mGameSwitch.entrySet()) {
            editorEdit.putBoolean(entry.getKey(), entry.getValue().booleanValue());
        }
        editorEdit.putBoolean("__HAS_LOCAL_INIT__", hasLocalInit);
        editorEdit.apply();
    }

    private static void restoreFromPrefs() {
        Context context = appContext;
        if (context == null) {
            return;
        }
        SharedPreferences sharedPreferences = context.getSharedPreferences(PREF_NAME, 0);
        boolean z = sharedPreferences.getBoolean("__HAS_LOCAL_INIT__", false);
        hasLocalInit = z;
        if (z) {
            SDKLog.d(TAG, "restoreFromPrefs: load saved game switches");
            for (Map.Entry<String, Boolean> entry : GameSwitchConstants.GAME_DEFAULT.entrySet()) {
                mGameSwitch.put(entry.getKey(), Boolean.valueOf(sharedPreferences.getBoolean(entry.getKey(), entry.getValue().booleanValue())));
            }
            return;
        }
        SDKLog.d(TAG, "restoreFromPrefs: first init, use GAME_DEFAULT");
        mGameSwitch.putAll(GameSwitchConstants.GAME_DEFAULT);
    }

    public static boolean isEnable(String str) {
        try {
            if (TextUtils.isEmpty(str)) {
                return false;
            }
            Map<String, Boolean> map = mGameSwitch;
            if (map.containsKey(str)) {
                return Boolean.TRUE.equals(map.get(str));
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "isEnable err:", e);
        }
        return false;
    }

    public static void registerGameSwitchResultChangedListener(GameSwitchResultChangedListener gameSwitchResultChangedListener) {
        listeners.add(gameSwitchResultChangedListener);
    }

    public static void unregisterGameSwitchResultChangedListener(GameSwitchResultChangedListener gameSwitchResultChangedListener) {
        List<GameSwitchResultChangedListener> list = listeners;
        if (list.isEmpty() || !list.contains(gameSwitchResultChangedListener)) {
            return;
        }
        list.remove(gameSwitchResultChangedListener);
    }

    private static void publishAllListener() {
        List<GameSwitchResultChangedListener> list = listeners;
        if (list.isEmpty()) {
            return;
        }
        for (GameSwitchResultChangedListener gameSwitchResultChangedListener : list) {
            if (gameSwitchResultChangedListener != null) {
                gameSwitchResultChangedListener.onSwitchResult();
            }
        }
    }
}
