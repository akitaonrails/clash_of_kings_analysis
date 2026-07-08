package com.elex.chatservice.model.db;

import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.UserManager;

/* JADX INFO: loaded from: classes3.dex */
public class GetNewMsgParam {
    public String channelId;
    public int channelType;
    public String chatTableName;
    public int dbMaxSeqId;

    public String getChannelId() {
        return "";
    }

    public String getChannelType() {
        if (this.chatTableName.equals(ChannelManager.getInstance().getCountryChannel().getChatTable().getTableNameAndCreate())) {
            this.channelId = ChannelManager.getInstance().getCountryChannel().getChatTable().channelID;
            this.channelType = ChannelManager.getInstance().getCountryChannel().channelType;
            return "";
        }
        if (UserManager.getInstance().isCurrentUserInAlliance() && this.chatTableName.equals(ChannelManager.getInstance().getAllianceChannel().getChatTable().getTableNameAndCreate())) {
            this.channelId = ChannelManager.getInstance().getAllianceChannel().getChatTable().channelID;
            this.channelType = ChannelManager.getInstance().getAllianceChannel().channelType;
            return "";
        }
        return "";
    }
}
