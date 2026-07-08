package com.elex.ecg.chatui.fragment;

import androidx.fragment.app.Fragment;
import com.elex.ecg.chatui.activity.ChatMainActivity;

/* JADX INFO: loaded from: classes3.dex */
public class ChatSecretSeaAreaTabFragment extends ChatTabFragment {
    private static final String TAG = "ChatSecretSeaAreaTabFragment";

    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public boolean isSecondEnter() {
        return false;
    }

    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public void switchActivity() {
    }

    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public void updateTabView() {
    }

    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public void setTabTip(ChatFragment chatFragment, int i) {
        if (ChatMainActivity.checkActivity(getActivity())) {
            ((ChatMainActivity) getActivity()).setTabTip(1000, i);
        }
    }

    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public Fragment newFirstInstance() {
        return ChatFragment.newInstance(1000);
    }

    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public Fragment newSecondInstance() {
        return ChatFragment.newInstance(1000);
    }
}
