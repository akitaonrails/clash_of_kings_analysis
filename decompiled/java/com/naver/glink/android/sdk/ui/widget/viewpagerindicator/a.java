package com.naver.glink.android.sdk.ui.widget.viewpagerindicator;

import androidx.viewpager.widget.ViewPager;

/* JADX INFO: compiled from: PageIndicator.java */
/* JADX INFO: loaded from: classes5.dex */
public interface a extends ViewPager.OnPageChangeListener {
    void c();

    void setCurrentItem(int i);

    void setOnPageChangeListener(ViewPager.OnPageChangeListener onPageChangeListener);

    void setViewPager(ViewPager viewPager);

    void setViewPager(ViewPager viewPager, int i);
}
