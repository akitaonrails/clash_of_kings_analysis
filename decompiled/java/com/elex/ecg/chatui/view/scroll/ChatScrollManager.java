package com.elex.ecg.chatui.view.scroll;

import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.ecg.chatui.data.model.IConversation;

/* JADX INFO: loaded from: classes3.dex */
public class ChatScrollManager {
    private static final boolean DEBUG = true;
    private static final String TAG = "ChatScrollManager";
    private ScrollListener mListener;
    private NewMessageScroll mNewScroll;
    private boolean mRedPackageScrolling;
    private boolean mUnreadScrolling;
    private boolean mUserScrolling;
    private int mPreviousItemPosition = -1;
    private UnreadScroll mUnreadScroll = new UnreadScroll(this);
    private RedPackageScroll mRedPackageScroll = new RedPackageScroll(this);

    public interface ScrollListener {
        void onScrolledToNew();

        void onScrolledToRedPackage();

        void onScrolledToUnread();
    }

    void onScrolledBottom(RecyclerView recyclerView, int i, int i2) {
    }

    public void addListener(ScrollListener scrollListener) {
        this.mListener = scrollListener;
    }

    public void removeListener() {
        this.mListener = null;
    }

    public void update(IConversation iConversation, boolean z) {
        this.mUnreadScroll.updateUnreadStatus(iConversation, z);
        this.mRedPackageScroll.updateRedStatus(iConversation, z);
    }

    public void onScrollStateChanged(RecyclerView recyclerView, int i) {
        SDKLog.d(TAG, "onScrollStateChanged newState:" + i);
        if (1 == i) {
            setUserScrollState(recyclerView);
        } else if (i == 0) {
            resetUserScrollState();
        }
    }

    public void onScrolled(RecyclerView recyclerView, int i, int i2) {
        if (i2 > 0) {
            onScrolledBottom(recyclerView, i, i2);
        } else if (i2 < 0) {
            onScrolledTop(recyclerView, i, i2);
        }
    }

    void onScrolledTop(RecyclerView recyclerView, int i, int i2) {
        if (this.mUserScrolling) {
            if (this.mUnreadScrolling) {
                this.mUnreadScroll.onScrollToUnreadMessage(recyclerView);
            } else if (this.mRedPackageScrolling) {
                this.mRedPackageScroll.onScrollToRedPackage(recyclerView);
            }
        }
    }

    public boolean scrollToUnreadMessage(IConversation iConversation, RecyclerView recyclerView, boolean z) {
        SDKLog.d(TAG, "scrollToUnreadMessage");
        this.mUnreadScrolling = true;
        boolean zScrollToUnreadMessage = this.mUnreadScroll.scrollToUnreadMessage(iConversation, recyclerView, z);
        if (zScrollToUnreadMessage) {
            scrolledToUnreadPosition();
        }
        return zScrollToUnreadMessage;
    }

    public boolean scrollToRedPackageMessage(IConversation iConversation, RecyclerView recyclerView, boolean z) {
        SDKLog.d(TAG, "scrollToRedPackageMessage");
        this.mRedPackageScrolling = true;
        boolean zScrollToRedPackageMessage = this.mRedPackageScroll.scrollToRedPackageMessage(iConversation, recyclerView, z);
        if (zScrollToRedPackageMessage) {
            scrolledToRedPackagePosition();
        }
        return zScrollToRedPackageMessage;
    }

    boolean scrollToTop(IConversation iConversation, RecyclerView recyclerView) {
        if (iConversation.hasMoreData()) {
            return false;
        }
        recyclerView.scrollToPosition(0);
        scrolledToUnreadPosition();
        return true;
    }

    void scrolledToRedPackagePosition() {
        notifyScrolledToRedPackage();
        resetRedPackageScroll();
    }

    void resetRedPackageScroll() {
        SDKLog.d(TAG, "resetRedPackageScroll");
        this.mRedPackageScroll.resetScroll();
        this.mRedPackageScrolling = false;
    }

    void notifyScrolledToRedPackage() {
        SDKLog.d(TAG, "notifyScrolledToRedPackage");
        ScrollListener scrollListener = this.mListener;
        if (scrollListener != null) {
            scrollListener.onScrolledToRedPackage();
        }
    }

    void scrolledToUnreadPosition() {
        notifyScrolledToUnread();
        resetUnreadScroll();
    }

    void resetUnreadScroll() {
        SDKLog.d(TAG, "resetUnreadScroll");
        this.mUnreadScroll.resetScroll();
        this.mUnreadScrolling = false;
    }

    void notifyScrolledToUnread() {
        SDKLog.d(TAG, "notifyScrollToUnread");
        ScrollListener scrollListener = this.mListener;
        if (scrollListener != null) {
            scrollListener.onScrolledToUnread();
        }
    }

    boolean hasInScrollRange(RecyclerView recyclerView, int i) {
        int iFindFirstVisibleItemPosition = ((LinearLayoutManager) recyclerView.getLayoutManager()).findFirstVisibleItemPosition();
        int iMin = Math.min(iFindFirstVisibleItemPosition, this.mPreviousItemPosition);
        int iMax = Math.max(iFindFirstVisibleItemPosition, this.mPreviousItemPosition);
        this.mPreviousItemPosition = iFindFirstVisibleItemPosition;
        return i >= iMin && i <= iMax;
    }

    void setUserScrollState(RecyclerView recyclerView) {
        this.mUserScrolling = true;
        this.mPreviousItemPosition = ((LinearLayoutManager) recyclerView.getLayoutManager()).findFirstVisibleItemPosition();
    }

    void resetUserScrollState() {
        this.mUserScrolling = false;
        this.mPreviousItemPosition = -1;
    }
}
