package com.elex.ecg.chatui.manager;

import android.app.Activity;
import android.content.Context;
import android.text.TextUtils;
import com.elex.chatservice.chatui.listener.ChatUI;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.view.MsgListActivity;
import com.elex.ecg.chatui.activity.ChatActivity;
import com.elex.ecg.chatui.activity.ChatMainActivity;
import com.elex.ecg.chatui.data.model.ConversationType;
import com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation;

/* JADX INFO: loaded from: classes3.dex */
public class ChatUIImpl implements ChatUI {
    private static final boolean DEBUG = true;
    private static final String TAG = "ChatUIImpl";
    private Context mContext;

    private boolean isChatMainActivity(int i) {
        return i == 1 || i == 2 || i == 8 || i == 999 || i == 10;
    }

    public ChatUIImpl(Context context) {
        this.mContext = context;
        ChatManager.init(context);
    }

    @Override // com.elex.chatservice.chatui.listener.ChatUI
    public void chatUIEnable() {
        ChatManager.initApi();
    }

    @Override // com.elex.chatservice.chatui.listener.ChatUI
    public void chatUIDisable() {
        ChatManager.destroyApi();
    }

    @Override // com.elex.chatservice.chatui.listener.ChatUI
    public void showChatActivity(Activity activity, int i) {
        try {
            int iWrapConversationType = ConversationType.wrapConversationType(i);
            SDKLog.d(TAG, "showChatActivity channelType:" + i + ", conversationType:" + iWrapConversationType);
            if (SwitchManager.isEnable(Constant.CHAT_LAUNCH_GROUP_CHAT) && 999 == iWrapConversationType && ChatListUIManager.getInstance().isCreateSenesGroup()) {
                showChatActivity(activity, ChatListUIManager.getInstance().getCurrentConversationId(), ChatListUIManager.getInstance().getCurrentConversationType(), ChatListUIManager.getInstance().getFlagFrom());
                return;
            }
            if (iWrapConversationType == -1) {
                iWrapConversationType = ChatListUIManager.getInstance().getCurrentConversationType();
            }
            if (activity instanceof MsgListActivity) {
                ChatListUIManager.getInstance().clearAll();
            }
            if (isChatMainActivity(iWrapConversationType)) {
                showChatMainActivity(activity, iWrapConversationType);
                return;
            }
            if (ChatListUIManager.getInstance().isCurrentConversation(iWrapConversationType)) {
                showChatActivity(activity, ChatListUIManager.getInstance().getCurrentConversationId(), ChatListUIManager.getInstance().getCurrentConversationType(), ChatListUIManager.getInstance().getFlagFrom());
                return;
            }
            String conversationId = getConversationId(i);
            if (TextUtils.isEmpty(conversationId)) {
                showChatMainActivity(activity, iWrapConversationType);
            } else {
                showChatActivity(activity, conversationId, iWrapConversationType, -1);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "showChatActivity", e);
        }
    }

    private void showChatMainActivity(Activity activity, int i) {
        SDKLog.d(TAG, "showChatMainActivity conversationType:" + i);
        if (activity == null || activity.isFinishing()) {
            return;
        }
        ChatMainActivity.showActivity(activity, i);
    }

    private void showChatActivity(Activity activity, String str, int i, int i2) {
        SDKLog.d(TAG, "showChatActivity conversationId:" + str + ", conversationType:" + i);
        if (activity == null || activity.isFinishing()) {
            return;
        }
        ChatActivity.showActivity(activity, str, i, i2);
    }

    private String getConversationId(int i) {
        if (10 == i) {
            return BaseConversation.ID_SYSTEM_COUNTRY;
        }
        if (8 == i) {
            return BaseConversation.ID_SYSTEM_ALLIANCE;
        }
        ChatChannel chatChannel = getChatChannel(i);
        if (chatChannel == null) {
            return null;
        }
        return chatChannel.channelID;
    }

    private ChatChannel getChatChannel(int i) {
        if (2 == i || 3 == i || 11 == i) {
            String str = UserManager.getInstance().getCurrentMail().opponentUid;
            if (TextUtils.isEmpty(str)) {
                return null;
            }
            return ChannelManager.getInstance().getChannel(i, str);
        }
        return ChannelManager.getInstance().getChannel(i);
    }
}
