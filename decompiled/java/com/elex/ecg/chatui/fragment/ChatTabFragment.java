package com.elex.ecg.chatui.fragment;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import androidx.fragment.app.Fragment;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.ecg.chatui.activity.ChatMainActivity;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.widget.TabSubLayout;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public abstract class ChatTabFragment extends BaseFragment {
    private static final String CURRENT_TAB = "current_tab";
    private static final String FIRST = "tab_first";
    private static final String SECOND = "tab_second";
    private static final int TAB_FIRST = 0;
    private static final int TAB_SECOND = 1;
    private static final String TAG = "ChatTabFragment";
    protected int mCurrentTab;
    protected Fragment[] mFragments;
    protected TabSubLayout mTabSubView;

    public abstract boolean isSecondEnter();

    public abstract Fragment newFirstInstance();

    public abstract Fragment newSecondInstance();

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    protected void onFragmentCreate(Bundle bundle) {
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    protected void onInitData() {
    }

    public abstract void setTabTip(ChatFragment chatFragment, int i);

    public abstract void switchActivity();

    public abstract void updateTabView();

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        super.onCreateView(layoutInflater, viewGroup, bundle);
        View viewInflate = layoutInflater.inflate(R.layout.ecg_chatui_fragment_chat_tab, viewGroup, false);
        this.mTabSubView = (TabSubLayout) viewInflate.findViewById(R.id.ecg_chatui_tab_sub_layout);
        return viewInflate;
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        initFragment(bundle);
        updateTabView();
    }

    @Override // androidx.fragment.app.Fragment
    public void onSaveInstanceState(Bundle bundle) {
        super.onSaveInstanceState(bundle);
        bundle.putInt(CURRENT_TAB, this.mCurrentTab);
    }

    private Fragment getCurrentFragment() {
        Fragment[] fragmentArr = this.mFragments;
        if (fragmentArr == null) {
            return null;
        }
        int length = fragmentArr.length;
        int i = this.mCurrentTab;
        if (length > i) {
            return fragmentArr[i];
        }
        return null;
    }

    protected boolean isCurrentFragment(ChatFragment chatFragment) {
        return chatFragment != null && chatFragment == getCurrentFragment();
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public void setUserVisibleHint(boolean z) {
        super.setUserVisibleHint(z);
        Fragment currentFragment = getCurrentFragment();
        if (currentFragment != null) {
            currentFragment.setUserVisibleHint(z);
        }
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    protected void onQueryData() {
        Fragment currentFragment = getCurrentFragment();
        if (currentFragment == null || !(currentFragment instanceof BaseFragment)) {
            return;
        }
        ((BaseFragment) currentFragment).onQueryData();
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    public void hideExpandView() {
        super.hideExpandView();
        Fragment currentFragment = getCurrentFragment();
        if (currentFragment == null || !(currentFragment instanceof BaseFragment)) {
            return;
        }
        ((BaseFragment) currentFragment).hideExpandView();
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    public void recordState() {
        super.recordState();
        Fragment currentFragment = getCurrentFragment();
        if (currentFragment == null || !(currentFragment instanceof BaseFragment)) {
            return;
        }
        ((BaseFragment) currentFragment).recordState();
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    public void clearState() {
        super.clearState();
        Fragment currentFragment = getCurrentFragment();
        if (currentFragment == null || !(currentFragment instanceof BaseFragment)) {
            return;
        }
        ((BaseFragment) currentFragment).clearState();
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    public void onChoice(boolean z) {
        Fragment currentFragment = getCurrentFragment();
        if (currentFragment == null || !(currentFragment instanceof BaseFragment)) {
            return;
        }
        ((BaseFragment) currentFragment).onChoice(z);
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    public boolean isSoftKeyBoardShow() {
        Fragment currentFragment = getCurrentFragment();
        if (currentFragment == null || !(currentFragment instanceof BaseFragment)) {
            return false;
        }
        return ((BaseFragment) currentFragment).isSoftKeyBoardShow();
    }

    public void showUnhandledRedPackageTip(ChatFragment chatFragment, boolean z, View.OnClickListener onClickListener) {
        SDKLog.d(TAG, "showUnhandledRedPackageTip visibility:" + z);
        if (chatFragment != null && chatFragment == this.mFragments[this.mCurrentTab] && ChatMainActivity.checkActivity(getActivity())) {
            ((ChatMainActivity) getActivity()).showUnhandledRedPackageTip(z, onClickListener);
        }
    }

    public void setCreateGroupEnable(ChatFragment chatFragment, boolean z) {
        SDKLog.d(TAG, "setCreateGroupEnable enable:" + z);
        if (chatFragment != null && chatFragment == this.mFragments[this.mCurrentTab] && ChatMainActivity.checkActivity(getActivity())) {
            ((ChatMainActivity) getActivity()).setCreateGroupEnable(z);
        }
    }

    public void setCountryNoticeEnable(ChatFragment chatFragment, boolean z) {
        SDKLog.d(TAG, "setCountryNoticeEnable enable:" + z);
        if (chatFragment != null && chatFragment == this.mFragments[this.mCurrentTab] && ChatMainActivity.checkActivity(getActivity())) {
            ((ChatMainActivity) getActivity()).setCountryNoticeEnable(z);
        }
    }

    public void setAllianceNoticeEnable(ChatFragment chatFragment, boolean z) {
        SDKLog.d(TAG, "setAllianceNoticeEnable enable:" + z);
        if (chatFragment != null && chatFragment == this.mFragments[this.mCurrentTab] && ChatMainActivity.checkActivity(getActivity())) {
            ((ChatMainActivity) getActivity()).setAllianceNoticeEnable(z);
        }
    }

    public void onGroupMemberChoice(ChatFragment chatFragment, List<String> list) {
        SDKLog.d(TAG, "onGroupMemberChoice");
        if (chatFragment != null && chatFragment == this.mFragments[this.mCurrentTab] && ChatMainActivity.checkActivity(getActivity())) {
            ((ChatMainActivity) getActivity()).onGroupMemberChoice(list);
        }
    }

    private void initFragment(Bundle bundle) {
        Fragment fragmentFindFragmentByTag;
        Fragment fragmentFindFragmentByTag2;
        SDKLog.d(TAG, "initFragment");
        if (bundle == null) {
            fragmentFindFragmentByTag = newFirstInstance();
            fragmentFindFragmentByTag2 = newSecondInstance();
            getChildFragmentManager().beginTransaction().add(R.id.ecg_chatui_chat_tab_container, fragmentFindFragmentByTag, FIRST).add(R.id.ecg_chatui_chat_tab_container, fragmentFindFragmentByTag2, SECOND).commit();
        } else {
            this.mCurrentTab = bundle.getInt(CURRENT_TAB, 0);
            fragmentFindFragmentByTag = getChildFragmentManager().findFragmentByTag(FIRST);
            fragmentFindFragmentByTag2 = getChildFragmentManager().findFragmentByTag(SECOND);
        }
        this.mFragments = new Fragment[]{fragmentFindFragmentByTag, fragmentFindFragmentByTag2};
        switchFragment();
    }

    public void enterSecond() {
        switchActivity();
        switchFragment();
        updateTabView();
    }

    private void switchFragment() {
        SDKLog.d(TAG, "switchFragment");
        boolean zIsSecondEnter = isSecondEnter();
        int i = !zIsSecondEnter ? 1 : 0;
        this.mCurrentTab = zIsSecondEnter ? 1 : 0;
        getChildFragmentManager().beginTransaction().hide(this.mFragments[i]).show(this.mFragments[zIsSecondEnter ? 1 : 0]).commit();
    }

    public static ChatTabFragment newInstance(int i) {
        return newInstance(null, i);
    }

    public static ChatTabFragment newInstance(String str, int i) {
        ChatTabFragment chatBattleCampFragment;
        if (1 == i) {
            chatBattleCampFragment = new ChatCountryTabFragment();
        } else if (2 == i) {
            chatBattleCampFragment = new ChatAllianceTabFragment();
        } else if (1000 == i) {
            chatBattleCampFragment = new ChatSecretSeaAreaTabFragment();
        } else if (1001 == i) {
            chatBattleCampFragment = new ChatSectForceTabFragment();
        } else if (1002 == i) {
            chatBattleCampFragment = new ChatBattleChatFragment();
        } else {
            chatBattleCampFragment = 1003 == i ? new ChatBattleCampFragment() : null;
        }
        Bundle bundle = new Bundle();
        bundle.putString("conversation_id", str);
        bundle.putInt("conversation_type", i);
        if (chatBattleCampFragment != null) {
            chatBattleCampFragment.setArguments(bundle);
        }
        return chatBattleCampFragment;
    }
}
