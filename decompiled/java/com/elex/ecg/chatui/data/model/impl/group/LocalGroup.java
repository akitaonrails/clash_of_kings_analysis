package com.elex.ecg.chatui.data.model.impl.group;

import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageManager;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class LocalGroup extends BaseGroup {
    @Override // com.elex.ecg.chatui.data.model.impl.group.BaseGroup, com.elex.ecg.chatui.data.model.IGroup
    public List<IFriend> getMembers() {
        return null;
    }

    @Override // com.elex.ecg.chatui.data.model.IGroup
    public int getType() {
        return 1;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.group.BaseGroup, com.elex.ecg.chatui.data.model.IGroup
    public boolean hasMember() {
        return false;
    }

    public LocalGroup() {
        this(null);
    }

    public LocalGroup(ChatChannel chatChannel) {
        super(chatChannel);
    }

    @Override // com.elex.ecg.chatui.data.model.impl.group.BaseGroup, com.elex.ecg.chatui.data.model.IGroup
    public String getGroupId() {
        return BaseConversation.ID_LOCAL;
    }

    @Override // com.elex.ecg.chatui.data.model.impl.group.BaseGroup, com.elex.ecg.chatui.data.model.IGroup
    public String getName() {
        return LanguageManager.getLangByKey("132280", LanguageManager.getOriginalLangByKey(ConfigManager.getInstance().gameLang));
    }
}
