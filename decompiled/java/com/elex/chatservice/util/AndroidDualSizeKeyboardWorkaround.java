package com.elex.chatservice.util;

import android.app.Activity;
import android.graphics.Rect;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;

/* JADX INFO: loaded from: classes3.dex */
public class AndroidDualSizeKeyboardWorkaround {
    private Activity activity;
    private ViewGroup.LayoutParams layoutParams;
    private int usableHeightPrevious;
    private View view;
    private int tmpHeight = 0;
    private int firstDifference = 0;
    private int secondDifference = 0;
    private int previousHeightDifference = 0;

    public static void assistView(View view, Activity activity) {
        new AndroidDualSizeKeyboardWorkaround(view, activity);
    }

    private AndroidDualSizeKeyboardWorkaround(View view, final Activity activity) {
        this.view = view;
        this.activity = activity;
        view.getViewTreeObserver().addOnGlobalLayoutListener(new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.util.AndroidDualSizeKeyboardWorkaround.1
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.util.AndroidDualSizeKeyboardWorkaround.1.1
                    @Override // java.lang.Runnable
                    public void run() {
                        try {
                            AndroidDualSizeKeyboardWorkaround.this.possiblyResizeChildOfContent();
                        } catch (Exception unused) {
                        }
                    }
                });
            }
        });
        this.layoutParams = view.getLayoutParams();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void possiblyResizeChildOfContent() {
        int i;
        int iComputeUsableHeight = computeUsableHeight();
        int height = this.view.getRootView().getHeight();
        this.view.getHeight();
        int i2 = height - iComputeUsableHeight;
        if (iComputeUsableHeight != this.usableHeightPrevious) {
            if (i2 > height / 4) {
                if (this.firstDifference == 0) {
                    this.firstDifference = i2;
                }
                if (this.secondDifference == 0 && (i = this.firstDifference) != 0 && i != i2) {
                    this.secondDifference = i2;
                }
                this.previousHeightDifference = i2;
            }
            this.usableHeightPrevious = iComputeUsableHeight;
        }
    }

    private int computeUsableHeight() {
        Rect rect = new Rect();
        this.view.getWindowVisibleDisplayFrame(rect);
        return rect.bottom - rect.top;
    }
}
