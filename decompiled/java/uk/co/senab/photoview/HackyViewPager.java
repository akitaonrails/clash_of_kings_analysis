package uk.co.senab.photoview;

import android.content.Context;
import android.util.AttributeSet;
import android.view.MotionEvent;
import androidx.viewpager.widget.ViewPager;

/* JADX INFO: loaded from: classes7.dex */
public class HackyViewPager extends ViewPager {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private boolean f665a;

    public HackyViewPager(Context context) {
        super(context);
        this.f665a = false;
    }

    public HackyViewPager(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.f665a = false;
    }

    @Override // androidx.viewpager.widget.ViewPager, android.view.ViewGroup
    public boolean onInterceptTouchEvent(MotionEvent motionEvent) {
        if (!this.f665a) {
            try {
                return super.onInterceptTouchEvent(motionEvent);
            } catch (IllegalArgumentException e) {
                e.printStackTrace();
            }
        }
        return false;
    }

    @Override // androidx.viewpager.widget.ViewPager, android.view.View
    public boolean onTouchEvent(MotionEvent motionEvent) {
        return !this.f665a && super.onTouchEvent(motionEvent);
    }

    public void a() {
        this.f665a = !this.f665a;
    }

    public boolean b() {
        return this.f665a;
    }

    public void setLocked(boolean z) {
        this.f665a = z;
    }
}
