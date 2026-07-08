package com.elex.chatservice.view.recyclerrefreshview;

import android.graphics.Color;
import android.graphics.drawable.ColorDrawable;
import android.os.Bundle;
import android.widget.LinearLayout;
import com.alibaba.fastjson.asm.Opcodes;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.model.ChannelListItem;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.RecyclerSwipeMenu;
import com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.RecyclerSwipeMenuCreator;
import com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.RecyclerSwipeMenuItem;
import com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuHandle;
import com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuRecyclerListView;
import com.parse.ParseException;
import java.util.List;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class RecyclerSysMailActivity extends AbstractRecyclerActivity {
    public static final int MENU_TYPE_DELETE = 1;
    public static final int MENU_TYPE_READ = 0;

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity, com.elex.chatservice.view.actionbar.RecyclerActionBarActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        showEditButton(true);
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    public void openItem(ChannelListItem channelListItem) {
        if (channelListItem instanceof MailData) {
            MailManager.getInstance().openMail((MailData) channelListItem);
        }
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    protected void adjustSizeExtend() {
        if (this.actionbar_editButton != null) {
            LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) this.actionbar_editButton.getLayoutParams();
            layoutParams.width = (int) (ConfigManager.scaleRatioButton * 124.0d);
            layoutParams.height = (int) (ConfigManager.scaleRatioButton * 48.0d);
            this.actionbar_editButton.setLayoutParams(layoutParams);
        }
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    public void createAdapter() {
        this.adapter = new RecyclerSysMailAdapter(this, this.channelType, this.channelId);
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    public RecyclerSwipeMenuCreator initSwipeMenuCreator() {
        return new RecyclerSwipeMenuCreator() { // from class: com.elex.chatservice.view.recyclerrefreshview.RecyclerSysMailActivity.1
            @Override // com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.RecyclerSwipeMenuCreator
            public void create(RecyclerSwipeMenu recyclerSwipeMenu) {
                int iDip2px = (int) (((double) ScaleUtil.dip2px(80.0f)) * ConfigManager.scaleRatio * RecyclerSysMailActivity.this.getScreenCorrectionFactor());
                int adjustTextSize = ScaleUtil.getAdjustTextSize(14.0f, ConfigManager.scaleRatio * RecyclerSysMailActivity.this.getScreenCorrectionFactor());
                RecyclerSwipeMenuItem recyclerSwipeMenuItem = new RecyclerSwipeMenuItem(RecyclerSysMailActivity.this.getBaseContext());
                recyclerSwipeMenuItem.setBackground(new ColorDrawable(Color.rgb(ParseException.OPERATION_FORBIDDEN, ParseException.OPERATION_FORBIDDEN, ParseException.OPERATION_FORBIDDEN)));
                recyclerSwipeMenuItem.setTitle(LanguageManager.getLangByKey(LanguageKeys.MENU_MARKASREAD));
                recyclerSwipeMenuItem.setTitleSize(adjustTextSize);
                recyclerSwipeMenuItem.setTitleColor(-1);
                recyclerSwipeMenuItem.setWidth(iDip2px);
                recyclerSwipeMenuItem.setMenuType(0);
                recyclerSwipeMenu.addMenuItem(recyclerSwipeMenuItem);
                RecyclerSwipeMenuItem recyclerSwipeMenuItem2 = new RecyclerSwipeMenuItem(RecyclerSysMailActivity.this.getBaseContext());
                recyclerSwipeMenuItem2.setBackground(new ColorDrawable(Color.rgb(Opcodes.GETFIELD, 0, 0)));
                recyclerSwipeMenuItem2.setTitle(LanguageManager.getLangByKey("108523"));
                recyclerSwipeMenuItem2.setTitleSize(adjustTextSize);
                recyclerSwipeMenuItem2.setTitleColor(-1);
                recyclerSwipeMenuItem2.setWidth(iDip2px);
                recyclerSwipeMenuItem2.setMenuType(1);
                recyclerSwipeMenu.addMenuItem(recyclerSwipeMenuItem2);
            }
        };
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    public SwipeMenuRecyclerListView.OnMenuItemClickListener initSwipeMenuItemClickListener() {
        return new SwipeMenuRecyclerListView.OnMenuItemClickListener() { // from class: com.elex.chatservice.view.recyclerrefreshview.RecyclerSysMailActivity.2
            @Override // com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuRecyclerListView.OnMenuItemClickListener
            public boolean onMenuItemClick(int i, RecyclerSwipeMenu recyclerSwipeMenu, int i2) {
                RecyclerSwipeMenuItem menuItem = recyclerSwipeMenu.getMenuItem(i2);
                if (menuItem != null) {
                    int menuType = menuItem.getMenuType();
                    if (menuType == 0) {
                        RecyclerSysMailActivity.this.onReadMenuClick(i);
                    } else if (menuType == 1) {
                        RecyclerSysMailActivity.this.onDeleteMenuClick(i);
                    }
                }
                return true;
            }
        };
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    protected void onReadMenuClick(int i) {
        if (ChatServiceController.getInstance().isInDummyHost()) {
            readDummyItem(i);
        } else {
            readSysMail(i);
        }
    }

    private void readSysMail(int i) {
        MailData mailData;
        if (this.adapter.getItemCount() > 0 && (mailData = (MailData) this.adapter.getItem(i)) != null) {
            actualReadSingleSysMail(mailData);
        }
    }

    public void actualReadSingleSysMail(MailData mailData) {
        readSystemMail(mailData);
        if (this.adapter != null) {
            this.adapter.notifyDataSetChangedOnUI();
        }
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    public void setTitleLabel() {
        ChatChannel channel;
        if (!StringUtils.isNotEmpty(this.channelId) || (channel = ChannelManager.getInstance().getChannel(4, this.channelId)) == null) {
            return;
        }
        this.titleLabel.setText(channel.nameText);
    }

    public void updateMailDataList(MailData mailData) {
        if (mailData == null || this.adapter == null || !StringUtils.isNotEmpty(this.channelId) || !mailData.getChannelId().equals(this.channelId)) {
            return;
        }
        boolean z = false;
        MailData mailData2 = null;
        int i = 0;
        while (true) {
            if (i < this.adapter.list.size()) {
                mailData2 = (MailData) this.adapter.list.get(i);
                if (mailData2 != null && mailData2.getUid().equals(mailData.getUid())) {
                    z = true;
                    break;
                }
                i++;
            } else {
                break;
            }
        }
        if (mailData2 == null || !z) {
            return;
        }
        this.adapter.list.remove(mailData2);
        this.adapter.list.add(mailData);
        this.adapter.refreshOrder();
    }

    public void refreshMailDataList(MailData mailData) {
        if (this.adapter != null && StringUtils.isNotEmpty(this.channelId) && mailData != null && StringUtils.isNotEmpty(mailData.getChannelId()) && mailData.getChannelId().equals(this.channelId)) {
            this.adapter.list.add(mailData);
            this.adapter.refreshOrder();
        }
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    public void refreshScrollLoadEnabled() {
        if (this.channelListPullView.isPullLoadEnabled()) {
            this.channelListPullView.setPullLoadEnabled(false);
        }
        if (this.channelListPullView.isPullRefreshEnabled()) {
            this.channelListPullView.setPullRefreshEnabled(false);
        }
        if (this.adapter != null && ((this.mailReadStateChecked && this.adapter.hasMoreUnreadData()) || (!this.mailReadStateChecked && this.adapter.hasMoreData()))) {
            if (this.channelListPullView.isScrollLoadEnabled()) {
                return;
            }
            this.channelListPullView.setScrollLoadEnabled(true);
        } else if (this.channelListPullView.isScrollLoadEnabled()) {
            this.channelListPullView.setScrollLoadEnabled(false);
        }
    }

    private void readSystemMail(MailData mailData) {
        if (mailData.isUnread()) {
            mailData.setStatus(1);
            JniController.getInstance().excuteJNIVoidMethod("readMail", new Object[]{mailData.getUid(), Integer.valueOf(mailData.getType())});
            ChatChannel channel = ChannelManager.getInstance().getChannel(this.channelType, this.channelId);
            if (channel != null && StringUtils.isNotEmpty(mailData.getRewardId()) && mailData.getRewardStatus() == 1) {
                refreshRewardMailChannel(mailData, channel);
            } else {
                DBManager.getInstance().updateMail(mailData);
            }
            if (channel != null) {
                if (channel.unreadCount > 0) {
                    channel.unreadCount--;
                    ChannelManager.getInstance().calulateAllChannelUnreadNum();
                }
                channel.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
                DBManager.getInstance().updateChannel(channel);
            }
        }
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    public void comfirmOperateMutiMail(List<ChannelListItem> list, int i) {
        if (i == 1) {
            actualDeleteSysMails(list);
        } else if (i == 2) {
            actualRewardSysMails(list);
        }
    }

    private void actualDeleteSysMails(List<ChannelListItem> list) {
        ChatChannel channel = null;
        String strAppendStr = "";
        boolean z = false;
        char c = 0;
        for (int i = 0; i < list.size(); i++) {
            MailData mailData = (MailData) list.get(i);
            if (mailData != null && mailData.channel.channelType == 4) {
                if (mailData.canDelete()) {
                    channel = ChannelManager.getInstance().getChannel(4, mailData.getChannelId());
                    strAppendStr = ChannelManager.appendStr(strAppendStr, mailData.getUid());
                    if (channel != null && StringUtils.isNotEmpty(mailData.getUid())) {
                        if (!z && mailData.getType() == 8) {
                            z = true;
                        }
                        ChannelManager.getInstance().deleteSysMailFromChannel(channel, mailData, true);
                    }
                    this.adapter.list.remove(mailData);
                    if (c == 0) {
                        c = 1;
                    }
                } else if (c == 1) {
                    c = 2;
                }
            }
        }
        if (z) {
            DBManager.getInstance().getDetectMailInfo();
        }
        ChannelManager.getInstance().calulateAllChannelUnreadNum();
        if (c == 1 || c == 2) {
            this.adapter.notifyDataSetChangedOnUI();
        }
        if (channel != null && channel.mailDataList.size() == 0) {
            ChannelManager.getInstance().deleteChannel(channel);
        }
        if (StringUtils.isNotEmpty(strAppendStr)) {
            JniController.getInstance().excuteJNIVoidMethod("deleteMutiMail", new Object[]{strAppendStr, ""});
        }
    }

    private void actualRewardSysMails(List<ChannelListItem> list) {
        String strAppendStr = "";
        for (int i = 0; i < list.size(); i++) {
            MailData mailData = (MailData) list.get(i);
            if (mailData != null && mailData.channel != null && mailData.channel.channelType == 4 && mailData.hasReward()) {
                strAppendStr = ChannelManager.appendStr(strAppendStr, mailData.getUid());
            }
        }
        if (strAppendStr.equals("")) {
            return;
        }
        JniController.getInstance().excuteJNIVoidMethod("rewardMutiMail", new Object[]{strAppendStr, ""});
    }

    private void refreshRewardMailChannel(MailData mailData, ChatChannel chatChannel) {
        if (mailData != null) {
            ChatChannel channel = ChannelManager.getInstance().getChannel(4, MailManager.CHANNELID_RECYCLE_BIN);
            if (channel != null) {
                mailData.setRecycleTime(TimeManager.getInstance().getCurrentTimeMS());
                channel.addNewMailData(mailData);
            }
            DBManager.getInstance().updateMail(mailData);
            if (chatChannel != null) {
                if (chatChannel.mailDataList != null && chatChannel.mailDataList.size() > 0) {
                    chatChannel.mailDataList.remove(mailData);
                }
                if (chatChannel.mailUidList != null && chatChannel.mailUidList.size() > 0) {
                    chatChannel.mailUidList.remove(mailData.getUid());
                }
            }
            onMailAdded();
        }
    }

    public static void onMailDataAdded(MailData mailData) {
        dataChanged = true;
        if (ChatServiceController.getRecyclerSysMailActivity() != null) {
            ChatServiceController.getRecyclerSysMailActivity().refreshMailDataList(mailData);
        }
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    public SwipeMenuHandle createSwipeMenuHandle() {
        if (this.adapter != null) {
            return new SwipeMenuHandle() { // from class: com.elex.chatservice.view.recyclerrefreshview.RecyclerSysMailActivity.3
                @Override // com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuHandle
                public int[] getCurrentItemMenuTypeList(int i) {
                    ChannelListItem item;
                    if (RecyclerSysMailActivity.this.adapter == null || (item = RecyclerSysMailActivity.this.adapter.getItem(i)) == null) {
                        return null;
                    }
                    if (item.isLock() || item.hasReward()) {
                        if (item.isUnread()) {
                            return new int[]{0};
                        }
                        return new int[0];
                    }
                    if (item.isUnread()) {
                        return new int[]{0, 1};
                    }
                    return new int[]{1};
                }
            };
        }
        return null;
    }
}
