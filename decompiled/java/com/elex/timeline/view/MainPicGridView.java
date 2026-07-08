package com.elex.timeline.view;

import android.content.Context;
import android.util.AttributeSet;
import android.view.MotionEvent;
import android.widget.GridView;

/* JADX INFO: loaded from: classes3.dex */
public class MainPicGridView extends GridView {
    public MainPicGridView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public MainPicGridView(Context context) {
        super(context);
    }

    public MainPicGridView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // android.view.ViewGroup, android.view.View
    public boolean dispatchTouchEvent(MotionEvent motionEvent) {
        if (motionEvent.getAction() == 2) {
            return true;
        }
        return super.dispatchTouchEvent(motionEvent);
    }
}
