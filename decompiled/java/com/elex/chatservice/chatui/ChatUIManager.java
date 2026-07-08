package com.elex.chatservice.chatui;

import android.app.Activity;
import android.content.Context;
import com.elex.chatservice.chatui.listener.ChatUI;
import com.elex.chatservice.chatui.log.LogReportManager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.config.ChatSetting;
import com.elex.chatservice.config.ConfigManager;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.view.ChannelListFragment;

/* JADX INFO: loaded from: classes.dex */
public class ChatUIManager {
    private static final boolean DEBUG = true;
    private static final String TAG = "ChatUIManager";
    private ChatUI mChatUI;
    private boolean mDot;
    private volatile boolean sInit;

    public static boolean isMessageEnable() {
        return true;
    }

    public static boolean isProfileEnable() {
        return false;
    }

    public static boolean isTimeLineEnable() {
        return false;
    }

    public boolean hasInitChatUI() {
        return this.sInit;
    }

    private static class Instance {
        public static final ChatUIManager instance = new ChatUIManager();

        private Instance() {
        }
    }

    public static ChatUIManager getInstance() {
        return Instance.instance;
    }

    private ChatUIManager() {
        this.sInit = false;
    }

    public void init(Context context) {
        SDKLog.d(TAG, "ChatUI init");
        try {
            this.mChatUI = (ChatUI) Class.forName("com.elex.ecg.chatui.manager.ChatUIImpl").getDeclaredConstructor(Context.class).newInstance(context.getApplicationContext());
            setChatUI(enableChatUI());
            SwitchManager.addSingleListener(new SwitchManager.Listener() { // from class: com.elex.chatservice.chatui.ChatUIManager.1
                @Override // com.elex.chatservice.gswitch.SwitchManager.Listener
                public void onBefore() {
                }

                @Override // com.elex.chatservice.gswitch.SwitchManager.Listener
                public void onAfter() {
                    ChatUIManager.this.setChatUI(ChatUIManager.enableChatUI());
                    ChatUIManager.this.sInit = true;
                    ChatUIManager.this.dotChat();
                }
            });
        } catch (Exception e) {
            SDKLog.d(TAG, "init err:", e);
        }
    }

    public void setChatUI(boolean z) {
        SDKLog.d(TAG, "setChatUI enable:" + z);
        if (z) {
            this.mChatUI.chatUIEnable();
        } else {
            this.mChatUI.chatUIDisable();
        }
    }

    public void dotChat() {
        if (this.mDot) {
            return;
        }
        LogReportManager.reportChat(enableChatUI());
        this.mDot = true;
    }

    public ChatUI getChatUI() {
        return this.mChatUI;
    }

    public void showChatActivity(Activity activity, int i) {
        SDKLog.d(TAG, "showChatActivity channelType:" + i);
        ChatServiceController.isNativeOpenning = true;
        ChatServiceController.isNativeShowing = true;
        ChatServiceController.isReturningToGame = false;
        ChannelListFragment.preventSecondChannelId = false;
        this.mChatUI.showChatActivity(activity, i);
    }

    public static boolean enableChatUI() {
        return isSupport() && enableChatSetting() && (enableChatUIV1() || enableChatUIV2());
    }

    public static boolean enableChatSetting() {
        return SwitchManager.isEnable(Constant.CHAT_IGNORE_USER_SET) || SwitchManager.isEnable(Constant.CHAT_UI_SETTING) || SwitchManager.isEnable(Constant.CHAT_NEW_SETTING);
    }

    public static boolean enableChatUIV1() {
        return SwitchManager.isEnable(Constant.CHAT_UI_ANDROID_V1);
    }

    public static boolean enableChatUIV2() {
        return SwitchManager.isEnable(Constant.CHAT_UI_V2);
    }

    public static boolean enableTimelineChatUI() {
        return SwitchManager.isEnable(Constant.FORM_MERGE_CHAT_ANDROID);
    }

    public static boolean enableChatTitleDialog() {
        return SwitchManager.isEnable(Constant.CHAT_TITLE_DIALOG);
    }

    public static boolean isGroupEnable() {
        return SwitchManager.isEnable(Constant.CHAT_CREATE_GROUP_ENABLE);
    }

    public static boolean isCreateGroupEnable(int i) {
        ChatSetting chatSetting;
        try {
            if (!SwitchManager.isDisable(Constant.CHAT_LAUNCH_GROUP_CHAT) && (chatSetting = ConfigManager.getInstance().getChatSetting()) != null && chatSetting.getLaunchGroupChannelTypes() != null) {
                for (int i2 : chatSetting.getLaunchGroupChannelTypes()) {
                    if (i == i2) {
                        return true;
                    }
                }
            }
            return false;
        } catch (Exception e) {
            SDKLog.e(TAG, "isCreateGroupEnable err:", e);
            return false;
        }
    }

    public static boolean isFriendEnable() {
        return SwitchManager.isEnable(Constant.CHAT_SHOW_ADDRESS_BOOK);
    }

    private static boolean isSupport() {
        try {
            Class.forName("com.elex.ecg.chatui.manager.ChatUIImpl");
            return true;
        } catch (Exception unused) {
            return false;
        }
    }
}
