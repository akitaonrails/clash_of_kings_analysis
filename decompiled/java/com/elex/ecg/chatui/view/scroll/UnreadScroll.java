package com.elex.ecg.chatui.view.scroll;

import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.ecg.chatui.adapter.ChatAdapter;
import com.elex.ecg.chatui.data.model.IConversation;

/* JADX INFO: loaded from: classes3.dex */
class UnreadScroll {
    private static final boolean DEBUG = true;
    private static final String TAG = "UnreadScroll";
    private ChatScrollManager mManager;
    private UnreadScrollStatus mStatus = new UnreadScrollStatus();
    private boolean mUserScrollToUnread;

    UnreadScroll(ChatScrollManager chatScrollManager) {
        this.mManager = chatScrollManager;
    }

    void updateUnreadStatus(IConversation iConversation, boolean z) {
        this.mStatus.updateStatus(iConversation, z);
    }

    boolean hasMore() {
        return this.mStatus.hasMore();
    }

    boolean hasUnreadMessage() {
        return this.mStatus.hasUnreadMessage();
    }

    boolean hasUnreadAtMessage() {
        return this.mStatus.hasUnreadAtMessage();
    }

    boolean isInScrollRange(RecyclerView recyclerView) {
        int iFindUnreadPosition = this.mStatus.findUnreadPosition((ChatAdapter) recyclerView.getAdapter());
        boolean zHasInScrollRange = this.mManager.hasInScrollRange(recyclerView, iFindUnreadPosition);
        SDKLog.d(TAG, "isInScrollRange result:" + zHasInScrollRange + ", unreadPosition:" + iFindUnreadPosition);
        return zHasInScrollRange;
    }

    boolean scrollToUnreadMessage(IConversation iConversation, RecyclerView recyclerView, boolean z) {
        SDKLog.d(TAG, "scrollToUnreadMessage userScrollToUnread:" + z);
        if (z) {
            this.mUserScrollToUnread = true;
        } else if (!this.mUserScrollToUnread) {
            return false;
        }
        if (hasUnreadAtMessage()) {
            return scrollToUnreadAtMessage(iConversation, recyclerView, (ChatAdapter) recyclerView.getAdapter());
        }
        if (hasUnreadMessage()) {
            return scrollToUnreadMessage(iConversation, recyclerView, (ChatAdapter) recyclerView.getAdapter());
        }
        return true;
    }

    private boolean scrollToUnreadMessage(IConversation iConversation, RecyclerView recyclerView, ChatAdapter chatAdapter) {
        int iFindUnreadPosition = this.mStatus.findUnreadPosition(chatAdapter);
        SDKLog.d(TAG, "scrollToUnreadMessage position:" + iFindUnreadPosition);
        if (iFindUnreadPosition < 0) {
            return this.mManager.scrollToTop(iConversation, recyclerView);
        }
        recyclerView.scrollToPosition(iFindUnreadPosition);
        this.mManager.scrolledToUnreadPosition();
        return true;
    }

    private boolean scrollToUnreadAtMessage(IConversation iConversation, RecyclerView recyclerView, ChatAdapter chatAdapter) {
        int iFindUnreadAtPosition = this.mStatus.findUnreadAtPosition();
        SDKLog.d(TAG, "scrollToUnreadAtMessage position:" + iFindUnreadAtPosition);
        if (iFindUnreadAtPosition < 0) {
            return this.mManager.scrollToTop(iConversation, recyclerView);
        }
        recyclerView.scrollToPosition(iFindUnreadAtPosition);
        this.mManager.scrolledToUnreadPosition();
        return true;
    }

    void onScrollToUnreadMessage(RecyclerView recyclerView) {
        if (hasUnreadMessage()) {
            if (isInScrollRange(recyclerView)) {
                this.mManager.scrolledToUnreadPosition();
            } else {
                if (((LinearLayoutManager) recyclerView.getLayoutManager()).findFirstVisibleItemPosition() != 0 || hasMore()) {
                    return;
                }
                this.mManager.scrolledToUnreadPosition();
            }
        }
    }

    public void resetScroll() {
        SDKLog.d(TAG, "resetScroll");
        this.mUserScrollToUnread = false;
        this.mStatus.reset();
    }
}
