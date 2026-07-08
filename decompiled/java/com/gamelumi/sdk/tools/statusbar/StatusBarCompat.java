package com.gamelumi.sdk.tools.statusbar;

import android.R;
import android.app.Activity;
import android.os.Build;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;

/* JADX INFO: loaded from: classes3.dex */
class StatusBarCompat {
    private static final IStatusBar IMPL;

    StatusBarCompat() {
    }

    static {
        if ("huawei p7-l07".equals(Build.MODEL.toLowerCase())) {
            IMPL = new StatusBarKitkatImpl();
        } else {
            IMPL = new StatusBarMImpl();
        }
    }

    static void setStatusBarColor(Activity activity, int i, boolean z) {
        Window window = activity.getWindow();
        if ((window.getAttributes().flags & 1024) > 0) {
            return;
        }
        IMPL.setStatusBarColor(window, i, z);
    }

    static void setFitsSystemWindows(Window window, boolean z) {
        View childAt = ((ViewGroup) window.findViewById(R.id.content)).getChildAt(0);
        if (childAt != null) {
            childAt.setFitsSystemWindows(z);
        }
    }
}
