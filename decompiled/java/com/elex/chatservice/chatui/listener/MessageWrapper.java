package com.elex.chatservice.chatui.listener;

import com.elex.chatservice.chatui.ChatUIManager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MsgItem;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public class MessageWrapper {
    private static final String TAG = "MessageWrapper";
    private final List<MessageListener> mListeners;

    private static class Instance {
        public static final MessageWrapper instance = new MessageWrapper();

        private Instance() {
        }
    }

    public static MessageWrapper getInstance() {
        return Instance.instance;
    }

    private MessageWrapper() {
        this.mListeners = new ArrayList();
    }

    public void onMessageSend(ChatChannel chatChannel, MsgItem msgItem) {
        SDKLog.d(TAG, "onMessageSend");
        synchronized (this) {
            for (MessageListener messageListener : this.mListeners) {
                if (messageListener != null) {
                    messageListener.onMessageSend(chatChannel, msgItem);
                }
            }
        }
    }

    public void onScrollText(MsgItem msgItem) {
        SDKLog.d(TAG, "onScrollText");
        synchronized (this) {
            for (MessageListener messageListener : this.mListeners) {
                if (messageListener != null) {
                    messageListener.onScrollText(msgItem);
                }
            }
        }
    }

    public void onReceive(ChatChannel chatChannel) {
        SDKLog.d(TAG, "onReceive");
        synchronized (this) {
            for (MessageListener messageListener : this.mListeners) {
                if (messageListener != null) {
                    messageListener.onReceive(chatChannel);
                }
            }
        }
    }

    public void onLoadMore(ChatChannel chatChannel) {
        SDKLog.d(TAG, "onLoadMore");
        synchronized (this) {
            for (MessageListener messageListener : this.mListeners) {
                if (messageListener != null) {
                    messageListener.onLoadMore(chatChannel);
                }
            }
        }
    }

    public void onMessageDelete(String str, int i) {
        SDKLog.d(TAG, "onMessageDelete channelId:" + str + ", channelType:" + i);
        synchronized (this) {
            for (MessageListener messageListener : this.mListeners) {
                if (messageListener != null) {
                    messageListener.onMessageDelete(str, i);
                }
            }
        }
    }

    public void registerMessageListener(MessageListener messageListener) {
        if (messageListener != null) {
            synchronized (this) {
                this.mListeners.add(messageListener);
            }
        }
    }

    public void removeMessageListener(MessageListener messageListener) {
        if (messageListener != null) {
            synchronized (this) {
                Iterator<MessageListener> it = this.mListeners.iterator();
                while (it.hasNext()) {
                    if (it.next() == messageListener) {
                        it.remove();
                    }
                }
            }
        }
    }

    public static void notifyMessageSend(ChatChannel chatChannel, MsgItem msgItem) {
        if (ChatUIManager.enableChatUI()) {
            getInstance().onMessageSend(chatChannel, msgItem);
        }
    }

    public static void notifyScrollText(MsgItem msgItem) {
        if (ChatUIManager.enableChatUI()) {
            getInstance().onScrollText(msgItem);
        }
    }

    public static void notifyLoadMore(ChatChannel chatChannel, int i, int i2, int i3) {
        if (ChatUIManager.enableChatUI()) {
            if (i > 0) {
                getInstance().onLoadMore(chatChannel);
            }
            if (i2 > 0) {
                getInstance().onLoadMore(ChannelManager.getInstance().getCountrySysChannel());
            }
            if (i3 > 0) {
                getInstance().onLoadMore(ChannelManager.getInstance().getAllianceSysChannel());
            }
        }
    }
}
