package com.elex.chatservice.view.adapter;

import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.ChannelListItem;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.SortUtil;
import com.elex.chatservice.view.ChannelListActivity;
import com.elex.chatservice.view.ChannelListFragment;
import com.elex.chatservice.view.MainListFragment;
import com.elex.chatservice.view.MsgMailListFragment;
import java.util.ArrayList;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class AbstractMailListAdapter extends BaseAdapter {
    public static final int VIEW_TYPE_CLEAR = 5;
    public static final int VIEW_TYPE_DELETE = 1;
    public static final int VIEW_TYPE_NONE = 0;
    public static final int VIEW_TYPE_READ = 3;
    public static final int VIEW_TYPE_READ_AND_DELETE = 2;
    public static final int VIEW_TYPE_READ_AND_REWARD = 4;
    protected ChannelListActivity context;
    public ChannelListFragment fragment;
    public boolean isLoadingMore;
    public ArrayList<ChannelListItem> list = new ArrayList<>();

    @Override // android.widget.Adapter
    public long getItemId(int i) {
        return i;
    }

    @Override // android.widget.BaseAdapter, android.widget.Adapter
    public int getItemViewType(int i) {
        return 3;
    }

    @Override // android.widget.BaseAdapter, android.widget.Adapter
    public int getViewTypeCount() {
        return 6;
    }

    public boolean hasMoreData() {
        return false;
    }

    public boolean hasMoreUnreadData() {
        return false;
    }

    public void refreshAdapterList() {
    }

    public void reloadData() {
    }

    public AbstractMailListAdapter(ChannelListActivity channelListActivity, ChannelListFragment channelListFragment) {
        this.context = channelListActivity;
        this.fragment = channelListFragment;
    }

    public void refreshOrder() {
        SortUtil.getInstance().refreshListOrder(this.list, ChannelListItem.class);
        notifyDataSetChangedOnUI();
    }

    public synchronized void loadMoreData() {
    }

    public synchronized void loadMoreUnreadData() {
    }

    @Override // android.widget.Adapter
    public int getCount() {
        ChannelListFragment channelListFragment = this.fragment;
        if (channelListFragment != null && StringUtils.isNotEmpty(channelListFragment.channelId) && this.fragment.channelId.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
            ArrayList<ChannelListItem> arrayList = this.list;
            if (arrayList != null) {
                return arrayList.size() + 1;
            }
            return 1;
        }
        ArrayList<ChannelListItem> arrayList2 = this.list;
        if (arrayList2 != null) {
            return arrayList2.size();
        }
        return 0;
    }

    @Override // android.widget.Adapter
    public ChannelListItem getItem(int i) {
        ChannelListFragment channelListFragment = this.fragment;
        if (channelListFragment != null && StringUtils.isNotEmpty(channelListFragment.channelId) && this.fragment.channelId.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
            int i2 = i - 1;
            if (i2 < 0 || i2 >= this.list.size()) {
                return null;
            }
            return this.list.get(i2);
        }
        if (i < 0 || i >= this.list.size()) {
            return null;
        }
        return this.list.get(i);
    }

    @Override // android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        View viewInflate;
        View viewInflate2;
        if (view != null) {
            return view;
        }
        if (ChatServiceController.isNewMailUIEnable) {
            ChannelListFragment channelListFragment = this.fragment;
            if ((channelListFragment instanceof MainListFragment) && !(channelListFragment instanceof MsgMailListFragment)) {
                if (ConfigManager.getInstance().needRTL()) {
                    viewInflate2 = View.inflate(this.context, R.layout.cs__channel_list_item_category_ar, null);
                } else {
                    viewInflate2 = View.inflate(this.context, R.layout.cs__channel_list_item_category, null);
                }
                View view2 = viewInflate2;
                view2.setTag(new CategoryViewHolder(view2));
                return view2;
            }
            if (ConfigManager.getInstance().needRTL()) {
                viewInflate = View.inflate(this.context, R.layout.cs__channel_list_item_mail_ar, null);
            } else {
                viewInflate = View.inflate(this.context, R.layout.cs__channel_list_item_mail, null);
            }
            View view3 = viewInflate;
            view3.setTag(new MailViewHolder(view3));
            return view3;
        }
        View viewInflate3 = View.inflate(this.context, R.layout.cs__channel_list_item, null);
        viewInflate3.setTag(new MailViewHolder(viewInflate3));
        return viewInflate3;
    }

    protected void refreshMenu() {
        if (this.fragment.isInEditMode()) {
            this.fragment.getListView().smoothCloseMenu();
            this.fragment.getListView().setSwipEnable(false);
        } else {
            this.fragment.getListView().setSwipEnable(true);
        }
    }

    public void notifyDataSetChangedOnUI() {
        ChannelListActivity channelListActivity = this.context;
        if (channelListActivity == null) {
            return;
        }
        channelListActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.adapter.AbstractMailListAdapter.1
            @Override // java.lang.Runnable
            public void run() {
                try {
                    AbstractMailListAdapter.this.notifyDataSetChanged();
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public void destroy() {
        this.list.clear();
        notifyDataSetChanged();
        this.fragment = null;
        this.context = null;
        this.list = null;
    }
}
