package com.elex.chatservice.chatui.handler;

/* JADX INFO: loaded from: classes.dex */
public class HandlerManager {
    private static volatile HandlerManager sInstance;
    private RedPackageHandler mRedPackageHandler;

    public static HandlerManager getInstance() {
        if (sInstance == null) {
            synchronized (HandlerManager.class) {
                if (sInstance == null) {
                    sInstance = new HandlerManager();
                }
            }
        }
        return sInstance;
    }

    private HandlerManager() {
    }

    public void setRedPackageHandler(RedPackageHandler redPackageHandler) {
        this.mRedPackageHandler = redPackageHandler;
    }

    public RedPackageHandler getRedPackageHandler() {
        return this.mRedPackageHandler;
    }

    private void checkApi(Handler handler) {
        if (handler == null) {
            throw new IllegalArgumentException("handler not init");
        }
    }
}
