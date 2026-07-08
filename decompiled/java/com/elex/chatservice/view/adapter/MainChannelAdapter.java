package com.elex.chatservice.view.adapter;

import android.view.View;
import android.view.ViewGroup;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.ChannelListItem;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.view.ChannelListActivity;
import com.elex.chatservice.view.ChannelListFragment;

/* JADX INFO: loaded from: classes3.dex */
public class MainChannelAdapter extends ChannelAdapter {
    public static final String[] MAIN_CHANNEL_ORDERS = {"message", MailManager.CHANNELID_DRIFTING_BOTTLE, MailManager.CHANNELID_NEAR_BY, "alliance", MailManager.CHANNELID_FIGHT, "event", MailManager.CHANNELID_NOTICE, MailManager.CHANNELID_STUDIO, MailManager.CHANNELID_SYSTEM, MailManager.CHANNELID_DRAGON_TOWER, MailManager.CHANNELID_RECYCLE_BIN, MailManager.CHANNELID_MOD, MailManager.CHANNELID_RESOURCE, MailManager.CHANNELID_MONSTER, MailManager.CHANNELID_NEW_WORLD_BOSS, MailManager.CHANNELID_KNIGHT};
    private static final String TAG = "MainChannelAdapter";

    public MainChannelAdapter(ChannelListActivity channelListActivity, ChannelListFragment channelListFragment) {
        super(channelListActivity, channelListFragment);
        reloadData();
    }

    @Override // com.elex.chatservice.view.adapter.AbstractMailListAdapter
    public void reloadData() {
        SDKLog.d(TAG, "MainChannelAdapter reloadData");
        this.list.clear();
        this.list.addAll(ChannelManager.getInstance().getAllMailChannel());
        refreshOrder();
        this.fragment.setNoMailTipVisible(this.list.size() <= 0);
    }

    @Override // com.elex.chatservice.view.adapter.ChannelAdapter, com.elex.chatservice.view.adapter.AbstractMailListAdapter, android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        ChatChannel chatChannel = (ChatChannel) getItem(i);
        if (chatChannel != null) {
            chatChannel.refreshRenderData();
        }
        return super.getView(i, view, viewGroup);
    }

    @Override // com.elex.chatservice.view.adapter.ChannelAdapter, com.elex.chatservice.view.adapter.AbstractMailListAdapter, android.widget.BaseAdapter, android.widget.Adapter
    public int getItemViewType(int i) {
        if (ChatServiceController.isNewMailUIEnable) {
            ChannelListItem item = getItem(i);
            if (item != null && (item instanceof ChatChannel)) {
                ChatChannel chatChannel = (ChatChannel) item;
                if (!chatChannel.channelID.equals(MailManager.CHANNELID_MONSTER) && !chatChannel.channelID.equals(MailManager.CHANNELID_MOD) && !chatChannel.channelID.equals(MailManager.CHANNELID_RESOURCE) && !chatChannel.channelID.equals(MailManager.CHANNELID_KNIGHT) && !chatChannel.channelID.equals(MailManager.CHANNELID_NEW_WORLD_BOSS) && !chatChannel.channelID.equals(MailManager.CHANNELID_RESOURCE_HELP) && !chatChannel.channelID.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
                    return (chatChannel != null && chatChannel.isRewardAllChannel() && chatChannel.hasMailDataInDBByType(4)) ? 4 : 3;
                }
                if (chatChannel.channelID.equals(MailManager.CHANNELID_RECYCLE_BIN) && (chatChannel.hasSysMailInList() || chatChannel.hasMailDataInDB())) {
                    return 5;
                }
            }
            return 0;
        }
        ChannelListItem item2 = getItem(i);
        return (item2 == null || item2.isUnread()) ? 2 : 1;
    }

    @Override // com.elex.chatservice.view.adapter.AbstractMailListAdapter
    public void refreshOrder() {
        if (ChatServiceController.isNewMailUIEnable) {
            for (int length = MAIN_CHANNEL_ORDERS.length - 1; length >= 0; length--) {
                String str = MAIN_CHANNEL_ORDERS[length];
                int i = 0;
                while (true) {
                    if (i >= this.list.size()) {
                        break;
                    }
                    ChatChannel chatChannel = (ChatChannel) this.list.get(i);
                    if (chatChannel != null && chatChannel.channelID.equals(str)) {
                        moveToHead(i);
                        break;
                    }
                    i++;
                }
            }
            notifyDataSetChangedOnUI();
            return;
        }
        super.refreshOrder();
    }

    private void moveToHead(int i) {
        this.list.add(0, this.list.remove(i));
    }
}
