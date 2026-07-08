package com.elex.ecg.chatui.adapter;

import android.R;
import android.content.Context;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;
import androidx.fragment.app.Fragment;
import androidx.fragment.app.FragmentManager;
import androidx.fragment.app.FragmentStatePagerAdapter;
import androidx.fragment.app.FragmentTransaction;
import androidx.viewpager.widget.ViewPager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.ecg.chatui.fragment.BaseFragment;
import com.elex.ecg.chatui.widget.ChatTabLayout;
import java.util.concurrent.CopyOnWriteArrayList;

/* JADX INFO: loaded from: classes3.dex */
public class ChatMainStatePagerAdapter extends FragmentStatePagerAdapter {
    private static final String TAG = "ChatMainStatePagerAdapter";
    Context context;
    private final CopyOnWriteArrayList<Integer> mConversationTypes;
    private final CopyOnWriteArrayList<BaseFragment> mFragmentList;
    private final CopyOnWriteArrayList<String> mFragmentTitleList;
    ChatTabLayout tabLayout;
    ViewPager viewPager;

    @Override // androidx.viewpager.widget.PagerAdapter
    public int getItemPosition(Object obj) {
        return -2;
    }

    public ChatMainStatePagerAdapter(FragmentManager fragmentManager, Context context, ViewPager viewPager, ChatTabLayout chatTabLayout) {
        super(fragmentManager);
        this.mFragmentList = new CopyOnWriteArrayList<>();
        this.mConversationTypes = new CopyOnWriteArrayList<>();
        this.mFragmentTitleList = new CopyOnWriteArrayList<>();
        this.context = context;
        this.viewPager = viewPager;
        this.tabLayout = chatTabLayout;
    }

    @Override // androidx.fragment.app.FragmentStatePagerAdapter
    public BaseFragment getItem(int i) {
        return this.mFragmentList.get(i);
    }

    @Override // androidx.viewpager.widget.PagerAdapter
    public int getCount() {
        return this.mFragmentList.size();
    }

    public void addFrag(BaseFragment baseFragment, int i, String str) {
        if (this.mFragmentList.contains(baseFragment)) {
            return;
        }
        this.mFragmentList.add(baseFragment);
        this.mFragmentTitleList.add(i + "__" + str);
        this.mConversationTypes.add(Integer.valueOf(i));
    }

    public synchronized void removeFrag(int i) {
        removeTab(i);
        BaseFragment baseFragment = this.mFragmentList.get(i);
        this.mFragmentList.remove(baseFragment);
        this.mFragmentTitleList.remove(i);
        this.mConversationTypes.remove(i);
        destroyFragmentView(this.viewPager, i, baseFragment);
        notifyDataSetChanged();
    }

    public View getTabView(int i) {
        TextView textView = new TextView(this.context);
        textView.setText(getPageTitle(i));
        textView.setTextColor(this.context.getResources().getColor(R.color.background_light));
        return textView;
    }

    public void destroyFragmentView(ViewGroup viewGroup, int i, Object obj) {
        Fragment fragment = (BaseFragment) obj;
        FragmentManager fragmentManager = fragment.getFragmentManager();
        if (fragmentManager == null) {
            SDKLog.d(TAG, "destroyFragmentView FragmentManager is null");
            return;
        }
        FragmentTransaction fragmentTransactionBeginTransaction = fragmentManager.beginTransaction();
        fragmentTransactionBeginTransaction.remove(fragment);
        fragmentTransactionBeginTransaction.commit();
    }

    public void removeTab(int i) {
        if (this.tabLayout.getChildCount() > 0) {
            this.tabLayout.removeTabAt(i);
        }
    }

    @Override // androidx.viewpager.widget.PagerAdapter
    public CharSequence getPageTitle(int i) {
        try {
            return this.mFragmentTitleList.get(i).split("__")[1];
        } catch (Exception unused) {
            return this.mFragmentTitleList.get(i);
        }
    }

    public void onPageSelected(int i) {
        for (int i2 = 0; i2 < this.mFragmentList.size(); i2++) {
            if (i2 != i) {
                getItem(i).hideExpandView();
            }
        }
    }

    public void onChoice(int i, boolean z) {
        getItem(i).onChoice(z);
    }

    public boolean isSoftKeyBoardShow(int i) {
        return getItem(i).isSoftKeyBoardShow();
    }

    public void updateTabLayout(int i, int i2, int i3) {
        String str;
        int iIndexOf = this.mConversationTypes.indexOf(Integer.valueOf(i));
        if (iIndexOf < 0) {
            return;
        }
        if (i2 == 1) {
            this.tabLayout.setIndicate(iIndexOf, i3 > 0);
            return;
        }
        if (i2 == 2) {
            if (i3 > 99) {
                str = "99+";
            } else {
                str = i3 + "";
            }
            this.tabLayout.setIndicate(iIndexOf, str, i3 > 0);
            return;
        }
        this.tabLayout.setIndicate(iIndexOf, false);
    }

    public int getPositionByConversationType(int i) {
        if (this.mConversationTypes.contains(Integer.valueOf(i))) {
            return this.mConversationTypes.indexOf(Integer.valueOf(i));
        }
        return 0;
    }

    public int getConversationTypeByPosition(int i) {
        return this.mConversationTypes.get(i).intValue();
    }

    public String[] getTitles() {
        return (String[]) this.mFragmentTitleList.toArray(new String[0]);
    }

    public void updateTitle(int i, String str) {
        String str2 = i + "__";
        String str3 = i + "__" + str;
        for (int i2 = 0; i2 < this.mFragmentTitleList.size(); i2++) {
            String str4 = this.mFragmentTitleList.get(i2);
            if (str4 != null && str4.startsWith(str2)) {
                this.mFragmentTitleList.set(i2, str3);
                return;
            }
        }
    }
}
