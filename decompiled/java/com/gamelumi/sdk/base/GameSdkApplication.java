package com.gamelumi.sdk.base;

import android.app.Application;
import com.gamelumi.sdk.tools.SpUtil;

/* JADX INFO: loaded from: classes3.dex */
public class GameSdkApplication extends Application {
    private static Application sGameApp;

    @Override // android.app.Application
    public void onCreate() {
        super.onCreate();
        sGameApp = this;
        SpUtil.init(this);
    }

    public static Application getApplication() {
        return sGameApp;
    }

    public static void setApplication(Application application) {
        sGameApp = application;
    }
}
