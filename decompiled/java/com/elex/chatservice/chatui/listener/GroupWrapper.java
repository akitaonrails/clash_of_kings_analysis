package com.elex.chatservice.chatui.listener;

import android.text.TextUtils;
import com.elex.chatservice.chatui.ChatUIManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.RoomGroupCmd;
import com.elex.chatservice.model.RoomInfoCommand;
import com.elex.chatservice.model.RoomPushData;
import com.elex.chatservice.net.IChatListener;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public class GroupWrapper implements IChatListener {
    private static final String TAG = "GroupWrapper";
    private static volatile GroupWrapper sInstance;
    private final List<GroupListener> mListeners;

    @Override // com.elex.chatservice.net.IChatListener
    public void onReceiveChatCmd(RoomGroupCmd roomGroupCmd, ChatChannel chatChannel, MsgItem msgItem) {
    }

    /* synthetic */ GroupWrapper(AnonymousClass1 anonymousClass1) {
        this();
    }

    private static class Instance {
        public static final GroupWrapper instance = new GroupWrapper(null);

        private Instance() {
        }
    }

    public static GroupWrapper getInstance() {
        return Instance.instance;
    }

    private GroupWrapper() {
        this.mListeners = new ArrayList();
    }

    /* JADX INFO: renamed from: com.elex.chatservice.chatui.listener.GroupWrapper$1, reason: invalid class name */
    static /* synthetic */ class AnonymousClass1 {
        static final /* synthetic */ int[] $SwitchMap$com$elex$chatservice$model$RoomGroupCmd;

        static {
            int[] iArr = new int[RoomGroupCmd.values().length];
            $SwitchMap$com$elex$chatservice$model$RoomGroupCmd = iArr;
            try {
                iArr[RoomGroupCmd.ROOMGROUP_CREATE.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                $SwitchMap$com$elex$chatservice$model$RoomGroupCmd[RoomGroupCmd.ROOMGROUP_INVITE.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
            try {
                $SwitchMap$com$elex$chatservice$model$RoomGroupCmd[RoomGroupCmd.ROOMGROUP_MODIFYNAME.ordinal()] = 3;
            } catch (NoSuchFieldError unused3) {
            }
            try {
                $SwitchMap$com$elex$chatservice$model$RoomGroupCmd[RoomGroupCmd.ROOMGROUP_KICK.ordinal()] = 4;
            } catch (NoSuchFieldError unused4) {
            }
            try {
                $SwitchMap$com$elex$chatservice$model$RoomGroupCmd[RoomGroupCmd.ROOMGROUP_QUIT.ordinal()] = 5;
            } catch (NoSuchFieldError unused5) {
            }
        }
    }

    public void notifyGroupCmd(RoomGroupCmd roomGroupCmd, RoomInfoCommand roomInfoCommand, ChatChannel chatChannel) {
        if (ChatUIManager.enableChatUI()) {
            int i = AnonymousClass1.$SwitchMap$com$elex$chatservice$model$RoomGroupCmd[roomGroupCmd.ordinal()];
            if (i == 1) {
                notifyGroupCreate(chatChannel);
                return;
            }
            if (i == 2) {
                notifyGroupInvite(chatChannel, roomInfoCommand.members);
                return;
            }
            if (i == 3) {
                notifyGroupNameChange(chatChannel, chatChannel.customName);
            } else if (i == 4) {
                notifyGroupKick(chatChannel, roomInfoCommand.members);
            } else {
                if (i != 5) {
                    return;
                }
                notifyGroupQuit(chatChannel);
            }
        }
    }

    public void notifyGroupPush(RoomPushData roomPushData, ChatChannel chatChannel) {
        if (ChatUIManager.enableChatUI()) {
            switch (roomPushData.type) {
                case 101:
                    notifyGroupCreate(chatChannel);
                    break;
                case 102:
                    notifyGroupInvite(chatChannel, null);
                    break;
                case 103:
                    notifyGroupKick(chatChannel, roomPushData.msg);
                    break;
                case 104:
                    notifyGroupQuit(chatChannel);
                    break;
                case 105:
                    notifyGroupNameChange(chatChannel, roomPushData.msg);
                    break;
            }
        }
    }

    private void notifyGroupCreate(ChatChannel chatChannel) {
        if (chatChannel == null || TextUtils.isEmpty(chatChannel.channelID)) {
            return;
        }
        synchronized (this) {
            for (GroupListener groupListener : this.mListeners) {
                if (groupListener != null) {
                    groupListener.onGroupCreate(chatChannel.channelID, chatChannel.channelType, chatChannel.roomOwner);
                }
            }
        }
    }

    private void notifyGroupInvite(ChatChannel chatChannel, String str) {
        if (chatChannel == null || TextUtils.isEmpty(chatChannel.channelID)) {
            return;
        }
        synchronized (this) {
            for (GroupListener groupListener : this.mListeners) {
                if (groupListener != null) {
                    groupListener.onGroupInvite(chatChannel.channelID, str);
                }
            }
        }
    }

    private void notifyGroupKick(ChatChannel chatChannel, String str) {
        if (chatChannel == null || TextUtils.isEmpty(chatChannel.channelID)) {
            return;
        }
        synchronized (this) {
            for (GroupListener groupListener : this.mListeners) {
                if (groupListener != null) {
                    groupListener.onGroupKick(chatChannel.channelID, str);
                }
            }
        }
    }

    private void notifyGroupNameChange(ChatChannel chatChannel, String str) {
        if (chatChannel == null || TextUtils.isEmpty(chatChannel.channelID)) {
            return;
        }
        synchronized (this) {
            for (GroupListener groupListener : this.mListeners) {
                if (groupListener != null) {
                    groupListener.onGroupRename(chatChannel.channelID, str);
                }
            }
        }
    }

    private void notifyGroupQuit(ChatChannel chatChannel) {
        if (chatChannel == null || TextUtils.isEmpty(chatChannel.channelID)) {
            return;
        }
        synchronized (this) {
            for (GroupListener groupListener : this.mListeners) {
                if (groupListener != null) {
                    groupListener.onGroupQuit(chatChannel.channelID);
                }
            }
        }
    }

    public void registerGroupListener(GroupListener groupListener) {
        if (groupListener != null) {
            synchronized (this) {
                this.mListeners.add(groupListener);
            }
        }
    }

    public void removeGroupListener(GroupListener groupListener) {
        if (groupListener != null) {
            synchronized (this) {
                Iterator<GroupListener> it = this.mListeners.iterator();
                while (it.hasNext()) {
                    if (it.next() == groupListener) {
                        it.remove();
                    }
                }
            }
        }
    }
}
