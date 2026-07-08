package com.elex.ecg.chatui.manager;

import android.text.TextUtils;
import android.util.SparseArray;
import android.view.View;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.amazonaws.services.s3.internal.Constants;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.ecg.chatui.adapter.ChatAdapter;
import com.elex.ecg.chatui.data.model.ConversationType;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.viewmodel.IConversationView;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ChatListUIManager {
    private static final String TAG = "ChatListUIManager";
    private SparseArray<ChatPosition> mChatPositionMap;
    private ConversationEntry mCurrent;

    private static class Instance {
        public static ChatListUIManager instance = new ChatListUIManager();

        private Instance() {
        }
    }

    public static ChatListUIManager getInstance() {
        return Instance.instance;
    }

    private ChatListUIManager() {
        this.mChatPositionMap = new SparseArray<>();
    }

    public void setCurrentConversation(int i, String str, int i2) {
        this.mCurrent = new ConversationEntry(i, str, i2);
        SDKLog.d(TAG, "setCurrentConversation " + this.mCurrent);
    }

    public int getCurrentConversationType() {
        ConversationEntry conversationEntry = this.mCurrent;
        if (conversationEntry == null) {
            return 1;
        }
        return conversationEntry.conversationType;
    }

    public boolean hasCurrentConversationType() {
        ConversationEntry conversationEntry = this.mCurrent;
        return conversationEntry != null && conversationEntry.conversationType > 0;
    }

    public boolean isCreateSenesGroup() {
        ConversationEntry conversationEntry = this.mCurrent;
        if (conversationEntry != null) {
            return isCreateSenesGroup(conversationEntry.conversationType, this.mCurrent.conversationId);
        }
        return false;
    }

    public String getCurrentConversationId() {
        ConversationEntry conversationEntry = this.mCurrent;
        if (conversationEntry == null) {
            return null;
        }
        return conversationEntry.conversationId;
    }

    public int getFlagFrom() {
        ConversationEntry conversationEntry = this.mCurrent;
        if (conversationEntry == null) {
            return -1;
        }
        return conversationEntry.flagFrom;
    }

    public boolean isCurrentConversation(int i) {
        ConversationEntry conversationEntry = this.mCurrent;
        return conversationEntry != null && conversationEntry.conversationType == i;
    }

    public void clear(int i, String str) {
        SDKLog.d(TAG, "clear conversationType:" + i + ", conversationId:" + str);
        this.mChatPositionMap.remove(i);
        this.mCurrent = null;
    }

    public void clearAll() {
        SDKLog.d(TAG, "clearAll");
        this.mChatPositionMap.clear();
        this.mCurrent = null;
    }

    public void saveChatPosition(IConversationView iConversationView, RecyclerView recyclerView) {
        SDKLog.d(TAG, "saveChatPosition");
        if (check(iConversationView, recyclerView)) {
            int type = iConversationView.getConversation().getType();
            ChatPosition currentChatPosition = getCurrentChatPosition(recyclerView);
            this.mChatPositionMap.put(type, currentChatPosition);
            StringBuilder sb = new StringBuilder("saveChatPosition chatPosition: ");
            sb.append(currentChatPosition == null ? Constants.NULL_VERSION_ID : currentChatPosition.toString());
            SDKLog.d(TAG, sb.toString());
        }
    }

    public void restoreChatPosition(IConversationView iConversationView, RecyclerView recyclerView) {
        SDKLog.d(TAG, "restoreChatPosition");
        if (check(iConversationView, recyclerView)) {
            restoreRecyclerViewPosition(recyclerView, iConversationView.getConversation(), iConversationView.getMessages());
        }
    }

    public void scrollToBottom(final int i, final RecyclerView recyclerView) {
        if (recyclerView != null) {
            recyclerView.post(new Runnable() { // from class: com.elex.ecg.chatui.manager.ChatListUIManager.1
                @Override // java.lang.Runnable
                public void run() {
                    RecyclerView.Adapter adapter = recyclerView.getAdapter();
                    if (adapter != null && adapter.getItemCount() > 0) {
                        recyclerView.scrollToPosition(adapter.getItemCount() - 1);
                    }
                    ChatListUIManager.this.mChatPositionMap.remove(i);
                }
            });
        }
    }

    private void restoreRecyclerViewPosition(RecyclerView recyclerView, IConversation iConversation, List<IMessageView> list) {
        if (list == null || list.isEmpty()) {
            return;
        }
        ChatPosition chatPosition = this.mChatPositionMap.get(iConversation.getType());
        StringBuilder sb = new StringBuilder("restoreRecyclerViewPosition chatPosition: ");
        String string = Constants.NULL_VERSION_ID;
        sb.append(chatPosition == null ? Constants.NULL_VERSION_ID : chatPosition.toString());
        SDKLog.d(TAG, sb.toString());
        if (chatPosition != null) {
            Position position = chatPosition.getPosition(list);
            if (position != null) {
                StringBuilder sb2 = new StringBuilder("restoreRecyclerViewPosition position:");
                if (position != null) {
                    string = position.toString();
                }
                sb2.append(string);
                SDKLog.d(TAG, sb2.toString());
                scrollToPosition(recyclerView, position);
                return;
            }
            scrollToPosition(recyclerView, list.size() - 1, 0);
            return;
        }
        scrollToPosition(recyclerView, list.size() - 1, 0);
    }

    private void scrollToPosition(RecyclerView recyclerView, Position position) {
        scrollToPosition(recyclerView, position.position, position.offset);
    }

    private void scrollToPosition(RecyclerView recyclerView, int i, int i2) {
        if (recyclerView.getScrollState() == 0) {
            RecyclerView.LayoutManager layoutManager = recyclerView.getLayoutManager();
            if (layoutManager instanceof LinearLayoutManager) {
                ((LinearLayoutManager) layoutManager).scrollToPositionWithOffset(i, i2);
            }
        }
    }

    private ChatPosition getCurrentChatPosition(RecyclerView recyclerView) {
        if (!recyclerView.canScrollVertically(1)) {
            SDKLog.d(TAG, "canScrollVertically false");
            return null;
        }
        LinearLayoutManager linearLayoutManager = (LinearLayoutManager) recyclerView.getLayoutManager();
        int iFindFirstVisibleItemPosition = linearLayoutManager.findFirstVisibleItemPosition();
        IMessageView iMessageView = (IMessageView) ((ChatAdapter) recyclerView.getAdapter()).getItem(iFindFirstVisibleItemPosition);
        if (iMessageView == null || iMessageView.getMessage() == null) {
            return null;
        }
        String messageId = iMessageView.getMessage().getMessageId();
        if (TextUtils.isEmpty(messageId)) {
            return null;
        }
        View viewFindViewByPosition = linearLayoutManager.findViewByPosition(iFindFirstVisibleItemPosition);
        return new ChatPosition(messageId, viewFindViewByPosition == null ? 0 : viewFindViewByPosition.getTop());
    }

    private boolean check(IConversationView iConversationView, RecyclerView recyclerView) {
        return (recyclerView == null || iConversationView == null || iConversationView.getConversation() == null) ? false : true;
    }

    public static boolean isCreateSenesGroup(int i, String str) {
        ChatChannel channel;
        return i == 4 && (channel = ChannelManager.getInstance().getChannel(ConversationType.toChannelType(i), str)) != null && channel.createScenes == 3;
    }

    static class ConversationEntry {
        final String conversationId;
        final int conversationType;
        final int flagFrom;

        ConversationEntry(int i, String str, int i2) {
            this.conversationType = i;
            this.conversationId = str;
            this.flagFrom = i2;
        }

        public String toString() {
            return "ConversationEntry{conversationType=" + this.conversationType + ", conversationId='" + this.conversationId + "', flagFrom='" + this.flagFrom + "'}";
        }
    }

    static class ChatPosition {
        final String messageId;
        final int offset;

        public ChatPosition(String str, int i) {
            this.messageId = str;
            this.offset = i;
        }

        protected boolean isValid() {
            return !TextUtils.isEmpty(this.messageId);
        }

        public Position getPosition(List<IMessageView> list) {
            if (!isValid()) {
                return null;
            }
            for (int i = 0; i < list.size(); i++) {
                IMessageView iMessageView = list.get(i);
                if (iMessageView != null && isEquals(iMessageView.getMessage())) {
                    return new Position(i, this.offset);
                }
            }
            return null;
        }

        protected boolean isEquals(IMessage iMessage) {
            if (iMessage == null) {
                return false;
            }
            if (TextUtils.isEmpty(this.messageId)) {
                return TextUtils.isEmpty(iMessage.getMessageId());
            }
            return this.messageId.equals(iMessage.getMessageId());
        }

        public String toString() {
            return "ChatPosition{messageId='" + this.messageId + "', offset=" + this.offset + DefaultObjectDumpFormatter.TOKEN_INDENT_CLOSE;
        }
    }

    static class Position {
        final int offset;
        final int position;

        public Position(int i) {
            this.position = i;
            this.offset = 0;
        }

        public Position(int i, int i2) {
            this.position = i;
            this.offset = i2;
        }

        public String toString() {
            return "Position{position=" + this.position + ", offset=" + this.offset + DefaultObjectDumpFormatter.TOKEN_INDENT_CLOSE;
        }
    }
}
