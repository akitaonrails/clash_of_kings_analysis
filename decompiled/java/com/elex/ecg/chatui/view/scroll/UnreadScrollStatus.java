package com.elex.ecg.chatui.view.scroll;

import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MsgItem;
import com.elex.ecg.chatui.adapter.ChatAdapter;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.data.model.impl.message.MessageHelper;
import com.elex.ecg.chatui.viewmodel.IMessageView;

/* JADX INFO: loaded from: classes3.dex */
class UnreadScrollStatus {
    private IConversation mConversation;
    private IMessage mLastMessage;
    private int mUnreadCount;

    UnreadScrollStatus() {
    }

    void updateStatus(IConversation iConversation, boolean z) {
        this.mConversation = iConversation;
        if (z) {
            return;
        }
        if (iConversation == null) {
            this.mLastMessage = null;
            this.mUnreadCount = 0;
        } else {
            this.mLastMessage = (IMessage) MessageHelper.getLastMessage(iConversation.getMessages());
            this.mUnreadCount = iConversation.getUnreadCount();
        }
    }

    boolean hasMore() {
        IConversation iConversation = this.mConversation;
        return iConversation != null && iConversation.hasMoreData();
    }

    boolean hasUnreadMessage() {
        return this.mUnreadCount > 0;
    }

    boolean hasUnreadAtMessage() {
        ChatChannel chatChannel;
        IConversation iConversation = this.mConversation;
        return (iConversation == null || iConversation.getConversation() == null || !(this.mConversation.getConversation() instanceof ChatChannel) || (chatChannel = (ChatChannel) this.mConversation.getConversation()) == null || !chatChannel.hasAtMeMsgInChannel()) ? false : true;
    }

    void reset() {
        this.mConversation = null;
        this.mLastMessage = null;
        this.mUnreadCount = 0;
    }

    int findUnreadAtPosition() {
        ChatChannel chatChannel = (ChatChannel) this.mConversation.getConversation();
        if (chatChannel == null) {
            return -1;
        }
        for (int i = 0; i < chatChannel.msgList.size(); i++) {
            MsgItem msgItem = chatChannel.msgList.get(i);
            if (msgItem.readStatus == 0 && msgItem.isAtMeMsg && !msgItem.isSelfMsg) {
                return i;
            }
        }
        return -1;
    }

    int findUnreadPosition(ChatAdapter chatAdapter) {
        if (chatAdapter == null) {
            return -1;
        }
        int itemCount = chatAdapter.getItemCount();
        int i = itemCount - 1;
        int iFindPositionByOffset = findPositionByOffset(chatAdapter, i, this.mLastMessage);
        if (iFindPositionByOffset >= 0) {
            i = iFindPositionByOffset;
        }
        int i2 = this.mUnreadCount;
        if (i >= 0 && i < itemCount) {
            while (i >= 0) {
                IMessageView iMessageView = (IMessageView) chatAdapter.getItem(i);
                if (iMessageView != null && iMessageView.getMessage() != null && iMessageView.getMessage().isReceive() && i2 - 1 == 0) {
                    return i;
                }
                i--;
            }
        }
        return -1;
    }

    int findPositionByOffset(ChatAdapter chatAdapter, int i, IMessage iMessage) {
        if (iMessage != null && chatAdapter != null) {
            int itemCount = chatAdapter.getItemCount();
            if (i >= 0 && i < itemCount) {
                while (i >= 0) {
                    IMessageView iMessageView = (IMessageView) chatAdapter.getItem(i);
                    if (iMessageView != null && iMessageView.getMessage() != null && MessageHelper.isEqualMessage(iMessageView.getMessage(), iMessage)) {
                        return i;
                    }
                    i--;
                }
            }
        }
        return -1;
    }
}
