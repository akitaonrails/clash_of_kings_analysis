package com.elex.ecg.chatui.data.model.impl.group;

import com.elex.chatservice.model.ChatChannel;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation;
import com.elex.ecg.chatui.language.LanguageManager;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class GlobalGroup extends BaseGroup {
    @Override // com.elex.ecg.chatui.data.model.impl.group.BaseGroup, com.elex.ecg.chatui.data.model.IGroup
    public List<IFriend> getMembers() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IGroup
    public int getType() {
        return 2;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.group.BaseGroup, com.elex.ecg.chatui.data.model.IGroup
    public boolean hasMember() {
        return false;
    }

    public GlobalGroup() {
        this(null);
    }

    public GlobalGroup(ChatChannel chatChannel) {
        super(chatChannel);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.group.BaseGroup, com.elex.ecg.chatui.data.model.IGroup
    public String getGroupId() {
        return BaseConversation.ID_GLOBAL;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.group.BaseGroup, com.elex.ecg.chatui.data.model.IGroup
    public String getName() {
        return LanguageManager.getLangKey("132281");
    }
}
