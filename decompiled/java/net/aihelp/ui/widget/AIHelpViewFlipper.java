package net.aihelp.ui.widget;

import android.content.Context;
import android.util.AttributeSet;
import android.widget.ViewFlipper;

/* JADX INFO: loaded from: classes6.dex */
public class AIHelpViewFlipper extends ViewFlipper {
    public AIHelpViewFlipper(Context context) {
        super(context);
    }

    public AIHelpViewFlipper(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    @Override // android.widget.ViewFlipper, android.view.ViewGroup, android.view.View
    protected void onDetachedFromWindow() {
        try {
            super.onDetachedFromWindow();
        } catch (IllegalArgumentException unused) {
            stopFlipping();
        }
    }
}
