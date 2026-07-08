package com.naver.glink.android.sdk.ui.widget;

import android.content.Context;
import android.util.AttributeSet;
import android.view.MotionEvent;
import android.view.View;
import android.widget.RelativeLayout;
import java.util.ArrayList;

/* JADX INFO: loaded from: classes5.dex */
public class TouchInterceptLayout extends RelativeLayout {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private ArrayList<View> f463a;
    private boolean b;

    public TouchInterceptLayout(Context context) {
        super(context);
        a();
    }

    public TouchInterceptLayout(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        a();
    }

    public TouchInterceptLayout(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        a();
    }

    public TouchInterceptLayout(Context context, AttributeSet attributeSet, int i, int i2) {
        super(context, attributeSet, i, i2);
        a();
    }

    private void a() {
        this.f463a = new ArrayList<>();
    }

    @Override // android.view.ViewGroup, android.view.View
    public boolean dispatchTouchEvent(MotionEvent motionEvent) {
        return super.dispatchTouchEvent(motionEvent);
    }

    @Override // android.view.ViewGroup
    public boolean onInterceptTouchEvent(MotionEvent motionEvent) {
        if (!this.b) {
            return false;
        }
        for (int i = 0; i < this.f463a.size(); i++) {
            if (a(this.f463a.get(i), (int) motionEvent.getX(), (int) motionEvent.getY())) {
                return false;
            }
        }
        return true;
    }

    public void setInterceptable(boolean z) {
        this.b = z;
    }

    private boolean a(View view, int i, int i2) {
        int i3;
        int[] iArr = new int[2];
        view.getLocationOnScreen(iArr);
        int i4 = iArr[0];
        return i >= i4 && i <= i4 + view.getWidth() && i2 >= (i3 = iArr[1]) && i2 <= i3 + view.getHeight();
    }

    public void a(View view) {
        if (this.f463a.contains(view)) {
            return;
        }
        this.f463a.add(view);
    }

    public void b(View view) {
        this.f463a.remove(view);
    }

    @Override // android.view.ViewGroup, android.view.View
    protected void onDetachedFromWindow() {
        for (int i = 0; i < this.f463a.size(); i++) {
            this.f463a.remove(i);
        }
        super.onDetachedFromWindow();
    }
}
