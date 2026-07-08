package com.gamelumi.sdk.tools.statusbar;

import android.app.Activity;
import android.content.Context;
import android.os.Build;
import android.util.Log;
import android.view.DisplayCutout;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.view.WindowInsets;
import android.view.WindowManager;
import com.gamelumi.sdk.tools.ScreenUtils;
import com.google.android.gms.location.places.Place;
import com.naver.glink.android.sdk.ui.write.a;

/* JADX INFO: loaded from: classes3.dex */
public class StatusBarCompatFactory {
    private static final StatusBarCompatFactory mInstance = new StatusBarCompatFactory();

    private StatusBarCompatFactory() {
    }

    public static StatusBarCompatFactory getInstance() {
        return mInstance;
    }

    public void setStatusBarImmerse(Activity activity, boolean z) {
        setStatusBarColor(activity, 0, z, true);
    }

    public void setStatusBarNoImmerse(Activity activity) {
        setStatusBarColor(activity, 0, true, false);
    }

    public void setStatusBarColor(Activity activity, int i, boolean z, boolean z2) {
        if (z2) {
            statusBarCompatImmerse(activity, i, z);
        } else {
            StatusBarCompat.setStatusBarColor(activity, i, z);
        }
    }

    private void statusBarCompatImmerse(Activity activity, int i, boolean z) {
        Window window = activity.getWindow();
        window.clearFlags(201326592);
        if (z) {
            window.getDecorView().setSystemUiVisibility(9472);
        } else {
            window.getDecorView().setSystemUiVisibility(a.f480a);
        }
        window.addFlags(Integer.MIN_VALUE);
        window.setStatusBarColor(i);
    }

    public void fullScreenCompatImmerse(Activity activity) {
        activity.requestWindowFeature(1);
        Window window = activity.getWindow();
        window.setFlags(1024, 1024);
        boolean zHasDisplayCutout = hasDisplayCutout(window);
        Log.d("StatusBar", "fullScreenCompatImmerse: hasDisplayCutout >>> " + zHasDisplayCutout);
        if (zHasDisplayCutout) {
            WindowManager.LayoutParams attributes = window.getAttributes();
            if (Build.VERSION.SDK_INT >= 28) {
                attributes.layoutInDisplayCutoutMode = 1;
            }
            window.setAttributes(attributes);
            window.getDecorView().setSystemUiVisibility(window.getDecorView().getSystemUiVisibility() | Place.TYPE_TRANSIT_STATION);
        }
    }

    private boolean hasDisplayCutout(Window window) {
        DisplayCutout displayCutout;
        WindowInsets rootWindowInsets = Build.VERSION.SDK_INT >= 23 ? window.getDecorView().getRootWindowInsets() : null;
        if (Build.VERSION.SDK_INT >= 28 && rootWindowInsets != null && (displayCutout = rootWindowInsets.getDisplayCutout()) != null && displayCutout.getBoundingRects() != null && displayCutout.getBoundingRects().size() > 0) {
            displayCutout.getSafeInsetTop();
        }
        return true;
    }

    public int heightForDisplayCutout(Activity activity) {
        int identifier = activity.getResources().getIdentifier("status_bar_height", "dimen", "android");
        if (identifier > 0) {
            return activity.getResources().getDimensionPixelSize(identifier);
        }
        return 96;
    }

    public static void setPaddingSmart(Context context, View view) {
        ViewGroup.LayoutParams layoutParams = view.getLayoutParams();
        if (layoutParams != null && layoutParams.height > 0) {
            layoutParams.height += ScreenUtils.getStatusBarHeight(context);
        }
        view.setPadding(view.getPaddingLeft(), view.getPaddingTop() + ScreenUtils.getStatusBarHeight(context), view.getPaddingRight(), view.getPaddingBottom());
    }

    public static void setMargin(Context context, View view) {
        ViewGroup.LayoutParams layoutParams = view.getLayoutParams();
        if (layoutParams instanceof ViewGroup.MarginLayoutParams) {
            ((ViewGroup.MarginLayoutParams) layoutParams).topMargin += ScreenUtils.getStatusBarHeight(context);
        }
        view.setLayoutParams(layoutParams);
    }
}
