package com.elex.chatservice.chatui.listener;

import android.app.Activity;
import com.elex.chatservice.model.MsgItem;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public class RedPackageWrapper {
    private final List<RedPackageListener> mListeners;

    private static class Instance {
        public static final RedPackageWrapper instance = new RedPackageWrapper();

        private Instance() {
        }
    }

    public static RedPackageWrapper getInstance() {
        return Instance.instance;
    }

    private RedPackageWrapper() {
        this.mListeners = new ArrayList();
    }

    public void onReceiveRedPackageInfo(int i, String str) {
        synchronized (this) {
            for (RedPackageListener redPackageListener : this.mListeners) {
                if (redPackageListener != null) {
                    redPackageListener.onReceiveRedPackageInfo(i, str);
                }
            }
        }
    }

    public void onReceiveRedPackageStatus(String str, int i) {
        synchronized (this) {
            for (RedPackageListener redPackageListener : this.mListeners) {
                if (redPackageListener != null) {
                    redPackageListener.onReceiveRedPackageStatus(str, i);
                }
            }
        }
    }

    public void showRedPackageDetail(Activity activity, MsgItem msgItem, String str) {
        synchronized (this) {
            for (RedPackageListener redPackageListener : this.mListeners) {
                if (redPackageListener != null) {
                    redPackageListener.showRedPackageDetail(activity, msgItem, str);
                }
            }
        }
    }

    public void registerListener(RedPackageListener redPackageListener) {
        if (redPackageListener != null) {
            synchronized (this) {
                this.mListeners.add(redPackageListener);
            }
        }
    }

    public void removeListener(RedPackageListener redPackageListener) {
        if (redPackageListener != null) {
            synchronized (this) {
                Iterator<RedPackageListener> it = this.mListeners.iterator();
                while (it.hasNext()) {
                    if (it.next() == redPackageListener) {
                        it.remove();
                    }
                }
            }
        }
    }
}
