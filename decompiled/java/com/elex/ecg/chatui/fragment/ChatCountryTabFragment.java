package com.elex.ecg.chatui.fragment;

import android.view.View;
import androidx.fragment.app.Fragment;
import androidx.fragment.app.FragmentActivity;
import com.elex.chatservice.model.LanguageManager;
import com.elex.ecg.chatui.activity.ChatMainActivity;
import com.elex.ecg.chatui.manager.ConversationManager;
import com.elex.ecg.chatui.viewmodel.impl.conversation.BattleItem;

/* JADX INFO: loaded from: classes3.dex */
public class ChatCountryTabFragment extends ChatTabFragment {
    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public void setTabTip(ChatFragment chatFragment, int i) {
        if (isCurrentFragment(chatFragment) && ChatMainActivity.checkActivity(getActivity())) {
            ((ChatMainActivity) getActivity()).setTabTip(1, i);
        }
    }

    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public Fragment newFirstInstance() {
        return ChatFragment.newInstance(1);
    }

    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public Fragment newSecondInstance() {
        return ChatFragment.newInstance(8);
    }

    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public boolean isSecondEnter() {
        FragmentActivity activity = getActivity();
        if (ChatMainActivity.checkActivity(activity)) {
            return ((ChatMainActivity) activity).isBattleEnter();
        }
        return false;
    }

    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public void updateTabView() {
        String battleTitle;
        boolean zHasBattleConversation = ConversationManager.getInstance().hasBattleConversation();
        this.mTabSubView.setVisibility(zHasBattleConversation ? 0 : 8);
        if (zHasBattleConversation) {
            if (isSecondEnter()) {
                battleTitle = LanguageManager.getLangByKey("105300");
            } else {
                battleTitle = BattleItem.getBattleTitle();
            }
            this.mTabSubView.setTitle(battleTitle);
            this.mTabSubView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.fragment.ChatCountryTabFragment$$ExternalSyntheticLambda0
                @Override // android.view.View.OnClickListener
                public final void onClick(View view) {
                    this.f$0.m338xe530678a(view);
                }
            });
        }
    }

    /* JADX INFO: renamed from: lambda$updateTabView$0$com-elex-ecg-chatui-fragment-ChatCountryTabFragment, reason: not valid java name */
    /* synthetic */ void m338xe530678a(View view) {
        enterSecond();
    }

    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public void switchActivity() {
        FragmentActivity activity = getActivity();
        if (ChatMainActivity.checkActivity(activity)) {
            ((ChatMainActivity) activity).enterBattle();
        }
    }
}
