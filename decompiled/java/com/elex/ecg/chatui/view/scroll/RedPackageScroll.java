package com.elex.ecg.chatui.view.scroll;

import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.ecg.chatui.adapter.ChatAdapter;
import com.elex.ecg.chatui.data.model.IConversation;

/* JADX INFO: loaded from: classes3.dex */
public class RedPackageScroll {
    private static final String TAG = "RedPackageScroll";
    private ChatScrollManager mManager;
    private RedPackageStatus mStatus = new RedPackageStatus();
    private boolean mUserScroll;

    RedPackageScroll(ChatScrollManager chatScrollManager) {
        this.mManager = chatScrollManager;
    }

    void updateRedStatus(IConversation iConversation, boolean z) {
        this.mStatus.updateStatus(iConversation, z);
    }

    boolean scrollToRedPackageMessage(IConversation iConversation, RecyclerView recyclerView, boolean z) {
        SDKLog.d(TAG, "scrollToRedPackageMessage userScroll:" + z);
        if (z) {
            this.mUserScroll = true;
        } else if (!this.mUserScroll) {
            return false;
        }
        if (hasRedPackageMessage()) {
            return scrollToRedPackage(iConversation, recyclerView, (ChatAdapter) recyclerView.getAdapter());
        }
        return true;
    }

    boolean hasMore() {
        return this.mStatus.hasMore();
    }

    boolean hasRedPackageMessage() {
        return this.mStatus.hasRedPackage();
    }

    boolean isInScrollRange(RecyclerView recyclerView) {
        int iFindRedPackagePosition = this.mStatus.findRedPackagePosition((ChatAdapter) recyclerView.getAdapter());
        boolean zHasInScrollRange = this.mManager.hasInScrollRange(recyclerView, iFindRedPackagePosition);
        SDKLog.d(TAG, "isInScrollRange result:" + zHasInScrollRange + ", redPackagePosition:" + iFindRedPackagePosition);
        return zHasInScrollRange;
    }

    void onScrollToRedPackage(RecyclerView recyclerView) {
        if (hasRedPackageMessage()) {
            if (isInScrollRange(recyclerView)) {
                this.mManager.scrolledToRedPackagePosition();
            } else {
                if (((LinearLayoutManager) recyclerView.getLayoutManager()).findFirstVisibleItemPosition() != 0 || hasMore()) {
                    return;
                }
                this.mManager.scrolledToRedPackagePosition();
            }
        }
    }

    private boolean scrollToRedPackage(IConversation iConversation, RecyclerView recyclerView, ChatAdapter chatAdapter) {
        int iFindRedPackagePosition = this.mStatus.findRedPackagePosition(chatAdapter);
        SDKLog.d(TAG, "scrollToRedPackage position:" + iFindRedPackagePosition);
        if (iFindRedPackagePosition < 0) {
            return this.mManager.scrollToTop(iConversation, recyclerView);
        }
        recyclerView.scrollToPosition(iFindRedPackagePosition);
        this.mManager.scrolledToRedPackagePosition();
        return true;
    }

    void resetScroll() {
        SDKLog.d(TAG, "resetScroll");
        this.mUserScroll = false;
        this.mStatus.reset();
    }
}
