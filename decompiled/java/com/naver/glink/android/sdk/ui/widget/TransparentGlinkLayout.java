package com.naver.glink.android.sdk.ui.widget;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.util.AttributeSet;
import android.view.MotionEvent;
import android.widget.RelativeLayout;

/* JADX INFO: loaded from: classes5.dex */
public class TransparentGlinkLayout extends RelativeLayout {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public static int f464a = 255;
    public static int b = 10;
    private int c;
    private Paint d;

    public TransparentGlinkLayout(Context context) {
        super(context);
        a();
    }

    public TransparentGlinkLayout(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        a();
    }

    public TransparentGlinkLayout(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        a();
    }

    private void a() {
        this.c = f464a;
        this.d = new Paint();
    }

    @Override // android.view.ViewGroup, android.view.View
    protected void dispatchDraw(Canvas canvas) {
        if (this.c != f464a) {
            canvas.saveLayerAlpha(0.0f, 0.0f, canvas.getWidth(), canvas.getHeight(), this.c, 4);
        } else {
            canvas.saveLayer(0.0f, 0.0f, 0.0f, 0.0f, this.d, 1);
        }
        super.dispatchDraw(canvas);
    }

    public void setWindowAlpha(int i) {
        this.c = i;
        if (i == f464a) {
            setEnabled(true);
            setClickable(true);
            setLongClickable(true);
        } else {
            setEnabled(false);
            setClickable(false);
            setLongClickable(false);
        }
        invalidate();
    }

    @Override // android.view.ViewGroup
    public boolean onInterceptTouchEvent(MotionEvent motionEvent) {
        return this.c != f464a;
    }
}
