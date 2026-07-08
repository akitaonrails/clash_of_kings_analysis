package com.elex.chatservice.model;

/* JADX INFO: loaded from: classes3.dex */
public class LocalConfig {
    private int customChannelType = -1;
    private String customChannelId = "";
    private boolean audioUsed = false;
    private boolean battleChannelShowed = false;
    private boolean firstRewardTipShowed = false;
    private boolean rewardMenuAnimationShowed = false;
    private boolean autoTranslateSettingShowed = false;
    private boolean randomChatTipShowed = false;
    private boolean activityMailShowed = false;
    public transient String randomChannelId = "";
    public transient int randomChatMode = 0;
    private boolean translateDevelopChecked = false;

    public boolean isTranslateDevelopChecked() {
        return this.translateDevelopChecked;
    }

    public void setTranslateDevelopChecked(boolean z) {
        this.translateDevelopChecked = z;
    }

    public int getCustomChannelType() {
        return this.customChannelType;
    }

    public void setCustomChannelType(int i) {
        this.customChannelType = i;
    }

    public String getCustomChannelId() {
        return this.customChannelId;
    }

    public void setCustomChannelId(String str) {
        this.customChannelId = str;
    }

    public boolean isAudioUsed() {
        return this.audioUsed;
    }

    public void setAudioUsed(boolean z) {
        this.audioUsed = z;
    }

    public boolean isBattleChannelShowed() {
        return this.battleChannelShowed;
    }

    public void setBattleChannelShowed(boolean z) {
        this.battleChannelShowed = z;
    }

    public boolean isFirstRewardTipShowed() {
        return this.firstRewardTipShowed;
    }

    public void setFirstRewardTipShowed(boolean z) {
        this.firstRewardTipShowed = z;
    }

    public boolean isRewardMenuAnimationShowed() {
        return this.rewardMenuAnimationShowed;
    }

    public void setRewardMenuAnimationShowed(boolean z) {
        this.rewardMenuAnimationShowed = z;
    }

    public boolean isAutoTranslateSettingShowed() {
        return this.autoTranslateSettingShowed;
    }

    public void setAutoTranslateSettingShowed(boolean z) {
        this.autoTranslateSettingShowed = z;
    }

    public boolean isRandomChatTipShowed() {
        return this.randomChatTipShowed;
    }

    public void setRandomChatTipShowed(boolean z) {
        this.randomChatTipShowed = z;
    }

    public boolean isActivityMailShowed() {
        return this.activityMailShowed;
    }

    public void setActivityMailShowed(boolean z) {
        this.activityMailShowed = z;
    }
}
