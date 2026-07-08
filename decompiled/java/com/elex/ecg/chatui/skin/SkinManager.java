package com.elex.ecg.chatui.skin;

import android.app.Application;
import android.content.Context;
import androidx.appcompat.app.AppCompatDelegate;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.net.URLManager;
import com.elex.ecg.chatui.manager.ChatManager;
import com.elex.ecg.chatui.skin.SkinInterface;
import skin.support.SkinCompatManager;
import skin.support.app.SkinAppCompatViewInflater;

/* JADX INFO: loaded from: classes3.dex */
public class SkinManager {
    private static final String SKIN_NAME = "com.elex.ecg.chatui.skin";
    private static final String TAG = "SkinManager";
    private static final String URL = "https://cok-chat-api-config.elex-tech.net/api/v1ui";
    private static volatile boolean sInit;

    public static void init(Context context) {
        SDKLog.d(TAG, "init");
        checkUpdate(context);
    }

    public static void checkInit(Context context) {
        SDKLog.d(TAG, "checkInit init:" + sInit);
        if (sInit) {
            return;
        }
        loadSkin(context);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void loadSkin(Context context) {
        SDKLog.d(TAG, "loadSkin");
        SkinCompatManager.withoutActivity((Application) context.getApplicationContext()).addStrategy(new SkinCustomLoader()).addInflater(new SkinAppCompatViewInflater()).setSkinStatusBarColorEnable(false).setSkinWindowBackgroundEnable(false).setSkinAllActivityEnable(false).loadSkin("com.elex.ecg.chatui.skin", Integer.MAX_VALUE);
        AppCompatDelegate.setCompatVectorFromResourcesEnabled(true);
        sInit = true;
    }

    private static void checkUpdate(final Context context) {
        if (SwitchManager.hasInit()) {
            checkUpdateAfterInit(context);
        } else {
            SwitchManager.addSingleListener(new SwitchManager.Listener() { // from class: com.elex.ecg.chatui.skin.SkinManager.1
                @Override // com.elex.chatservice.gswitch.SwitchManager.Listener
                public void onBefore() {
                }

                @Override // com.elex.chatservice.gswitch.SwitchManager.Listener
                public void onAfter() {
                    SkinManager.checkUpdateAfterInit(context);
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void checkUpdateAfterInit(final Context context) {
        loadSkin(context);
        SkinInterface.Factory.create(URLManager.getInstance().getFuncURL(URLManager.SKIN_URL_PATH, URL)).checkUpdate(context, ChatManager.getAppId(), ChatManager.getUid(), new SkinInterface.Listener() { // from class: com.elex.ecg.chatui.skin.SkinManager.2
            @Override // com.elex.ecg.chatui.skin.SkinInterface.Listener
            public void onResult(boolean z) {
                if (z) {
                    SkinManager.loadSkin(context);
                }
            }
        });
    }
}
