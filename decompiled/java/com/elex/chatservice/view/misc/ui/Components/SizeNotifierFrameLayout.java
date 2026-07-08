package com.elex.chatservice.view.misc.ui.Components;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Rect;
import android.graphics.drawable.ColorDrawable;
import android.graphics.drawable.Drawable;
import android.view.View;
import android.widget.FrameLayout;
import com.elex.chatservice.view.misc.messenger.AndroidUtilities;
import com.elex.chatservice.view.misc.messenger.FileLog;

/* JADX INFO: loaded from: classes3.dex */
public class SizeNotifierFrameLayout extends FrameLayout {
    private Drawable backgroundDrawable;
    private int bottomClip;
    private SizeNotifierFrameLayoutDelegate delegate;
    private int keyboardHeight;
    private Rect rect;

    public interface SizeNotifierFrameLayoutDelegate {
        void onSizeChanged(int i, boolean z);
    }

    public SizeNotifierFrameLayout(Context context) {
        super(context);
        this.rect = new Rect();
        setWillNotDraw(false);
    }

    public void setBackgroundImage(int i) {
        try {
            this.backgroundDrawable = getResources().getDrawable(i);
        } catch (Throwable th) {
            FileLog.e("tmessages", th);
        }
    }

    public void setBackgroundImage(Drawable drawable) {
        this.backgroundDrawable = drawable;
    }

    public Drawable getBackgroundImage() {
        return this.backgroundDrawable;
    }

    public void setDelegate(SizeNotifierFrameLayoutDelegate sizeNotifierFrameLayoutDelegate) {
        this.delegate = sizeNotifierFrameLayoutDelegate;
    }

    @Override // android.widget.FrameLayout, android.view.ViewGroup, android.view.View
    protected void onLayout(boolean z, int i, int i2, int i3, int i4) {
        super.onLayout(z, i, i2, i3, i4);
        notifyHeightChanged();
    }

    public int getKeyboardHeight() {
        View rootView = getRootView();
        getWindowVisibleDisplayFrame(this.rect);
        return ((rootView.getHeight() - (this.rect.top != 0 ? AndroidUtilities.statusBarHeight : 0)) - AndroidUtilities.getViewInset(rootView)) - (this.rect.bottom - this.rect.top);
    }

    public void notifyHeightChanged() {
        if (this.delegate != null) {
            this.keyboardHeight = getKeyboardHeight();
            final boolean z = AndroidUtilities.displaySize.x > AndroidUtilities.displaySize.y;
            post(new Runnable() { // from class: com.elex.chatservice.view.misc.ui.Components.SizeNotifierFrameLayout.1
                @Override // java.lang.Runnable
                public void run() {
                    if (SizeNotifierFrameLayout.this.delegate != null) {
                        SizeNotifierFrameLayout.this.delegate.onSizeChanged(SizeNotifierFrameLayout.this.keyboardHeight, z);
                    }
                }
            });
        }
    }

    public void setBottomClip(int i) {
        this.bottomClip = i;
    }

    @Override // android.view.View
    protected void onDraw(Canvas canvas) {
        Drawable drawable = this.backgroundDrawable;
        if (drawable != null) {
            if (drawable instanceof ColorDrawable) {
                if (this.bottomClip != 0) {
                    canvas.save();
                    canvas.clipRect(0, 0, getMeasuredWidth(), getMeasuredHeight() - this.bottomClip);
                }
                this.backgroundDrawable.setBounds(0, 0, getMeasuredWidth(), getMeasuredHeight());
                this.backgroundDrawable.draw(canvas);
                if (this.bottomClip != 0) {
                    canvas.restore();
                    return;
                }
                return;
            }
            float measuredWidth = getMeasuredWidth() / this.backgroundDrawable.getIntrinsicWidth();
            float measuredHeight = (getMeasuredHeight() + this.keyboardHeight) / this.backgroundDrawable.getIntrinsicHeight();
            if (measuredWidth < measuredHeight) {
                measuredWidth = measuredHeight;
            }
            int iCeil = (int) Math.ceil(this.backgroundDrawable.getIntrinsicWidth() * measuredWidth);
            int iCeil2 = (int) Math.ceil(this.backgroundDrawable.getIntrinsicHeight() * measuredWidth);
            int measuredWidth2 = (getMeasuredWidth() - iCeil) / 2;
            int measuredHeight2 = ((getMeasuredHeight() - iCeil2) + this.keyboardHeight) / 2;
            if (this.bottomClip != 0) {
                canvas.save();
                canvas.clipRect(0, 0, iCeil, getMeasuredHeight() - this.bottomClip);
            }
            this.backgroundDrawable.setBounds(measuredWidth2, measuredHeight2, iCeil + measuredWidth2, iCeil2 + measuredHeight2);
            this.backgroundDrawable.draw(canvas);
            if (this.bottomClip != 0) {
                canvas.restore();
                return;
            }
            return;
        }
        super.onDraw(canvas);
    }
}
