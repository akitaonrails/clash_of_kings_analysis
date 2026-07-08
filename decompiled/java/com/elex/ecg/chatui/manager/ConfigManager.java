package com.elex.ecg.chatui.manager;

/* JADX INFO: loaded from: classes3.dex */
public class ConfigManager {
    public static int getCountrySysMaxMessageCount() {
        return com.elex.chatservice.config.ConfigManager.getInstance().getChatSetting().getCountrySystemMessageCount();
    }

    public static int getAllianceSysMaxMessageCount() {
        return com.elex.chatservice.config.ConfigManager.getInstance().getChatSetting().getAllianceSystemMessageCount();
    }

    public static boolean isAlliancePush() {
        return com.elex.chatservice.config.ConfigManager.getInstance().getUserSetting().isAlliancePush();
    }

    public static void setAlliancePush(boolean z) {
        com.elex.chatservice.config.ConfigManager.getInstance().getUserSetting().setAlliancePush(z, true);
    }
}
