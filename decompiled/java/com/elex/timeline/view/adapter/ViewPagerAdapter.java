package com.elex.timeline.view.adapter;

import androidx.fragment.app.FragmentManager;
import androidx.fragment.app.FragmentStatePagerAdapter;
import com.elex.timeline.view.fragment.BaseFragment;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ViewPagerAdapter extends FragmentStatePagerAdapter {
    private List<BaseFragment> data;
    private String[] tabTitleArray;

    public ViewPagerAdapter(FragmentManager fragmentManager, List<BaseFragment> list) {
        super(fragmentManager);
        this.data = list;
    }

    public ViewPagerAdapter(FragmentManager fragmentManager, List<BaseFragment> list, String[] strArr) {
        super(fragmentManager);
        this.data = list;
        this.tabTitleArray = strArr;
    }

    @Override // androidx.viewpager.widget.PagerAdapter
    public int getCount() {
        return this.data.size();
    }

    @Override // androidx.fragment.app.FragmentStatePagerAdapter
    public BaseFragment getItem(int i) {
        return this.data.get(i);
    }

    @Override // androidx.viewpager.widget.PagerAdapter
    public CharSequence getPageTitle(int i) {
        String[] strArr = this.tabTitleArray;
        if (strArr == null) {
            return "";
        }
        return strArr[i];
    }
}
