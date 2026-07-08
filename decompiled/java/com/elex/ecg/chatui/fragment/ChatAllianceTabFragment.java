package com.elex.ecg.chatui.fragment;

import android.view.View;
import androidx.fragment.app.Fragment;
import androidx.fragment.app.FragmentActivity;
import com.elex.chatservice.model.LanguageManager;
import com.elex.ecg.chatui.activity.ChatMainActivity;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.manager.ConversationManager;
import com.elex.ecg.chatui.viewmodel.impl.conversation.WorldChpTeamItem;

/* JADX INFO: loaded from: classes3.dex */
public class ChatAllianceTabFragment extends ChatTabFragment {
    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public void setTabTip(ChatFragment chatFragment, int i) {
        if (isCurrentFragment(chatFragment) && ChatMainActivity.checkActivity(getActivity())) {
            ((ChatMainActivity) getActivity()).setTabTip(2, i);
        }
    }

    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public Fragment newFirstInstance() {
        return ChatFragment.newInstance(2);
    }

    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public Fragment newSecondInstance() {
        return ChatFragment.newInstance(10);
    }

    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public boolean isSecondEnter() {
        FragmentActivity activity = getActivity();
        if (ChatMainActivity.checkActivity(activity)) {
            return ((ChatMainActivity) activity).isWorldChpTeamEnter();
        }
        return false;
    }

    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public void updateTabView() {
        String worldChpTeamTitle;
        boolean zHasWorldChpTeamConversation = ConversationManager.getInstance().hasWorldChpTeamConversation();
        this.mTabSubView.setVisibility(zHasWorldChpTeamConversation ? 0 : 8);
        if (zHasWorldChpTeamConversation) {
            if (isSecondEnter()) {
                worldChpTeamTitle = LanguageManager.getLangByKey(LanguageKey.KEY_ALLIANCE);
            } else {
                worldChpTeamTitle = WorldChpTeamItem.getWorldChpTeamTitle();
            }
            this.mTabSubView.setTitle(worldChpTeamTitle);
            this.mTabSubView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.fragment.ChatAllianceTabFragment$$ExternalSyntheticLambda0
                @Override // android.view.View.OnClickListener
                public final void onClick(View view) {
                    this.f$0.m337xbc6717b3(view);
                }
            });
        }
    }

    /* JADX INFO: renamed from: lambda$updateTabView$0$com-elex-ecg-chatui-fragment-ChatAllianceTabFragment, reason: not valid java name */
    /* synthetic */ void m337xbc6717b3(View view) {
        enterSecond();
    }

    @Override // com.elex.ecg.chatui.fragment.ChatTabFragment
    public void switchActivity() {
        FragmentActivity activity = getActivity();
        if (ChatMainActivity.checkActivity(activity)) {
            ((ChatMainActivity) activity).enterWorldChpTeam();
        }
    }
}
