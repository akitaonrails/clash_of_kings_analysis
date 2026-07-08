package com.elex.chatservice.view;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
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
import com.elex.chatservice.view.adapter.AppAdapter;
import com.elex.chatservice.view.adapter.MainChannelAdapter;
import com.elex.chatservice.view.adapter.MsgChannelAdapter;
import java.util.ArrayList;
import java.util.List;
import java.util.Timer;
import java.util.TimerTask;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class MainListFragment extends ChannelListFragment {
    private static final String TAG = "MainListFragment";

    @Override // com.elex.chatservice.view.ChannelListFragment, androidx.fragment.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MAIL, "show MainListFragment");
        this.activity = (ChannelListActivity) getActivity();
        this.channelListActivity = (ChannelListActivity) this.activity;
        Bundle extras = this.activity.getIntent().getExtras();
        if (extras != null) {
            if (extras.containsKey("channelId")) {
                this.channelId = extras.getString("channelId");
            }
        } else {
            this.channelId = "";
        }
        return super.onCreateView(layoutInflater, viewGroup, bundle);
    }

    @Override // com.elex.chatservice.view.ChannelListFragment, com.elex.chatservice.view.actionbar.ActionBarFragment, androidx.fragment.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        showWriteButton();
    }

    protected void showWriteButton() {
        if (ChatServiceController.isNewMailUIEnable) {
            getEditButton().setVisibility(8);
            getReturnButton().setVisibility(8);
            getWriteButton().setVisibility(0);
            getWriteButton().setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.MainListFragment.1
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    MainListFragment.this.writeNewMail();
                    LogUtil.trackAction("click_write_mail");
                }
            });
            return;
        }
        getWriteButton().setVisibility(8);
    }

    public static boolean canJumpToSecondaryList() {
        return rememberSecondChannelId && StringUtils.isNotEmpty(lastSecondChannelId);
    }

    @Override // com.elex.chatservice.view.ChannelListFragment
    protected void jumpToSecondaryList() {
        if (canJumpToSecondaryList()) {
            ServiceInterface.showChannelListActivity(this.channelListActivity, true, 4, lastSecondChannelId, true);
            rememberSecondChannelId = false;
            lastSecondChannelId = "";
        }
    }

    protected void refreshChannel() {
        notifyDataSetChanged();
        dataChanged = false;
    }

    @Override // com.elex.chatservice.view.ChannelListFragment, com.elex.chatservice.view.actionbar.ActionBarFragment
    protected void createList() {
        if (ChannelManager.isMainMsgChannel(this.channelId)) {
            this.adapter = new MsgChannelAdapter(this.channelListActivity, this, this.channelId);
        } else if (ChatServiceController.getInstance().isInDummyHost() && !ChatServiceController.isNewMailUIEnable) {
            this.adapter = new AppAdapter(this.channelListActivity, this, ChannelManager.getInstance().getChannel(4, this.channelId));
        } else {
            this.adapter = new MainChannelAdapter(this.channelListActivity, this);
        }
        super.createList();
    }

    public MainChannelAdapter getMainChannelAdapter() {
        if (this.adapter == null || !(this.adapter instanceof MainChannelAdapter)) {
            return null;
        }
        return (MainChannelAdapter) this.adapter;
    }

    @Override // com.elex.chatservice.view.ChannelListFragment
    protected void restorePosition() {
        int i = lastScrollX;
        int i2 = lastScrollY;
        if (i != -1) {
            this.mListView.setSelectionFromTop(i, i2);
        }
        lastScrollY = -1;
        lastScrollX = -1;
    }

    @Override // com.elex.chatservice.view.ChannelListFragment
    protected void onDeleteMenuClick(int i) {
        if (ChatServiceController.getInstance().isInDummyHost() && !ChatServiceController.isNearbyContactMode()) {
            deleteDummyItem(i);
        } else {
            deleteChannel(i);
        }
    }

    @Override // com.elex.chatservice.view.ChannelListFragment
    protected void onReadMenuClick(int i) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MAIL, "onReadMenuClick");
        stopRewardMenuAnimationTimer();
        if (ChatServiceController.getInstance().isInDummyHost()) {
            readDummyItem(i);
        } else if (this.adapter instanceof MainChannelAdapter) {
            readMainChannel(i);
        } else if (this.adapter instanceof MsgChannelAdapter) {
            readChannel(i);
        }
    }

    @Override // com.elex.chatservice.view.ChannelListFragment
    protected void onRewardAllMenuClick(int i) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MAIL, "onRewardAllMenuClick");
        stopRewardMenuAnimationTimer();
        if (this.adapter instanceof MainChannelAdapter) {
            rewardMainChannel(i);
        }
    }

    protected void rewardMainChannel(int i) {
        ChatChannel chatChannel = (ChatChannel) this.adapter.getItem(i);
        if (chatChannel == null || !chatChannel.isRewardAllChannel()) {
            return;
        }
        LogUtil.trackAction(chatChannel.channelID + "_all_reward");
        String mailUidsByConfigType = chatChannel.getMailUidsByConfigType(4);
        if (StringUtils.isNotEmpty(mailUidsByConfigType)) {
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MAIL, "rewardMainChannel uids:" + mailUidsByConfigType);
            JniController.getInstance().excuteJNIVoidMethod("rewardMutiMail", new Object[]{mailUidsByConfigType, ""});
            this.activity.showRewardLoadingPopup();
            return;
        }
        MenuController.showContentConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_MAIL_NOREWARD));
    }

    @Override // com.elex.chatservice.view.ChannelListFragment
    protected void onClearMenuClick(int i) {
        ArrayList<MailData> sysMailFromDB;
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MAIL, "onClearMenuClick");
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
        if (!channel.channelID.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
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

    @Override // com.elex.chatservice.view.ChannelListFragment, androidx.fragment.app.Fragment
    public void onResume() {
        super.onResume();
        if (ConfigManager.mail_pull_state == 1 || ChatServiceController.getChannelListFragment() == null || (ChatServiceController.getChannelListFragment() instanceof MsgMailListFragment)) {
            return;
        }
        LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
        if (localConfig == null || !(localConfig == null || localConfig.isRewardMenuAnimationShowed())) {
            new Timer(ThreadFactoryUtils.timerName(TAG)).schedule(new TimerTask() { // from class: com.elex.chatservice.view.MainListFragment.2
                @Override // java.util.TimerTask, java.lang.Runnable
                public void run() {
                    if (MainListFragment.this.activity != null) {
                        MainListFragment.this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.MainListFragment.2.1
                            @Override // java.lang.Runnable
                            public void run() {
                                MainListFragment.this.showRewardMenuIntroduceAniamtion();
                            }
                        });
                    }
                }
            }, 2000L);
        }
    }

    protected void readMainChannel(int i) {
        ChannelManager.getInstance().readAllMainMsgChannel((ChatChannel) this.adapter.getItem(i));
    }

    @Override // com.elex.chatservice.view.ChannelListFragment
    protected void openItem(ChannelListItem channelListItem) {
        if (channelListItem == null || !(channelListItem instanceof ChatChannel)) {
            return;
        }
        openChannel((ChatChannel) channelListItem);
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment
    public void saveState() {
        if (!this.inited || getCurrentPos() == null) {
            return;
        }
        lastScrollX = getCurrentPos().x;
        lastScrollY = getCurrentPos().y;
    }

    @Override // com.elex.chatservice.view.ChannelListFragment
    public void comfirmOperateMutiMail(List<ChannelListItem> list, int i) {
        if (i == 1) {
            actualDeleteChannels(list);
        } else if (i == 2) {
            actualRewardChannels(list);
        }
    }

    @Override // com.elex.chatservice.view.ChannelListFragment, com.elex.chatservice.view.actionbar.ActionBarFragment, androidx.fragment.app.Fragment
    public void onDestroy() {
        if (getWriteButton() != null) {
            getWriteButton().setOnClickListener(null);
        }
        super.onDestroy();
    }

    @Override // androidx.fragment.app.Fragment
    public void onPause() {
        super.onPause();
        stopRewardMenuAnimationTimer();
    }
}
