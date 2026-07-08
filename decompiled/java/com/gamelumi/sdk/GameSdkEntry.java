package com.gamelumi.sdk;

import android.app.Application;
import android.content.Context;
import android.content.Intent;
import com.gamelumi.sdk.base.GameSdkApplication;
import com.gamelumi.sdk.config.GameConfig;
import com.gamelumi.sdk.config.StatusCode;
import com.gamelumi.sdk.interf.Delegate;
import com.gamelumi.sdk.interf.OnSdkInitListener;
import com.gamelumi.sdk.interf.OnSdkLoginListener;
import com.gamelumi.sdk.interf.OnSdkPayListener;
import com.gamelumi.sdk.manager.UIManager;
import com.gamelumi.sdk.manager.UserManager;
import com.gamelumi.sdk.mvp.model.PayParams;
import com.gamelumi.sdk.mvp.model.RoleInfo;
import com.gamelumi.sdk.tools.Logger;
import com.gamelumi.sdk.tools.SpUtil;
import com.gamelumi.sdk.ui.GameBillingActivity;
import com.gamelumi.sdk.ui.UIHelper;

/* JADX INFO: loaded from: classes3.dex */
public class GameSdkEntry {
    private static boolean hasInitialized;

    private GameSdkEntry() {
    }

    public static void init(Application application, GameConfig gameConfig, OnSdkInitListener onSdkInitListener) {
        GameSdkApplication.setApplication(application);
        Logger.setMode(gameConfig.debug);
        boolean zInit = SpUtil.init(application);
        hasInitialized = zInit;
        if (zInit) {
            SpUtil.persistConfig(gameConfig);
        }
        if (onSdkInitListener != null) {
            if (hasInitialized) {
                onSdkInitListener.onSdkInit(StatusCode.STATUS_CODE_SUCCESS);
            } else {
                onSdkInitListener.onSdkInit(StatusCode.STATUS_CODE_PARAMS_INVALID);
            }
        }
    }

    public static boolean hasInitialized() {
        return hasInitialized;
    }

    public static void login(Context context, OnSdkLoginListener onSdkLoginListener) {
        if (hasInitialized) {
            Delegate.loginCallback = onSdkLoginListener;
            UIHelper.startMemberLogin(context);
        } else {
            onSdkLoginListener.onFailure(StatusCode.STATUS_CODE_NOT_INITIALIZED, "You haven't initialized yet ..");
        }
    }

    public static void pay(Context context, PayParams payParams, OnSdkPayListener onSdkPayListener) {
        if (hasInitialized) {
            context.startActivity(new Intent(context, (Class<?>) GameBillingActivity.class));
        } else {
            onSdkPayListener.onFailure(StatusCode.STATUS_CODE_NOT_INITIALIZED, "You haven't initialized yet ..");
        }
    }

    public static void setRoleInfo(RoleInfo roleInfo) {
        Logger.i("submit Player Information");
    }

    public static boolean logout() {
        Logger.i("Game Sdk logout start ...");
        return UserManager.logout();
    }

    public static boolean exit() {
        Logger.i("Game Sdk exit start ...");
        UIManager.build().exit();
        return true;
    }
}
