package com.elex.chatservice.view.adapter;

import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.ChannelListItem;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ResUtil;
import com.elex.chatservice.util.SortUtil;
import com.elex.chatservice.view.ChannelListActivity;
import com.elex.chatservice.view.ChannelListFragment;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class SysMailAdapter extends AbstractMailListAdapter {
    public static final int VIEW_TYPE_DELETE = 1;
    public static final int VIEW_TYPE_NONE = 0;
    public static final int VIEW_TYPE_READ = 3;
    public static final int VIEW_TYPE_READ_AND_DELETE = 2;
    public static final int VIEW_TYPE_RECYCLE_TIP = 4;
    public ChatChannel parentChannel;

    @Override // com.elex.chatservice.view.adapter.AbstractMailListAdapter, android.widget.BaseAdapter, android.widget.Adapter
    public int getViewTypeCount() {
        return 5;
    }

    public SysMailAdapter(ChannelListActivity channelListActivity, ChannelListFragment channelListFragment) {
        super(channelListActivity, channelListFragment);
        reloadData();
    }

    @Override // com.elex.chatservice.view.adapter.AbstractMailListAdapter
    public boolean hasMoreData() {
        return !MailManager.hasMoreNewMailToGet && this.parentChannel.getSysMailCountInDB() > this.parentChannel.mailDataList.size();
    }

    @Override // com.elex.chatservice.view.adapter.AbstractMailListAdapter
    public boolean hasMoreUnreadData() {
        return !MailManager.hasMoreNewMailToGet && this.parentChannel.getUnreadSysMailCountInDB() > this.parentChannel.getUnreadCountInMailList();
    }

    @Override // com.elex.chatservice.view.adapter.AbstractMailListAdapter
    public synchronized void loadMoreData() {
        if (StringUtils.isNotEmpty(this.parentChannel.channelID) && this.parentChannel.channelID.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
            ChannelManager channelManager = ChannelManager.getInstance();
            ChatChannel chatChannel = this.parentChannel;
            channelManager.loadMoreRecycleBinMailFromDB(chatChannel, chatChannel.latestLoadedMailRecycleTime);
        } else {
            ChannelManager channelManager2 = ChannelManager.getInstance();
            ChatChannel chatChannel2 = this.parentChannel;
            channelManager2.loadMoreSysMailFromDB(chatChannel2, chatChannel2.latestLoadedMailCreateTime);
        }
    }

    @Override // com.elex.chatservice.view.adapter.AbstractMailListAdapter
    public synchronized void loadMoreUnreadData() {
        MailData mailData = this.parentChannel.mailDataList.size() > 0 ? this.parentChannel.mailDataList.get(this.parentChannel.mailDataList.size() - 1) : null;
        ChannelManager.getInstance().loadMoreUnreadSysMailFromDB(this.parentChannel, mailData != null ? mailData.getCreateTime() : -1L);
    }

    @Override // com.elex.chatservice.view.adapter.AbstractMailListAdapter
    public void reloadData() {
        this.parentChannel = ChannelManager.getInstance().getChannel(this.context.channelType, this.fragment.channelId);
        if ((this.list.size() < 20 && !this.fragment.mailReadStateChecked && this.parentChannel.mailDataList.size() < 20 && hasMoreData()) || (this.fragment.mailReadStateChecked && this.parentChannel.getUnreadCountInMailList() < 20 && hasMoreUnreadData())) {
            this.context.showProgressBar();
            this.isLoadingMore = true;
            if (this.fragment.mailReadStateChecked) {
                loadMoreUnreadData();
                return;
            } else {
                loadMoreData();
                return;
            }
        }
        refreshAdapterList();
    }

    @Override // com.elex.chatservice.view.adapter.AbstractMailListAdapter
    public void refreshAdapterList() {
        ChatChannel chatChannel;
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        this.list.clear();
        if (this.context.channelType != -1 && !this.fragment.channelId.equals("") && (chatChannel = this.parentChannel) != null && chatChannel.mailDataList != null) {
            if (this.fragment.mailReadStateChecked) {
                for (int i = 0; i < this.parentChannel.mailDataList.size(); i++) {
                    MailData mailData = this.parentChannel.mailDataList.get(i);
                    if (mailData != null && mailData.isUnread()) {
                        this.list.add(mailData);
                    }
                }
            } else {
                this.list.addAll(this.parentChannel.mailDataList);
            }
        }
        refreshOrder();
        this.fragment.setNoMailTipVisible(this.list.size() <= 0);
    }

    @Override // com.elex.chatservice.view.adapter.AbstractMailListAdapter
    public void refreshOrder() {
        if (StringUtils.isNotEmpty(this.fragment.channelId) && this.fragment.channelId.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
            SortUtil.getInstance().sortByRecycleTime(this.list, ChannelListItem.class);
            notifyDataSetChangedOnUI();
        } else {
            super.refreshOrder();
        }
    }

    @Override // com.elex.chatservice.view.adapter.AbstractMailListAdapter, android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        View viewInflate;
        int itemViewType = getItemViewType(i);
        if (view != null) {
            viewInflate = view;
        } else if (itemViewType == 4) {
            viewInflate = View.inflate(this.context, R.layout.cs__list_text_item, null);
            viewInflate.setTag((TextView) viewInflate.findViewById(R.id.recycle_mail_tip));
        } else {
            if (ConfigManager.getInstance().needRTL()) {
                viewInflate = View.inflate(this.context, R.layout.cs__channel_list_item_mail_ar, null);
            } else {
                viewInflate = View.inflate(this.context, R.layout.cs__channel_list_item_mail, null);
            }
            viewInflate.setTag(new MailViewHolder(viewInflate));
        }
        if (itemViewType == 4) {
            TextView textView = (TextView) viewInflate.getTag();
            if (textView != null) {
                textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_RECYCLE_CHANNEL));
            }
        } else {
            MailData mailData = (MailData) getItem(i);
            if (mailData != null) {
                MailViewHolder mailViewHolder = (MailViewHolder) viewInflate.getTag();
                int colorByChannelId = ChatServiceController.isNewMailUIEnable ? MailManager.getColorByChannelId(this.parentChannel.channelID) : 0;
                if (mailViewHolder.top_item_divider != null) {
                    if (this.parentChannel.channelID.equals(MailManager.CHANNELID_RECYCLE_BIN) && i == 1) {
                        mailViewHolder.top_item_divider.setVisibility(0);
                    } else {
                        mailViewHolder.top_item_divider.setVisibility(4);
                    }
                }
                mailViewHolder.setContent(this.context, mailData, false, null, mailData.nameText, mailData.contentText, mailData.timeText, this.fragment.isInEditMode(), i, colorByChannelId);
                setIcon(mailData, mailViewHolder.item_icon);
                refreshMenu();
            }
        }
        return viewInflate;
    }

    private int getItemType(ChannelListItem channelListItem) {
        MailData mailData;
        if (channelListItem == null || !(channelListItem instanceof MailData) || (mailData = (MailData) channelListItem) == null || mailData.isLock()) {
            return 0;
        }
        return mailData.isUnread() ? 2 : 1;
    }

    @Override // com.elex.chatservice.view.adapter.AbstractMailListAdapter, android.widget.BaseAdapter, android.widget.Adapter
    public int getItemViewType(int i) {
        if (!this.parentChannel.channelID.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
            return getItemType(getItem(i));
        }
        if (i == 0) {
            return 4;
        }
        return getItemType(getItem(i));
    }

    private void setIcon(MailData mailData, ImageView imageView) {
        String str = mailData.mailIcon;
        if (str.equals("")) {
            int id = ResUtil.getId(this.context, "drawable", "g044");
            if (id != 0) {
                try {
                    imageView.setImageDrawable(this.context.getResources().getDrawable(id));
                    return;
                } catch (Exception e) {
                    LogUtil.printException(e);
                    return;
                }
            }
            return;
        }
        int id2 = ResUtil.getId(this.context, "drawable", str);
        try {
            if (id2 != 0) {
                imageView.setImageDrawable(this.context.getResources().getDrawable(id2));
            } else {
                int id3 = ResUtil.getId(this.context, "drawable", "g044");
                if (id3 != 0) {
                    imageView.setImageDrawable(this.context.getResources().getDrawable(id3));
                }
            }
        } catch (Exception e2) {
            LogUtil.printException(e2);
        }
    }

    @Override // com.elex.chatservice.view.adapter.AbstractMailListAdapter
    public void destroy() {
        this.parentChannel = null;
        super.destroy();
    }
}
