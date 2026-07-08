package com.elex.ecg.chatui.view.scroll;

import com.elex.ecg.chatui.adapter.ChatAdapter;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.data.model.impl.message.BaseMessage;
import com.elex.ecg.chatui.data.model.impl.message.MessageHelper;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class RedPackageStatus {
    private IConversation mConversation;
    private List<IMessage> mUnhandledMessages;

    void updateStatus(IConversation iConversation, boolean z) {
        this.mConversation = iConversation;
        if (z) {
            return;
        }
        if (iConversation == null) {
            this.mUnhandledMessages = null;
            return;
        }
        List<IMessage> unhandledRPMessage = iConversation.getUnhandledRPMessage();
        BaseMessage.sort(unhandledRPMessage);
        this.mUnhandledMessages = unhandledRPMessage;
    }

    boolean hasMore() {
        IConversation iConversation = this.mConversation;
        return iConversation != null && iConversation.hasMoreData();
    }

    boolean hasRedPackage() {
        List<IMessage> list = this.mUnhandledMessages;
        if (list != null && !list.isEmpty()) {
            Iterator<IMessage> it = this.mUnhandledMessages.iterator();
            while (it.hasNext()) {
                if (it.next().isUnhandled()) {
                    return true;
                }
            }
        }
        return false;
    }

    void reset() {
        if (hasRedPackage()) {
            return;
        }
        this.mConversation = null;
        this.mUnhandledMessages = null;
    }

    int findRedPackagePosition(ChatAdapter chatAdapter) {
        if (chatAdapter == null) {
            return -1;
        }
        return findPositionByOffset(chatAdapter, chatAdapter.getItemCount() - 1, getUnhandledMessage());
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

    private IMessage getUnhandledMessage() {
        List<IMessage> list = this.mUnhandledMessages;
        if (list != null && !list.isEmpty()) {
            for (IMessage iMessage : this.mUnhandledMessages) {
                if (iMessage.isUnhandled()) {
                    return iMessage;
                }
            }
        }
        return null;
    }
}
