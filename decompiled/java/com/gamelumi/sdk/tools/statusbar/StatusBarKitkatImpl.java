package com.gamelumi.sdk.tools.statusbar;

import android.content.Context;
import android.content.res.Resources;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.widget.FrameLayout;

/* JADX INFO: loaded from: classes3.dex */
class StatusBarKitkatImpl implements IStatusBar {
    StatusBarKitkatImpl() {
    }

    @Override // com.gamelumi.sdk.tools.statusbar.IStatusBar
    public void setStatusBarColor(Window window, int i, boolean z) {
        window.addFlags(201326592);
        ViewGroup viewGroup = (ViewGroup) window.getDecorView();
        View view = new View(window.getContext());
        FrameLayout.LayoutParams layoutParams = new FrameLayout.LayoutParams(-1, getStatusBarHeight(window.getContext()));
        layoutParams.gravity = 48;
        view.setLayoutParams(layoutParams);
        view.setBackgroundColor(i);
        viewGroup.addView(view);
        StatusBarCompat.setFitsSystemWindows(window, true);
        StatusBarCompatFlavorRom.setLightStatusBar(window, z);
    }

    private static int getStatusBarHeight(Context context) {
        Resources resources = context.getResources();
        int identifier = resources.getIdentifier("status_bar_height", "dimen", "android");
        if (identifier > 0) {
            return resources.getDimensionPixelSize(identifier);
        }
        return 0;
    }
}
