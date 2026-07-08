package com.elex.chatservice.model;

import com.elex.chatservice.util.ChannelUtils;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class BlackListChannelListItem extends ChannelListItem {
    private String channelId;
    private int channelType;

    @Override // com.elex.chatservice.model.ChannelListItem
    public long getChannelTime() {
        return Long.MAX_VALUE;
    }

    public BlackListChannelListItem(String str, int i) {
        this.channelId = str;
        this.channelType = i;
    }

    public String getChannelId() {
        return this.channelId;
    }

    public int getChannelType() {
        return this.channelType;
    }

    @Override // com.elex.chatservice.model.ChannelListItem
    public boolean isUnread() {
        List<ChatChannel> allUnreadMsgChannels = ChannelUtils.getAllUnreadMsgChannels(this.channelId, true);
        return (allUnreadMsgChannels == null || allUnreadMsgChannels.isEmpty()) ? false : true;
    }
}
