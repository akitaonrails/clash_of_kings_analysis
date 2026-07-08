package com.elex.ecg.chatui.viewmodel.impl.conversation;

import android.text.Spannable;
import android.text.SpannableString;
import android.text.TextUtils;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.TeamInfo;
import com.elex.ecg.chatui.data.model.IConversation;

/* JADX INFO: loaded from: classes3.dex */
public class WorldChpTeamItem extends BaseConversationItem {
    public WorldChpTeamItem(IConversation iConversation) {
        super(iConversation);
    }

    public WorldChpTeamItem(IConversation iConversation, boolean z) {
        super(iConversation, z);
    }

    @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IConversationView
    public Spannable getTitle() {
        return new SpannableString(getWorldChpTeamTitle());
    }

    public static String getWorldChpTeamTitle() {
        TeamInfo teamInfo = ChatServiceController.getTeamInfo();
        if (teamInfo != null && teamInfo.isTeamMode() && !TextUtils.isEmpty(teamInfo.getName())) {
            return LanguageManager.getLangByKey(LanguageKeys.KEY_WORLD_CHAMPIONSHIP_TEAM, teamInfo.getName());
        }
        return "";
    }
}
