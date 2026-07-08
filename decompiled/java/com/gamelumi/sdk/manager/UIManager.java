package com.gamelumi.sdk.manager;

import android.app.Activity;
import java.util.concurrent.CopyOnWriteArrayList;

/* JADX INFO: loaded from: classes3.dex */
public class UIManager {
    private final CopyOnWriteArrayList<Activity> mActivities;

    private UIManager() {
        this.mActivities = new CopyOnWriteArrayList<>();
    }

    private static class Holder {
        private static volatile UIManager mInstance = new UIManager();

        private Holder() {
        }
    }

    public static UIManager build() {
        return Holder.mInstance;
    }

    public void attach(Activity activity) {
        this.mActivities.add(activity);
    }

    public synchronized void detach(Activity activity) {
        int size = this.mActivities.size();
        int i = 0;
        while (i < size) {
            if (this.mActivities.get(i) == activity) {
                this.mActivities.remove(i);
                size--;
                i--;
            }
            i++;
        }
    }

    public void finish(Class<? extends Activity> cls) {
        for (int i = 0; i < this.mActivities.size(); i++) {
            Activity activity = this.mActivities.get(i);
            if (activity.getClass().getCanonicalName().equals(cls.getCanonicalName())) {
                activity.finish();
                return;
            }
        }
    }

    public void exit() {
        int size = this.mActivities.size();
        for (int i = 0; i < size; i++) {
            this.mActivities.get(i).finish();
        }
    }

    public Activity getCurrentActivity() {
        return this.mActivities.get(r0.size() - 1);
    }
}
