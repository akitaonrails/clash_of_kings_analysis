package com.elex.chatservice.model;

import android.widget.ListAdapter;
import android.widget.ListView;
import com.elex.chatservice.view.MessagesAdapter;
import com.elex.chatservice.view.listview.PullDownToLoadMoreView;
import java.util.Timer;
import java.util.TimerTask;

/* JADX INFO: loaded from: classes3.dex */
public class ChannelView {
    public int channelType;
    public ChatChannel chatChannel;
    public boolean hasMoreData = true;
    private boolean isLoadingStart;
    public Timer mTimer;
    public TimerTask mTimerTask;
    private MessagesAdapter messagesAdapter;
    public ListView messagesListView;
    public PullDownToLoadMoreView pullDownToLoadListView;
    public int tab;

    public ChannelView() {
        init();
    }

    public boolean getLoadingStart() {
        return this.isLoadingStart;
    }

    public void setLoadingStart(boolean z) {
        this.isLoadingStart = z;
    }

    public void setVisibility(int i) {
        PullDownToLoadMoreView pullDownToLoadMoreView = this.pullDownToLoadListView;
        if (pullDownToLoadMoreView != null) {
            pullDownToLoadMoreView.setVisibility(i);
        }
    }

    public int getVisibility() {
        PullDownToLoadMoreView pullDownToLoadMoreView = this.pullDownToLoadListView;
        if (pullDownToLoadMoreView != null) {
            return pullDownToLoadMoreView.getVisibility();
        }
        return 8;
    }

    public int getMessageCount() {
        MessagesAdapter messagesAdapter = this.messagesAdapter;
        if (messagesAdapter != null) {
            return messagesAdapter.getCount();
        }
        return 0;
    }

    public void init() {
        MessagesAdapter messagesAdapter = this.messagesAdapter;
        if (messagesAdapter != null) {
            messagesAdapter.destroy();
        }
        ListView listView = this.messagesListView;
        if (listView != null) {
            listView.setOnScrollListener(null);
            this.messagesListView.setAdapter((ListAdapter) null);
        }
        PullDownToLoadMoreView pullDownToLoadMoreView = this.pullDownToLoadListView;
        if (pullDownToLoadMoreView != null) {
            pullDownToLoadMoreView.setListViewLoadListener(null);
            this.pullDownToLoadListView.removeAllViews();
        }
        this.isLoadingStart = false;
        this.messagesListView = null;
        this.messagesAdapter = null;
        this.pullDownToLoadListView = null;
        this.chatChannel = null;
        this.mTimer = null;
        this.mTimerTask = null;
    }

    public void stopTimerTask() {
        TimerTask timerTask = this.mTimerTask;
        if (timerTask != null) {
            timerTask.cancel();
            this.mTimerTask = null;
        }
        Timer timer = this.mTimer;
        if (timer != null) {
            timer.cancel();
            this.mTimer.purge();
            this.mTimer = null;
        }
    }

    public void setMessagesAdapter(MessagesAdapter messagesAdapter) {
        this.messagesAdapter = messagesAdapter;
    }

    public MessagesAdapter getMessagesAdapter() {
        return this.messagesAdapter;
    }
}
