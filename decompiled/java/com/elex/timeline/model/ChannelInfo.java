package com.elex.timeline.model;

/* JADX INFO: loaded from: classes3.dex */
public class ChannelInfo extends BaseModel {
    public static final int CHANNEL_TYPE_GROUP = 2;
    public static final int CHANNEL_TYPE_SINGLE = 1;
    private String channelId;
    private int channelType;
    private User channelUser;
    private String lastMessage;
    private long lastUpdateTime;
    private int unreadCount;

    public int getChannelType() {
        return this.channelType;
    }

    public void setChannelType(int i) {
        this.channelType = i;
    }

    public String getChannelId() {
        return this.channelId;
    }

    public void setChannelId(String str) {
        this.channelId = str;
    }

    public int getUnreadCount() {
        return this.unreadCount;
    }

    public void setUnreadCount(int i) {
        this.unreadCount = i;
    }

    public String getLastMessage() {
        return this.lastMessage;
    }

    public void setLastMessage(String str) {
        this.lastMessage = str;
    }

    public long getLastUpdateTime() {
        return this.lastUpdateTime;
    }

    public void setLastUpdateTime(long j) {
        this.lastUpdateTime = j;
    }

    public User getChannelUser() {
        return this.channelUser;
    }

    public void setChannelUser(User user) {
        this.channelUser = user;
    }
}
