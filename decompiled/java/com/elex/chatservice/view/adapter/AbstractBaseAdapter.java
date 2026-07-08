package com.elex.chatservice.view.adapter;

import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import com.elex.chatservice.model.ChannelListItem;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.SortUtil;
import com.elex.chatservice.view.AbstractBaseActivity;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class AbstractBaseAdapter extends BaseAdapter {
    public static final int ITEM_VIEW_TYPE_LOADING_MORE = 1;
    public static final int ITEM_VIEW_TYPE_SWIPE_MENU = 0;
    public static final int ITEM_VIEW_TYPE_TIP = 2;
    public static final String[] MAIN_CHANNEL_ORDERS = {"message", MailManager.CHANNELID_DRIFTING_BOTTLE, MailManager.CHANNELID_NEAR_BY, "alliance", MailManager.CHANNELID_FIGHT, "event", MailManager.CHANNELID_NOTICE, MailManager.CHANNELID_STUDIO, MailManager.CHANNELID_SYSTEM, MailManager.CHANNELID_DRAGON_TOWER, MailManager.CHANNELID_RECYCLE_BIN, MailManager.CHANNELID_MOD, MailManager.CHANNELID_RESOURCE, MailManager.CHANNELID_MONSTER, MailManager.CHANNELID_NEW_WORLD_BOSS, MailManager.CHANNELID_KNIGHT};
    protected static final int VIEW_TYPE_DISABLE = 1;
    protected static final int VIEW_TYPE_ENABLE = 0;
    public String channelId;
    public int channelType;
    public AbstractBaseActivity context;
    public LayoutInflater inflater;
    public boolean isLoadingMore;
    public List<ChannelListItem> list = null;

    @Override // android.widget.Adapter
    public long getItemId(int i) {
        return i;
    }

    @Override // android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        return null;
    }

    public boolean hasMoreData() {
        return false;
    }

    public boolean hasMoreUnreadData() {
        return false;
    }

    public void loadMoreData() {
    }

    public void loadMoreUnreadData() {
    }

    public void refreshAdapterList() {
    }

    public void reloadData() {
    }

    protected boolean swipeEnableByViewType(int i) {
        return i == 0 || i != 1;
    }

    public AbstractBaseAdapter(AbstractBaseActivity abstractBaseActivity, int i, String str) {
        this.channelType = i;
        this.channelId = str;
        this.context = abstractBaseActivity;
        this.inflater = (LayoutInflater) abstractBaseActivity.getSystemService("layout_inflater");
    }

    @Override // android.widget.Adapter
    public int getCount() {
        List<ChannelListItem> list = this.list;
        if (list != null) {
            return list.size();
        }
        return 0;
    }

    public void notifyDataSetChangedOnUI() {
        AbstractBaseActivity abstractBaseActivity = this.context;
        if (abstractBaseActivity == null) {
            return;
        }
        abstractBaseActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.adapter.AbstractBaseAdapter.1
            @Override // java.lang.Runnable
            public void run() {
                LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
                AbstractBaseAdapter.this.context.notifyDataSetChanged();
            }
        });
    }

    public void refreshMenu() {
        if (this.context.isInEditMode()) {
            this.context.getListView().smoothCloseMenu();
            this.context.getListView().setSwipEnable(false);
        } else {
            this.context.getListView().setSwipEnable(true);
        }
    }

    public void refreshOrder() {
        SortUtil.getInstance().refreshListOrder(this.list, ChannelListItem.class);
        notifyDataSetChangedOnUI();
    }

    @Override // android.widget.Adapter
    public Object getItem(int i) {
        if (i < 0 || i >= this.list.size()) {
            return null;
        }
        return this.list.get(i);
    }
}
