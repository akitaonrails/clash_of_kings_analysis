package com.elex.chatservice.util.emoji;

import android.content.Context;
import android.util.AttributeSet;
import android.view.MotionEvent;
import androidx.viewpager.widget.ViewPager;

/* JADX INFO: loaded from: classes3.dex */
public class EmojiNoMoveViewPager extends ViewPager {
    private boolean mDisableSroll;

    public EmojiNoMoveViewPager(Context context) {
        super(context);
        this.mDisableSroll = true;
    }

    public EmojiNoMoveViewPager(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mDisableSroll = true;
    }

    public void setDisableScroll(boolean z) {
        this.mDisableSroll = z;
    }

    @Override // androidx.viewpager.widget.ViewPager, android.view.ViewGroup
    public boolean onInterceptTouchEvent(MotionEvent motionEvent) {
        if (this.mDisableSroll) {
            return false;
        }
        return super.onInterceptTouchEvent(motionEvent);
    }

    @Override // androidx.viewpager.widget.ViewPager, android.view.View
    public boolean onTouchEvent(MotionEvent motionEvent) {
        if (this.mDisableSroll) {
            return false;
        }
        return super.onTouchEvent(motionEvent);
    }
}
