package com.elex.timeline.view.fragment;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import androidx.viewpager.widget.ViewPager;
import com.elex.chatservice.model.LanguageManager;
import com.elex.timeline.R;
import com.elex.timeline.manager.FirebaseManager;
import com.elex.timeline.utils.TimeLineLanguageKeys;
import com.elex.timeline.view.IDataChange;
import com.elex.timeline.view.MainActivity;
import com.elex.timeline.view.MyTitleBar;
import com.elex.timeline.view.adapter.ViewPagerAdapter;
import com.google.android.material.tabs.TabLayout;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class MainFragment extends BaseFragment {
    private List<BaseFragment> fragments;
    private TabLayout tabLayout;
    private MyTitleBar titleBar;
    private ViewPager viewPager;

    @Override // com.elex.timeline.view.fragment.BaseFragment, androidx.fragment.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        return View.inflate(getContext(), R.layout.fragment_main, null);
    }

    @Override // androidx.fragment.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        this.tabLayout = (TabLayout) view.findViewById(R.id.tablayout);
        this.viewPager = (ViewPager) view.findViewById(R.id.viewpager);
        MyTitleBar myTitleBar = (MyTitleBar) view.findViewById(R.id.main_title_bar);
        this.titleBar = myTitleBar;
        myTitleBar.setLeftImageResource(R.drawable.back);
        this.titleBar.setRightImageResource(R.drawable.close);
        this.titleBar.setTitle(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_TOPIC_MAINPAGE));
        this.titleBar.setLeftClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.fragment.MainFragment.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                MainFragment.this.getActivity().finish();
            }
        });
        this.titleBar.setRightClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.fragment.MainFragment.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                MainFragment.this.getActivity().finish();
            }
        });
    }

    @Override // androidx.fragment.app.Fragment
    public void onActivityCreated(Bundle bundle) {
        TimelineFragment timelineFragmentNewInstance;
        super.onActivityCreated(bundle);
        this.fragments = new ArrayList(3);
        String[] strArr = new String[3];
        for (int i = 0; i < 3; i++) {
            if (i == 0) {
                timelineFragmentNewInstance = TimelineFragment.newInstance(TimelineFragment.SORT_TYPE_HOT);
                strArr[i] = LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_TOPIC_HOT);
            } else if (i == 1) {
                timelineFragmentNewInstance = TimelineFragment.newInstance(TimelineFragment.SORT_TYPE_LATEST);
                strArr[i] = LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_TOPIC_LATEST);
            } else if (i == 2) {
                timelineFragmentNewInstance = TimelineFragment.newInstance("createUid");
                strArr[i] = LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_FOLLOW);
            } else {
                timelineFragmentNewInstance = null;
            }
            this.fragments.add(timelineFragmentNewInstance);
            TabLayout tabLayout = this.tabLayout;
            tabLayout.addTab(tabLayout.newTab().setText(strArr[i]));
        }
        this.viewPager.setAdapter(new ViewPagerAdapter(getChildFragmentManager(), this.fragments, strArr));
        this.tabLayout.setupWithViewPager(this.viewPager);
        this.viewPager.addOnPageChangeListener(new ViewPager.OnPageChangeListener() { // from class: com.elex.timeline.view.fragment.MainFragment.3
            @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
            public void onPageScrollStateChanged(int i2) {
            }

            @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
            public void onPageScrolled(int i2, float f, int i3) {
                if ((MainFragment.this.fragments.get(i2) instanceof TimelineFragment) && (MainFragment.this.getActivity() instanceof MainActivity)) {
                    ((MainActivity) MainFragment.this.getActivity()).linearLayoutManager = ((TimelineFragment) MainFragment.this.fragments.get(i2)).linearLayoutManager;
                }
            }

            @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
            public void onPageSelected(int i2) {
                if ((MainFragment.this.fragments.get(i2) instanceof TimelineFragment) && (MainFragment.this.getActivity() instanceof MainActivity)) {
                    ((MainActivity) MainFragment.this.getActivity()).linearLayoutManager = ((TimelineFragment) MainFragment.this.fragments.get(i2)).linearLayoutManager;
                }
            }
        });
    }

    public void addCommentCallBack(final int i, String str) {
        FirebaseManager.getInstance(getActivity()).getTimelineCommentCountById(str, new IDataChange<Integer>() { // from class: com.elex.timeline.view.fragment.MainFragment.4
            @Override // com.elex.timeline.view.IDataChange
            public void OnFailed() {
            }

            @Override // com.elex.timeline.view.IDataChange
            public void OnSuccess(Integer num) {
                BaseFragment baseFragment = (BaseFragment) MainFragment.this.fragments.get(MainFragment.this.viewPager.getCurrentItem());
                if (baseFragment instanceof TimelineFragment) {
                    TimelineFragment timelineFragment = (TimelineFragment) baseFragment;
                    if (i > timelineFragment.mAdapter.getDatas().size() - 1) {
                        return;
                    }
                    timelineFragment.mAdapter.getDatas().get(i).setCommentCount(num.intValue());
                    timelineFragment.mAdapter.notifyItemChanged(i);
                }
            }
        });
    }
}
