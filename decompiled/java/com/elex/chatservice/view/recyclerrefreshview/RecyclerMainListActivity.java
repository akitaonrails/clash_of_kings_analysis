package com.elex.chatservice.view.recyclerrefreshview;

import android.graphics.Color;
import android.graphics.drawable.ColorDrawable;
import android.os.Bundle;
import android.widget.Button;
import android.widget.LinearLayout;
import com.alibaba.fastjson.asm.Opcodes;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.MenuController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.model.ChannelListItem;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.LocalConfig;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.RecyclerSwipeMenu;
import com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.RecyclerSwipeMenuCreator;
import com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.RecyclerSwipeMenuItem;
import com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuHandle;
import com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuRecyclerListView;
import com.parse.ParseException;
import java.util.ArrayList;
import java.util.List;
import java.util.Timer;
import java.util.TimerTask;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class RecyclerMainListActivity extends AbstractRecyclerActivity {
    public static final int MENU_TYPE_CLEAR_ALL = 2;
    public static final int MENU_TYPE_READ_ALL = 0;
    public static final int MENU_TYPE_REWARD_ALL = 1;
    private static final String TAG = "RecyclerMainListActivity";

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity, com.elex.chatservice.view.actionbar.RecyclerActionBarActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MAIL, "show RecyclerMainListActivity");
        this.actionbar_writeButton = (Button) findViewById(R.id.actionbar_writeButton);
        this.actionbar_writeButton.setVisibility(0);
        this.actionbar_writeButton.setOnClickListener(this);
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    protected void adjustSizeExtend() {
        if (this.actionbar_writeButton != null) {
            LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) this.actionbar_writeButton.getLayoutParams();
            layoutParams.width = (int) (ConfigManager.scaleRatioButton * 124.0d);
            layoutParams.height = (int) (ConfigManager.scaleRatioButton * 48.0d);
            this.actionbar_writeButton.setLayoutParams(layoutParams);
        }
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    public RecyclerSwipeMenuCreator initSwipeMenuCreator() {
        return new RecyclerSwipeMenuCreator() { // from class: com.elex.chatservice.view.recyclerrefreshview.RecyclerMainListActivity.1
            @Override // com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.RecyclerSwipeMenuCreator
            public void create(RecyclerSwipeMenu recyclerSwipeMenu) {
                int iDip2px = (int) (((double) ScaleUtil.dip2px(80.0f)) * ConfigManager.scaleRatio * RecyclerMainListActivity.this.getScreenCorrectionFactor());
                int adjustTextSize = ScaleUtil.getAdjustTextSize(14.0f, ConfigManager.scaleRatio * RecyclerMainListActivity.this.getScreenCorrectionFactor());
                RecyclerSwipeMenuItem recyclerSwipeMenuItem = new RecyclerSwipeMenuItem(RecyclerMainListActivity.this.getBaseContext());
                recyclerSwipeMenuItem.setBackground(new ColorDrawable(Color.rgb(ParseException.OPERATION_FORBIDDEN, ParseException.OPERATION_FORBIDDEN, ParseException.OPERATION_FORBIDDEN)));
                recyclerSwipeMenuItem.setTitle(LanguageManager.getLangByKey(LanguageKeys.MENU_MARKASREAD));
                recyclerSwipeMenuItem.setTitleSize(adjustTextSize);
                recyclerSwipeMenuItem.setTitleColor(-1);
                recyclerSwipeMenuItem.setWidth(iDip2px);
                recyclerSwipeMenuItem.setMenuType(0);
                recyclerSwipeMenu.addMenuItem(recyclerSwipeMenuItem);
                RecyclerSwipeMenuItem recyclerSwipeMenuItem2 = new RecyclerSwipeMenuItem(RecyclerMainListActivity.this.getBaseContext());
                recyclerSwipeMenuItem2.setBackground(new ColorDrawable(Color.rgb(Opcodes.IINC, 98, 44)));
                recyclerSwipeMenuItem2.setTitle(LanguageManager.getLangByKey(LanguageKeys.MENU_REWARD_ALL));
                recyclerSwipeMenuItem2.setTitleSize(adjustTextSize);
                recyclerSwipeMenuItem2.setTitleColor(-1);
                recyclerSwipeMenuItem2.setWidth(iDip2px);
                recyclerSwipeMenuItem2.setMenuType(1);
                recyclerSwipeMenu.addMenuItem(recyclerSwipeMenuItem2);
                RecyclerSwipeMenuItem recyclerSwipeMenuItem3 = new RecyclerSwipeMenuItem(RecyclerMainListActivity.this.getBaseContext());
                recyclerSwipeMenuItem3.setBackground(new ColorDrawable(Color.rgb(Opcodes.GETFIELD, 0, 0)));
                recyclerSwipeMenuItem3.setTitle(LanguageManager.getLangByKey(LanguageKeys.MENU_CLEAR));
                recyclerSwipeMenuItem3.setTitleSize(adjustTextSize);
                recyclerSwipeMenuItem3.setTitleColor(-1);
                recyclerSwipeMenuItem3.setWidth(iDip2px);
                recyclerSwipeMenuItem3.setMenuType(2);
                recyclerSwipeMenu.addMenuItem(recyclerSwipeMenuItem3);
            }
        };
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    public SwipeMenuRecyclerListView.OnMenuItemClickListener initSwipeMenuItemClickListener() {
        return new SwipeMenuRecyclerListView.OnMenuItemClickListener() { // from class: com.elex.chatservice.view.recyclerrefreshview.RecyclerMainListActivity.2
            @Override // com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuRecyclerListView.OnMenuItemClickListener
            public boolean onMenuItemClick(int i, RecyclerSwipeMenu recyclerSwipeMenu, int i2) {
                RecyclerSwipeMenuItem menuItem = recyclerSwipeMenu.getMenuItem(i2);
                if (menuItem != null) {
                    int menuType = menuItem.getMenuType();
                    if (menuType == 0) {
                        RecyclerMainListActivity.this.onReadMenuClick(i);
                    } else if (menuType == 1) {
                        RecyclerMainListActivity.this.onRewardAllMenuClick(i);
                    } else if (menuType == 2) {
                        RecyclerMainListActivity.this.onClearMenuClick(i);
                    }
                }
                return true;
            }
        };
    }

    protected void jumpToSecondaryList() {
        if (canJumpToSecondaryList()) {
            ServiceInterface.showChannelListActivity(this, true, 4, lastSecondChannelId, true);
            rememberSecondChannelId = false;
            lastSecondChannelId = "";
        }
    }

    protected void refreshChannel() {
        notifyDataSetChanged();
        dataChanged = false;
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    protected void restorePosition() {
        int i = lastScrollX;
        int i2 = lastScrollY;
        if (i != -1) {
            this.mRecyclerView.setSelectionFromTop(i, i2);
        }
        lastScrollY = -1;
        lastScrollX = -1;
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    protected void onDeleteMenuClick(int i) {
        if (ChatServiceController.getInstance().isInDummyHost() && !ChatServiceController.isNearbyContactMode()) {
            deleteDummyItem(i);
        } else {
            deleteChannel(i);
        }
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    protected void onReadMenuClick(int i) {
        SDKLog.d(TAG, "onReadMenuClick");
        if (ChatServiceController.getInstance().isInDummyHost()) {
            readDummyItem(i);
        } else {
            readMainChannel(i);
        }
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    protected void onRewardAllMenuClick(int i) {
        SDKLog.d(TAG, "onRewardAllMenuClick");
        rewardMainChannel(i);
    }

    protected void rewardMainChannel(int i) {
        ChatChannel chatChannel = (ChatChannel) this.adapter.getItem(i);
        if (chatChannel == null || !chatChannel.isRewardAllChannel()) {
            return;
        }
        LogUtil.trackAction(chatChannel.channelID + "_all_reward");
        String mailUidsByConfigType = chatChannel.getMailUidsByConfigType(4);
        if (StringUtils.isNotEmpty(mailUidsByConfigType)) {
            SDKLog.d(TAG, "rewardMainChannel uids:" + mailUidsByConfigType);
            JniController.getInstance().excuteJNIVoidMethod("rewardMutiMail", new Object[]{mailUidsByConfigType, ""});
            showRewardLoadingPopup();
            return;
        }
        MenuController.showContentConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_MAIL_NOREWARD));
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    protected void onClearMenuClick(int i) {
        ArrayList<MailData> sysMailFromDB;
        SDKLog.d(TAG, "onClearMenuClick");
        ChatChannel channel = (ChatChannel) this.adapter.getItem(i);
        if (channel == null || channel.channelType != 4 || (sysMailFromDB = DBManager.getInstance().getSysMailFromDB(channel.channelID, -1)) == null) {
            return;
        }
        String strAppendStr = "";
        boolean z = false;
        char c = 0;
        for (int i2 = 0; i2 < sysMailFromDB.size(); i2++) {
            MailData mailData = sysMailFromDB.get(i2);
            if (mailData != null) {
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
        if (channel != null && !channel.channelID.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
            if (z) {
                DBManager.getInstance().getDetectMailInfo();
            }
            ChannelManager.getInstance().calulateAllChannelUnreadNum();
        }
        if (c == 1 || c == 2) {
            this.adapter.notifyDataSetChangedOnUI();
        }
        if (channel != null && channel.mailDataList.size() == 0 && !channel.channelID.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
            ChannelManager.getInstance().deleteChannel(channel);
        }
        if (StringUtils.isNotEmpty(strAppendStr)) {
            JniController.getInstance().excuteJNIVoidMethod("deleteMutiMail", new Object[]{strAppendStr, ""});
        }
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity, com.elex.chatservice.view.actionbar.RecyclerActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    public void onResume() {
        super.onResume();
        if (ConfigManager.mail_pull_state != 1) {
            LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
            if (localConfig == null || !(localConfig == null || localConfig.isRewardMenuAnimationShowed())) {
                new Timer(ThreadFactoryUtils.timerName(TAG)).schedule(new TimerTask() { // from class: com.elex.chatservice.view.recyclerrefreshview.RecyclerMainListActivity.3
                    @Override // java.util.TimerTask, java.lang.Runnable
                    public void run() {
                        RecyclerMainListActivity recyclerMainListActivity = RecyclerMainListActivity.this;
                        if (recyclerMainListActivity != null) {
                            recyclerMainListActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.recyclerrefreshview.RecyclerMainListActivity.3.1
                                @Override // java.lang.Runnable
                                public void run() {
                                }
                            });
                        }
                    }
                }, 2000L);
            }
        }
    }

    protected void readMainChannel(int i) {
        ChannelManager.getInstance().readAllMainMsgChannel((ChatChannel) this.adapter.getItem(i));
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    public void openItem(ChannelListItem channelListItem) {
        if (channelListItem == null || !(channelListItem instanceof ChatChannel)) {
            return;
        }
        openChannel((ChatChannel) channelListItem);
    }

    public void saveState() {
        if (getCurrentPos() != null) {
            lastScrollX = getCurrentPos().x;
            lastScrollY = getCurrentPos().y;
        }
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    public void comfirmOperateMutiMail(List<ChannelListItem> list, int i) {
        if (i == 1) {
            actualDeleteChannels(list);
        } else if (i == 2) {
            actualRewardChannels(list);
        }
    }

    @Override // com.elex.chatservice.view.actionbar.RecyclerActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    public void onPause() {
        super.onPause();
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    public void createAdapter() {
        this.adapter = new RecyclerMainChannelAdapter(this, this.channelType, this.channelId);
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity
    public SwipeMenuHandle createSwipeMenuHandle() {
        if (this.adapter != null) {
            return new SwipeMenuHandle() { // from class: com.elex.chatservice.view.recyclerrefreshview.RecyclerMainListActivity.4
                @Override // com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuHandle
                public int[] getCurrentItemMenuTypeList(int i) {
                    ChannelListItem item;
                    if (RecyclerMainListActivity.this.adapter == null || (item = RecyclerMainListActivity.this.adapter.getItem(i)) == null || !(item instanceof ChatChannel)) {
                        return null;
                    }
                    ChatChannel chatChannel = (ChatChannel) item;
                    if (!chatChannel.channelID.equals(MailManager.CHANNELID_MONSTER) && !chatChannel.channelID.equals(MailManager.CHANNELID_MOD) && !chatChannel.channelID.equals(MailManager.CHANNELID_RESOURCE) && !chatChannel.channelID.equals(MailManager.CHANNELID_KNIGHT) && !chatChannel.channelID.equals(MailManager.CHANNELID_NEW_WORLD_BOSS) && !chatChannel.channelID.equals(MailManager.CHANNELID_RESOURCE_HELP) && !chatChannel.channelID.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
                        if (chatChannel != null && chatChannel.isRewardAllChannel() && chatChannel.hasMailDataInDBByType(4)) {
                            if (chatChannel.isUnread()) {
                                return new int[]{0, 1};
                            }
                            return new int[]{1};
                        }
                        if (chatChannel.isUnread()) {
                            return new int[]{0};
                        }
                        return new int[0];
                    }
                    if (chatChannel.channelID.equals(MailManager.CHANNELID_RECYCLE_BIN) && (chatChannel.hasSysMailInList() || chatChannel.hasMailDataInDB())) {
                        return new int[]{2};
                    }
                    return new int[0];
                }
            };
        }
        return null;
    }
}
