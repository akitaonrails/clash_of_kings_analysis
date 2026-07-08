package com.gamelumi.sdk.tools.statusbar;

import android.R;
import android.view.View;
import android.view.Window;

/* JADX INFO: loaded from: classes3.dex */
class StatusBarMImpl implements IStatusBar {
    StatusBarMImpl() {
    }

    @Override // com.gamelumi.sdk.tools.statusbar.IStatusBar
    public void setStatusBarColor(Window window, int i, boolean z) {
        window.clearFlags(67108864);
        window.addFlags(Integer.MIN_VALUE);
        window.setStatusBarColor(i);
        View decorView = window.getDecorView();
        int systemUiVisibility = decorView.getSystemUiVisibility();
        decorView.setSystemUiVisibility(z ? systemUiVisibility | 8192 : systemUiVisibility & (-8193));
        View viewFindViewById = window.findViewById(R.id.content);
        if (viewFindViewById != null) {
            try {
                viewFindViewById.setForeground(null);
            } catch (Error e) {
                e.printStackTrace();
            }
        }
    }
}
