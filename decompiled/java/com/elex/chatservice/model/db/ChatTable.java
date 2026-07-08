package com.elex.chatservice.model.db;

import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.util.ChannelUtils;
import com.elex.chatservice.util.CrossServiceChatHelper;
import com.elex.chatservice.util.MathUtil;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ChatTable {
    public String channelID;
    public int channelType;

    public ChatTable(String str, int i) {
        this.channelID = str;
        this.channelType = i;
    }

    public boolean needNotSaveDB() {
        return !ChannelUtils.isRandomChat(this.channelType);
    }

    public boolean isNotMailChannelTable() {
        int i = this.channelType;
        return (i == 0 || i == 1 || i == 8 || i == 10 || i == 7 || !needNotSaveDB()) ? false : true;
    }

    public String getChannelName() {
        return this.channelID + DBDefinition.getPostfixForType(this.channelType);
    }

    public String getTableNameAndCreate() {
        DBManager.getInstance().prepareChatTable(this);
        return getTableName();
    }

    public boolean isChannelType() {
        if (StringUtils.isNotEmpty(this.channelID)) {
            return this.channelID.equals(MailManager.CHANNELID_RESOURCE) || this.channelID.equals(MailManager.CHANNELID_MONSTER) || this.channelID.equals(MailManager.CHANNELID_REPUTATION) || this.channelID.equals(MailManager.CHANNELID_RESOURCE_HELP) || this.channelID.equals(MailManager.CHANNELID_NEW_WORLD_BOSS);
        }
        return false;
    }

    public int getMailTypeByChannelId() {
        if (!StringUtils.isNotEmpty(this.channelID)) {
            return -1;
        }
        int i = this.channelID.equals(MailManager.CHANNELID_RESOURCE) ? 5 : -1;
        if (this.channelID.equals(MailManager.CHANNELID_RESOURCE_HELP)) {
            return 21;
        }
        if (this.channelID.equals(MailManager.CHANNELID_MONSTER)) {
            return 18;
        }
        if (this.channelID.equals(MailManager.CHANNELID_REPUTATION)) {
            return 50;
        }
        if (this.channelID.equals(MailManager.CHANNELID_NEW_WORLD_BOSS)) {
            return 42;
        }
        return i;
    }

    public String getTableName() {
        String channelName = getChannelName();
        int i = this.channelType;
        if (i == 8) {
            channelName = this.channelID + DBDefinition.getPostfixForType(1);
        } else if (i == 10) {
            channelName = this.channelID + DBDefinition.getPostfixForType(0);
        }
        String strMd5 = MathUtil.md5(channelName);
        if (this.channelType != 4) {
            return DBDefinition.chatTableId2Name(strMd5);
        }
        return DBDefinition.TABEL_MAIL;
    }

    public static ChatTable createChatTable(int i, String str) {
        if (CrossServiceChatHelper.isCrossServiceGroup(str)) {
            return new ChatTable(str, 11);
        }
        return new ChatTable(str, i);
    }

    public boolean isSysAllianceChannel() {
        return this.channelType == 8;
    }

    public boolean isSysCountryChannel() {
        return this.channelType == 10;
    }

    public boolean isNormalAllianceChannel() {
        return this.channelType == 1;
    }

    public boolean isNormalCountryChannel() {
        return this.channelType == 0;
    }

    public boolean isBattleChannel() {
        return this.channelType == 7;
    }

    public boolean isWorldChpTeamTeamChannel() {
        return this.channelType == 15;
    }

    public boolean isSingleChannel() {
        return this.channelType == 2;
    }

    public boolean isGroupChannel() {
        return this.channelType == 3;
    }

    public boolean isKnightTeamChannel() {
        return this.channelType == 14;
    }
}
