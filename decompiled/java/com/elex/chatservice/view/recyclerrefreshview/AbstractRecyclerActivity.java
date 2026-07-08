package com.elex.chatservice.view.recyclerrefreshview;

import android.app.Activity;
import android.graphics.Point;
import android.os.Bundle;
import android.os.Handler;
import android.os.Message;
import android.view.View;
import android.view.ViewTreeObserver;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.CompoundButton;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatDot;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.MenuController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.controller.SwitchUtils;
import com.elex.chatservice.model.ChannelListItem;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.LocalConfig;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.NearByManager;
import com.elex.chatservice.model.db.DBDefinition;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.view.actionbar.RecyclerActionBarActivity;
import com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.PullToRefreshSwipeRecyclerView;
import com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.RecyclerSwipeMenuCreator;
import com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuHandle;
import com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuRecyclerListView;
import com.elex.timeline.view.ImagePagerActivity;
import com.lee.pullrefresh.ui.PullToRefreshBase;
import java.util.ArrayList;
import java.util.List;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public abstract class AbstractRecyclerActivity extends RecyclerActionBarActivity implements View.OnClickListener {
    public static final int LOAD_MORE_COMPLELETD = 1;
    private static final String TAG = "AbstractRecyclerActivity";
    protected static boolean dataChanged = false;
    protected static int lastScrollX = -1;
    protected static int lastScrollY = -1;
    protected static String lastSecondChannelId = "";
    public static boolean preventSecondChannelId = false;
    public static boolean rememberSecondChannelId = false;
    protected static int secondLastScrollX = -1;
    protected static int secondLastScrollY = -1;
    public Button actionbar_editButton;
    public Button actionbar_returnButton;
    public Button actionbar_writeButton;
    protected PullToRefreshSwipeRecyclerView channelListPullView;
    public int channelType;
    private FrameLayout channel_list_layout;
    protected SwipeMenuRecyclerListView mRecyclerView;
    private CheckBox mailButtonBarAll;
    private ImageView mailButtonBarDelete;
    private LinearLayout mailButtonBarLayout;
    private ImageView mailButtonBarReward;
    private CheckBox mailButtonBarUnread;
    private ImageView mailButtonBarWrite;
    private LinearLayout mail_reward_layout;
    protected TextView tip_no_mail_textView;
    protected AbstractRecyclerAdapter adapter = null;
    public String channelId = "";
    public boolean mailReadStateChecked = false;
    private boolean isInEditMode = false;
    protected boolean adjustSizeCompleted = false;
    public Handler mHandler = new Handler() { // from class: com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity.1
        @Override // android.os.Handler
        public void handleMessage(Message message) {
            super.handleMessage(message);
            if (message.what != 1) {
                return;
            }
            AbstractRecyclerActivity.this.onLoadMoreComplete();
        }
    };
    private ViewTreeObserver.OnGlobalLayoutListener onGlobalLayoutListener = new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity.2
        @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
        public void onGlobalLayout() {
            AbstractRecyclerActivity.this.adjustHeight();
        }
    };
    private PullToRefreshBase.OnRefreshListener<SwipeMenuRecyclerListView> refreshlistener = new PullToRefreshBase.OnRefreshListener<SwipeMenuRecyclerListView>() { // from class: com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity.3
        @Override // com.lee.pullrefresh.ui.PullToRefreshBase.OnRefreshListener
        public void onPullDownToRefresh(PullToRefreshBase<SwipeMenuRecyclerListView> pullToRefreshBase) {
        }

        @Override // com.lee.pullrefresh.ui.PullToRefreshBase.OnRefreshListener
        public void onPullUpToRefresh(PullToRefreshBase<SwipeMenuRecyclerListView> pullToRefreshBase) {
            if (AbstractRecyclerActivity.this.adapter != null) {
                if (AbstractRecyclerActivity.this.mailReadStateChecked && AbstractRecyclerActivity.this.adapter.hasMoreUnreadData()) {
                    AbstractRecyclerActivity.this.adapter.loadMoreUnreadData();
                } else if (!AbstractRecyclerActivity.this.mailReadStateChecked && AbstractRecyclerActivity.this.adapter.hasMoreData()) {
                    AbstractRecyclerActivity.this.adapter.loadMoreData();
                }
                LogUtil.trackPageView("LoadMoreList-" + AbstractRecyclerActivity.this.channelId);
            }
        }
    };
    private CompoundButton.OnCheckedChangeListener checkedChangeListener = new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity.4
        @Override // android.widget.CompoundButton.OnCheckedChangeListener
        public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
            int id = compoundButton.getId();
            if (id == R.id.mailButtonBarAll) {
                AbstractRecyclerActivity.this.selectedAll(z);
                return;
            }
            if (id == R.id.mailButtonBarUnread) {
                if (z) {
                    AbstractRecyclerActivity.this.mailReadStateChecked = true;
                    AbstractRecyclerActivity.this.adapter.reloadData();
                    LogUtil.trackAction("check" + AbstractRecyclerActivity.this.channelId + "_unreadbar");
                } else {
                    AbstractRecyclerActivity.this.mailReadStateChecked = false;
                    AbstractRecyclerActivity.this.adapter.reloadData();
                    LogUtil.trackAction("uncheck" + AbstractRecyclerActivity.this.channelId + "_unreadbar");
                }
                AbstractRecyclerActivity.this.refreshScrollLoadEnabled();
            }
        }
    };

    protected void adjustSizeExtend() {
    }

    public void comfirmOperateMutiMail(List<ChannelListItem> list, int i) {
    }

    public abstract void createAdapter();

    public abstract SwipeMenuHandle createSwipeMenuHandle();

    public RecyclerSwipeMenuCreator initSwipeMenuCreator() {
        return null;
    }

    public SwipeMenuRecyclerListView.OnMenuItemClickListener initSwipeMenuItemClickListener() {
        return null;
    }

    protected void onClearMenuClick(int i) {
    }

    protected void onDeleteMenuClick(int i) {
    }

    protected void onReadMenuClick(int i) {
    }

    protected void onRewardAllMenuClick(int i) {
    }

    public void openItem(ChannelListItem channelListItem) {
    }

    protected void readDummyItem(int i) {
    }

    protected void restorePosition() {
    }

    public void showRewardLoadingPopup() {
    }

    @Override // com.elex.chatservice.view.actionbar.RecyclerActionBarActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        boolean z;
        Bundle extras = getIntent().getExtras();
        if (extras != null) {
            if (extras.containsKey("channelType")) {
                int i = extras.getInt("channelType");
                this.channelType = i;
                ChatServiceController.setCurrentChannelType(i);
            }
            boolean z2 = extras.containsKey("isSecondLvList") ? extras.getBoolean("isSecondLvList") : false;
            z = extras.containsKey("isGoBack") ? extras.getBoolean("isGoBack") : false;
            if (extras.containsKey("channelId")) {
                this.channelId = extras.getString("channelId");
            }
            z = z;
            z = z2;
        } else {
            z = false;
        }
        if (z) {
            if (!z) {
                LogUtil.trackPageView("ShowChannelList-" + this.channelId);
            }
        } else if (ChannelManager.isMainMsgChannel(this.channelId)) {
            if (!z) {
                LogUtil.trackPageView("ShowChannelList-" + this.channelId);
            }
        } else if (!z && !canJumpToSecondaryList()) {
            LogUtil.trackPageView("ShowChannelList");
        }
        super.onCreate(bundle);
        initView();
        createAdapter();
        this.mRecyclerView.setHasFixedSize(true);
        this.mRecyclerView.setAdapter(this.adapter);
        this.mRecyclerView.setSwipMenuHandle(createSwipeMenuHandle());
        this.mRecyclerView.setItemAnimator(null);
        refreshScrollLoadEnabled();
    }

    public void notifyLoadMoreCompleted() {
        Handler handler = this.mHandler;
        if (handler != null) {
            handler.sendEmptyMessage(1);
        }
    }

    public boolean isInEditMode() {
        return this.isInEditMode;
    }

    public SwipeMenuRecyclerListView getListView() {
        return this.mRecyclerView;
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        int id = view.getId();
        if (id == R.id.actionbar_editButton) {
            enterEditMode();
            return;
        }
        if (id == R.id.actionbar_returnButton) {
            exitEditMode();
            return;
        }
        if (id == R.id.mailButtonBarDelete) {
            operateMultiple(1);
            LogUtil.trackAction("click_" + this.channelId + "_deletebar");
            return;
        }
        if (id == R.id.mailButtonBarWrite) {
            writeNewMail();
            exitEditMode();
            LogUtil.trackAction("click_" + this.channelId + "_writebar");
            return;
        }
        if (id == R.id.mailButtonBarReward) {
            operateMultiple(2);
            LogUtil.trackAction("click_" + this.channelId + "_rewardbar");
        }
    }

    public void selectedAll(boolean z) {
        this.mailButtonBarAll.setChecked(z);
        AbstractRecyclerAdapter abstractRecyclerAdapter = this.adapter;
        if (abstractRecyclerAdapter == null || abstractRecyclerAdapter.list == null) {
            return;
        }
        for (ChannelListItem channelListItem : this.adapter.list) {
            if (channelListItem != null) {
                channelListItem.checked = z;
            }
        }
        notifyDataSetChanged();
    }

    private void initView() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "initView START");
        PullToRefreshSwipeRecyclerView pullToRefreshSwipeRecyclerView = (PullToRefreshSwipeRecyclerView) findViewById(R.id.channelListPullView);
        this.channelListPullView = pullToRefreshSwipeRecyclerView;
        this.mRecyclerView = pullToRefreshSwipeRecyclerView.getRefreshableView();
        this.channelListPullView.setOnRefreshListener(this.refreshlistener);
        Button button = (Button) findViewById(R.id.actionbar_editButton);
        this.actionbar_editButton = button;
        button.setOnClickListener(this);
        Button button2 = (Button) findViewById(R.id.actionbar_returnButton);
        this.actionbar_returnButton = button2;
        button2.setOnClickListener(this);
        this.channel_list_layout = (FrameLayout) findViewById(R.id.channel_list_layout);
        TextView textView = (TextView) findViewById(R.id.tip_no_mail);
        this.tip_no_mail_textView = textView;
        textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_NO_MAIL));
        this.mailButtonBarLayout = (LinearLayout) findViewById(R.id.mailButtonBarLayout);
        this.mailButtonBarWrite = (ImageView) findViewById(R.id.mailButtonBarWrite);
        this.mailButtonBarReward = (ImageView) findViewById(R.id.mailButtonBarReward);
        this.mail_reward_layout = (LinearLayout) findViewById(R.id.mail_reward_layout);
        if (StringUtils.isNotEmpty(this.channelId) && (this.channelId.equals(MailManager.CHANNELID_RECYCLE_BIN) || ChannelManager.isMainMsgChannel(this.channelId))) {
            this.mail_reward_layout.setVisibility(8);
        } else {
            this.mail_reward_layout.setVisibility(0);
        }
        CheckBox checkBox = (CheckBox) findViewById(R.id.mailButtonBarAll);
        this.mailButtonBarAll = checkBox;
        checkBox.setChecked(false);
        this.mailButtonBarDelete = (ImageView) findViewById(R.id.mailButtonBarDelete);
        CheckBox checkBox2 = (CheckBox) findViewById(R.id.mailButtonBarUnread);
        this.mailButtonBarUnread = checkBox2;
        checkBox2.setChecked(false);
        this.mailReadStateChecked = false;
        showBottomBar(false);
        refreshTitleLabel();
        this.mailButtonBarAll.setOnCheckedChangeListener(this.checkedChangeListener);
        this.mailButtonBarUnread.setOnCheckedChangeListener(this.checkedChangeListener);
        this.mailButtonBarDelete.setOnClickListener(this);
        this.mailButtonBarWrite.setOnClickListener(this);
        this.mailButtonBarReward.setOnClickListener(this);
        this.mRecyclerView.setMenuCreator(initSwipeMenuCreator());
        this.mRecyclerView.setOnMenuItemClickListener(initSwipeMenuItemClickListener());
        this.channel_list_layout.getViewTreeObserver().addOnGlobalLayoutListener(this.onGlobalLayoutListener);
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "initView END");
    }

    public static void onChannelAdd() {
        dataChanged = true;
        if (ChatServiceController.getRecyclerListActivity() != null) {
            try {
                ChatServiceController.getRecyclerListActivity().reload();
                dataChanged = false;
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
    }

    public static void onMailAdded() {
        onChannelAdd();
    }

    public static void onMsgAdded(ChatChannel chatChannel) {
        AbstractRecyclerAdapter abstractRecyclerAdapter;
        if (chatChannel == null) {
            return;
        }
        ChannelManager.getInstance().addToLoadedChannel(chatChannel);
        if (ChatServiceController.getRecyclerListActivity() != null && (abstractRecyclerAdapter = ChatServiceController.getRecyclerListActivity().adapter) != null && abstractRecyclerAdapter.list != null) {
            for (int i = 0; i < abstractRecyclerAdapter.list.size(); i++) {
                ChannelListItem channelListItem = abstractRecyclerAdapter.list.get(i);
                if ((channelListItem instanceof ChatChannel) && chatChannel.channelID.equals(((ChatChannel) channelListItem).channelID)) {
                    dataChanged = false;
                    abstractRecyclerAdapter.refreshOrder();
                    return;
                }
            }
        }
        onChannelAdd();
    }

    public static void onChannelRefresh() {
        dataChanged = true;
        if (ChatServiceController.getRecyclerMainListActivity() == null || ChatServiceController.getRecyclerMainListActivity().adapter == null) {
            return;
        }
        ChatServiceController.getRecyclerMainListActivity().refreshChannel();
    }

    public void reload() {
        AbstractRecyclerAdapter abstractRecyclerAdapter = this.adapter;
        if (abstractRecyclerAdapter != null) {
            abstractRecyclerAdapter.reloadData();
        }
    }

    @Override // com.elex.chatservice.view.actionbar.RecyclerActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    public void onResume() {
        super.onResume();
        if (StringUtils.isNotEmpty(this.channelId)) {
            LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "channelId+AbstractRecyclerActivity", this.channelId);
            if (this.channelId.equals(MailManager.CHANNELID_MOD)) {
                ChatServiceController.contactMode = 1;
            } else if (this.channelId.equals(MailManager.CHANNELID_DRIFTING_BOTTLE)) {
                ChatServiceController.contactMode = 2;
            } else if (this.channelId.equals(MailManager.CHANNELID_NEAR_BY)) {
                ChatServiceController.contactMode = 3;
            } else {
                LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "channelId+AbstractRecyclerActivity+赋值=0", this.channelId);
                ChatServiceController.contactMode = 0;
            }
        }
        refreshTitleLabel();
        if (dataChanged || ChannelManager.getInstance().isInRootChannelList) {
            reload();
            dataChanged = false;
        }
        if (ChannelManager.getInstance().isInRootChannelList) {
            ChannelManager.getInstance().isInRootChannelList = false;
        }
    }

    public void refreshScrollLoadEnabled() {
        if (this.channelListPullView.isPullLoadEnabled()) {
            this.channelListPullView.setPullLoadEnabled(false);
        }
        if (this.channelListPullView.isPullRefreshEnabled()) {
            this.channelListPullView.setPullRefreshEnabled(false);
        }
        if (this.channelListPullView.isScrollLoadEnabled()) {
            this.channelListPullView.setScrollLoadEnabled(false);
        }
    }

    public void setNoMailTipVisible(boolean z) {
        TextView textView = this.tip_no_mail_textView;
        if (textView != null) {
            if (z) {
                if (MailManager.hasMoreNewMailToGet) {
                    this.tip_no_mail_textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_LOADING));
                } else if (this.mailReadStateChecked) {
                    this.tip_no_mail_textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_NO_UNREAD_MAIL));
                } else {
                    this.tip_no_mail_textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_NO_MAIL));
                }
                this.tip_no_mail_textView.setVisibility(0);
                return;
            }
            textView.setVisibility(8);
        }
    }

    public void refreshTitle() {
        runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity.5
            @Override // java.lang.Runnable
            public void run() {
                AbstractRecyclerActivity.this.refreshTitleLabel();
            }
        });
    }

    public void refreshTitleLabel() {
        if (ServiceInterface.isHandlingGetNewMailMsg || MailManager.hasMoreNewMailToGet) {
            this.titleLabel.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_LOADING));
        } else {
            setTitleLabel();
        }
    }

    public void setTitleLabel() {
        this.titleLabel.setText(LanguageManager.getLangByKey(LanguageKeys.TITLE_MAIL));
    }

    protected void writeNewMail() {
        ServiceInterface.showWriteMailActivity(this, false, null, null, null);
    }

    public void onLoadMoreComplete() {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        try {
            this.channelListPullView.onPullDownRefreshComplete();
            this.channelListPullView.onPullUpRefreshComplete();
            refreshScrollLoadEnabled();
            AbstractRecyclerAdapter abstractRecyclerAdapter = this.adapter;
            if (abstractRecyclerAdapter != null) {
                abstractRecyclerAdapter.isLoadingMore = false;
                this.adapter.refreshAdapterList();
            }
            hideProgressBar();
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    protected void enterEditMode() {
        this.isInEditMode = true;
        showEditButton(false);
        showBottomBar(true);
        notifyDataSetChanged();
    }

    protected void exitEditMode() {
        this.isInEditMode = false;
        showEditButton(true);
        showBottomBar(false);
        notifyDataSetChanged();
    }

    public void notifyDataSetChanged() {
        try {
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
            runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity.6
                @Override // java.lang.Runnable
                public void run() {
                    if (AbstractRecyclerActivity.this.mRecyclerView != null) {
                        AbstractRecyclerActivity.this.mRecyclerView.notifyDataSetChanged();
                    }
                }
            });
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public void notifyItemChanged(int i) {
        try {
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, ImagePagerActivity.INTENT_POSITION, Integer.valueOf(i));
            SwipeMenuRecyclerListView swipeMenuRecyclerListView = this.mRecyclerView;
            if (swipeMenuRecyclerListView != null) {
                swipeMenuRecyclerListView.notifyItemChanged(i);
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public void notifyItemRemoved(final int i) {
        try {
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, ImagePagerActivity.INTENT_POSITION, Integer.valueOf(i));
            runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity.7
                @Override // java.lang.Runnable
                public void run() {
                    if (AbstractRecyclerActivity.this.mRecyclerView != null) {
                        AbstractRecyclerActivity.this.mRecyclerView.notifyItemRemoved(i);
                    }
                }
            });
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    protected void openChannel(ChatChannel chatChannel) {
        int i;
        MailData newWorldBossMailData;
        ChatServiceController.isCreateChatRoom = false;
        if (chatChannel.channelType < 4 || chatChannel.channelType == 11) {
            if (chatChannel.channelType == 2 || chatChannel.channelType == 3 || chatChannel.channelType == 11) {
                if (chatChannel.isMainMsgChannel()) {
                    ServiceInterface.showRecyclerMaillListActivity(this, false, 2, chatChannel.channelID, false);
                    LogUtil.trackPageView("openChannel_" + chatChannel.channelID);
                    return;
                }
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "fromUid", chatChannel.channelID, "channel.customName:", chatChannel.getCustomName());
                if (chatChannel.isModChannel()) {
                    i = 23;
                } else {
                    i = chatChannel.isDriftingBottleChannel() ? 44 : 1;
                }
                if (chatChannel.isNearbyChannel()) {
                    ServiceInterface.setMailInfo(3, chatChannel.channelID, chatChannel.getCustomName());
                } else {
                    ServiceInterface.setMailInfo(chatChannel.channelID, chatChannel.latestId, chatChannel.getCustomName(), i);
                }
                if (chatChannel.isNearbyChannel() && NearByManager.getInstance().getEnter_list_type() == 2) {
                    LogUtil.trackNearby("nearbychat_from_newTip");
                }
                ServiceInterface.showChatActivity((Activity) this, chatChannel.channelType, false);
                if (chatChannel.channelType == 2 && chatChannel.isNotMainMsgChannel() && StringUtils.isNotEmpty(chatChannel.latestId)) {
                    if (SwitchUtils.websocketDeleteEnable) {
                        WebSocketManager.getInstance().readUserChat(ChatServiceController.contactMode, ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID));
                        return;
                    }
                    if (ChatServiceController.isModContactMode()) {
                        JniController.getInstance().excuteJNIVoidMethod("readChatMail", new Object[]{ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID), 1});
                        ChatDot.modMessageDot(chatChannel);
                        return;
                    } else if (ChatServiceController.isDriftingBottleContactMode()) {
                        JniController.getInstance().excuteJNIVoidMethod("readChatMail", new Object[]{ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID), 2});
                        return;
                    } else if (ChatServiceController.isNearbyContactMode()) {
                        WebSocketManager.getInstance().readUserChat(ChatServiceController.contactMode, ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID));
                        return;
                    } else {
                        JniController.getInstance().excuteJNIVoidMethod("readChatMail", new Object[]{chatChannel.channelID, 0});
                        return;
                    }
                }
                return;
            }
            ServiceInterface.showChatActivity((Activity) this, chatChannel.channelType, false);
            return;
        }
        if (chatChannel.channelType == 4) {
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "channelID", chatChannel.channelID);
            if (chatChannel.channelID.equals(MailManager.CHANNELID_MONSTER) || chatChannel.channelID.equals(MailManager.CHANNELID_RESOURCE) || chatChannel.channelID.equals(MailManager.CHANNELID_RESOURCE_HELP) || chatChannel.channelID.equals(MailManager.CHANNELID_KNIGHT) || chatChannel.channelID.equals(MailManager.CHANNELID_NEW_WORLD_BOSS)) {
                if (chatChannel.channelID.equals(MailManager.CHANNELID_MONSTER)) {
                    newWorldBossMailData = chatChannel.getMonsterMailData();
                } else if (chatChannel.channelID.equals(MailManager.CHANNELID_RESOURCE)) {
                    newWorldBossMailData = chatChannel.getResourceMailData();
                } else if (chatChannel.channelID.equals(MailManager.CHANNELID_KNIGHT)) {
                    newWorldBossMailData = chatChannel.getKnightMailData();
                } else if (chatChannel.channelID.equals(MailManager.CHANNELID_RESOURCE_HELP)) {
                    newWorldBossMailData = chatChannel.getResourceHelpMailData();
                } else {
                    newWorldBossMailData = chatChannel.channelID.equals(MailManager.CHANNELID_NEW_WORLD_BOSS) ? chatChannel.getNewWorldBossMailData() : null;
                }
                if (newWorldBossMailData != null) {
                    transportAndShowMailData(newWorldBossMailData);
                    if (chatChannel.channelID.equals(MailManager.CHANNELID_KNIGHT)) {
                        String mailUidsByConfigType = chatChannel.getMailUidsByConfigType(1);
                        if (StringUtils.isNotEmpty(mailUidsByConfigType)) {
                            JniController.getInstance().excuteJNIVoidMethod("readMutiMail", new Object[]{mailUidsByConfigType});
                        }
                    } else {
                        JniController.getInstance().excuteJNIVoidMethod("readDialogMail", new Object[]{Integer.valueOf(newWorldBossMailData.getType()), false, ""});
                    }
                    LogUtil.trackPageView("openChannel_" + chatChannel.channelID);
                    return;
                }
                LogUtil.printVariablesWithFuctionName(5, LogUtil.TAG_ALL, "resource or monster mail is null！");
                return;
            }
            ServiceInterface.showRecyclerMaillListActivity(this, true, 4, chatChannel.channelID, false);
            LogUtil.trackPageView("openChannel_" + chatChannel.channelID);
        }
    }

    public void transportAndShowMailData(MailData mailData) {
        if (ChatServiceController.getInstance().isUsingDummyHost()) {
            return;
        }
        SDKLog.d(TAG, "transportAndShowMailData");
        if (mailData != null) {
            if (MailManager.getInstance().isInTransportedMailList(mailData.getUid())) {
                SDKLog.d(TAG, "transportAndShowMailData isInTransportedMailList");
                MailManager.getInstance().setShowingMailUid("");
                if (mailData.hasReward()) {
                    LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
                    JniController.getInstance().excuteJNIVoidMethod("postFirstRewardAnimationShowed", new Object[]{Boolean.valueOf(localConfig != null && localConfig.isFirstRewardTipShowed())});
                }
                ChatServiceController.doHostAction("showMailPopup", mailData.getUid(), "", "", true, true);
            } else {
                SDKLog.d(TAG, "transportAndShowMailData not isInTransportedMailList:" + mailData.getUid());
                MailManager.getInstance().setShowingMailUid(mailData.getUid());
                MailManager.getInstance().transportMailData(mailData);
                showProgressBar();
            }
            if (mailData.getChannelId().equals(MailManager.CHANNELID_RESOURCE) || mailData.getChannelId().equals(MailManager.CHANNELID_KNIGHT) || mailData.getChannelId().equals(MailManager.CHANNELID_MONSTER) || mailData.getChannelId().equals(MailManager.CHANNELID_NEW_WORLD_BOSS)) {
                return;
            }
            MailManager.getInstance().transportNeiberMailData(mailData, true, true);
        }
    }

    public boolean handleBackPressed() {
        if (!this.isInEditMode) {
            return false;
        }
        exitEditMode();
        return true;
    }

    protected void showEditButton(boolean z) {
        this.actionbar_editButton.setVisibility(z ? 0 : 8);
        this.actionbar_returnButton.setVisibility(z ? 8 : 0);
    }

    private void showBottomBar(boolean z) {
        this.mailButtonBarLayout.setVisibility(z ? 0 : 8);
    }

    public void adjustHeight() {
        if (!ConfigManager.getInstance().scaleFontandUI) {
            this.adjustSizeCompleted = true;
        } else {
            if (this.adjustSizeCompleted) {
                return;
            }
            adjustSizeExtend();
            this.adjustSizeCompleted = true;
        }
    }

    public static boolean canJumpToSecondaryList() {
        return rememberSecondChannelId && StringUtils.isNotEmpty(lastSecondChannelId);
    }

    protected Point getCurrentPos() {
        SwipeMenuRecyclerListView swipeMenuRecyclerListView = this.mRecyclerView;
        if (swipeMenuRecyclerListView == null) {
            return null;
        }
        int firstVisiblePosition = swipeMenuRecyclerListView.getFirstVisiblePosition();
        View childAt = this.mRecyclerView.getChildAt(0);
        return new Point(firstVisiblePosition, childAt != null ? childAt.getTop() - this.mRecyclerView.getPaddingTop() : 0);
    }

    protected void deleteDummyItem(int i) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
        this.adapter.list.remove(i);
        notifyItemRemoved(i);
    }

    protected void readChannel(int i) {
        ChatChannel chatChannel = (ChatChannel) this.adapter.getItem(i);
        if ((chatChannel != null && chatChannel.channelType == 2) || chatChannel.channelType == 3 || chatChannel.channelType == 11) {
            actualReadSingleChannel(chatChannel);
            notifyDataSetChanged();
        }
    }

    protected void deleteChannel(int i) {
        String langByKey;
        ChatChannel chatChannel = (ChatChannel) this.adapter.getItem(i);
        if (chatChannel == null) {
            return;
        }
        if (chatChannel.channelType == 2 || chatChannel.channelType == 3 || chatChannel.channelType == 11) {
            actualDeleteSingleChannel(chatChannel, i);
        } else if (chatChannel.channelType == 4) {
            if (chatChannel.cannotOperatedForMuti(1)) {
                langByKey = LanguageManager.getLangByKey(LanguageKeys.MAIL_DELETE_NOTIFY_REWARD_OR_LOCK);
            } else {
                langByKey = LanguageManager.getLangByKey(LanguageKeys.MAIL_DELETE_THESE_COMFIRM);
            }
            MenuController.showDeleteRecyclerChannelConfirm(langByKey, chatChannel, i);
        }
    }

    protected void deleteSysMail(int i) {
        MailData mailData;
        if (this.adapter.getItemCount() > 0 && (mailData = (MailData) this.adapter.getItem(i)) != null) {
            if (!mailData.canDelete()) {
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "rewardid", mailData.getRewardId(), "rewardStatus", Integer.valueOf(mailData.getRewardStatus()));
                if (mailData.hasReward()) {
                    MenuController.showContentConfirm(LanguageManager.getLangByKey(LanguageKeys.MAIL_DELETE_NOTIFY_REWARD));
                    return;
                } else {
                    if (mailData.getSave() == 1) {
                        MenuController.showContentConfirm(LanguageManager.getLangByKey(LanguageKeys.MAIL_DELETE_NOTIFY_LOCK));
                        return;
                    }
                    return;
                }
            }
            if (ChatServiceController.getRecyclerListActivity() != null) {
                ChatServiceController.getRecyclerListActivity().actualDeleteSingleSysMail(mailData);
            }
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:57:0x00bc  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private void operateMultiple(int r9) {
        /*
            r8 = this;
            java.util.ArrayList r0 = new java.util.ArrayList
            r0.<init>()
            com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerAdapter r1 = r8.adapter
            java.util.List<com.elex.chatservice.model.ChannelListItem> r1 = r1.list
            java.util.Iterator r1 = r1.iterator()
        Ld:
            boolean r2 = r1.hasNext()
            if (r2 == 0) goto L21
            java.lang.Object r2 = r1.next()
            com.elex.chatservice.model.ChannelListItem r2 = (com.elex.chatservice.model.ChannelListItem) r2
            boolean r3 = r2.checked
            if (r3 == 0) goto Ld
            r0.add(r2)
            goto Ld
        L21:
            r1 = 0
            r2 = 0
        L23:
            int r3 = r0.size()
            r4 = 2
            r5 = 1
            if (r2 >= r3) goto L6f
            java.lang.Object r3 = r0.get(r2)
            com.elex.chatservice.model.ChannelListItem r3 = (com.elex.chatservice.model.ChannelListItem) r3
            if (r3 != 0) goto L34
            goto L6c
        L34:
            boolean r6 = r3 instanceof com.elex.chatservice.model.ChatChannel
            r7 = 4
            if (r6 == 0) goto L48
            com.elex.chatservice.model.ChatChannel r3 = (com.elex.chatservice.model.ChatChannel) r3
            int r6 = r3.channelType
            if (r6 != r7) goto L6c
            boolean r3 = r3.cannotOperatedForMuti(r9)
            if (r3 == 0) goto L6c
            r2 = 0
        L46:
            r3 = 1
            goto L71
        L48:
            boolean r6 = r3 instanceof com.elex.chatservice.model.mail.MailData
            if (r6 == 0) goto L6c
            com.elex.chatservice.model.mail.MailData r3 = (com.elex.chatservice.model.mail.MailData) r3
            if (r3 == 0) goto L6c
            com.elex.chatservice.model.ChatChannel r6 = r3.channel
            if (r6 == 0) goto L6c
            com.elex.chatservice.model.ChatChannel r6 = r3.channel
            int r6 = r6.channelType
            if (r6 != r7) goto L6c
            if (r9 != r5) goto L62
            boolean r6 = r3.canDelete()
            if (r6 == 0) goto L6a
        L62:
            if (r9 != r4) goto L6c
            boolean r3 = r3.hasReward()
            if (r3 == 0) goto L6c
        L6a:
            r2 = 1
            goto L46
        L6c:
            int r2 = r2 + 1
            goto L23
        L6f:
            r2 = 0
            r3 = 0
        L71:
            if (r9 != r4) goto L76
            if (r2 == 0) goto L76
            goto L77
        L76:
            r1 = r3
        L77:
            java.lang.String r3 = "105374"
            if (r1 != 0) goto L92
            if (r9 != r4) goto L82
            if (r1 != 0) goto L82
            if (r2 != 0) goto L82
            goto L92
        L82:
            if (r9 != r4) goto L8b
            java.lang.String r1 = "105388"
            java.lang.String r1 = com.elex.chatservice.model.LanguageManager.getLangByKey(r1)
            goto Lbe
        L8b:
            if (r9 != r5) goto Lbc
            java.lang.String r1 = com.elex.chatservice.model.LanguageManager.getLangByKey(r3)
            goto Lbe
        L92:
            if (r9 != r4) goto L9b
            java.lang.String r1 = "105387"
            java.lang.String r1 = com.elex.chatservice.model.LanguageManager.getLangByKey(r1)
            goto Lbe
        L9b:
            if (r9 != r5) goto Lbc
            java.lang.StringBuilder r1 = new java.lang.StringBuilder
            r1.<init>()
            java.lang.String r2 = "4100014"
            java.lang.String r2 = com.elex.chatservice.model.LanguageManager.getLangByKey(r2)
            r1.append(r2)
            java.lang.String r2 = "\n"
            r1.append(r2)
            java.lang.String r2 = com.elex.chatservice.model.LanguageManager.getLangByKey(r3)
            r1.append(r2)
            java.lang.String r1 = r1.toString()
            goto Lbe
        Lbc:
            java.lang.String r1 = ""
        Lbe:
            com.elex.chatservice.controller.MenuController.showRecyclerOperateMutiMail(r1, r0, r9)
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity.operateMultiple(int):void");
    }

    public void actualDeleteSingleSysMail(MailData mailData) {
        if (mailData == null) {
            return;
        }
        JniController.getInstance().excuteJNIVoidMethod("deleteSingleMail", new Object[]{Integer.valueOf(mailData.tabType), Integer.valueOf(mailData.getType()), mailData.getUid(), ""});
        ChannelManager.getInstance().deleteSysMailFromChannel(mailData.channel, mailData, false);
        this.adapter.list.remove(mailData);
        this.adapter.notifyDataSetChangedOnUI();
    }

    public void actualDeleteSingleChannel(ChatChannel chatChannel, int i) {
        ArrayList arrayList = new ArrayList();
        arrayList.add(chatChannel);
        actualDeleteChannels(arrayList);
    }

    public void actualReadSingleChannel(ChatChannel chatChannel) {
        if (chatChannel == null) {
            return;
        }
        if (chatChannel.channelType == 2) {
            if (SwitchUtils.websocketDeleteEnable) {
                WebSocketManager.getInstance().readUserChat(ChatServiceController.contactMode, ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID));
                return;
            }
            if (chatChannel.channelID.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_MOD)) {
                JniController.getInstance().excuteJNIVoidMethod("readChatMail", new Object[]{ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID), 1});
                ChatDot.modMessageDot(chatChannel);
            } else if (chatChannel.channelID.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_DRIFTING_BOTTLE)) {
                JniController.getInstance().excuteJNIVoidMethod("readChatMail", new Object[]{ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID), 2});
            } else if (chatChannel.channelID.endsWith(DBDefinition.CHANNEL_ID_POSTFIX_NEARBY)) {
                WebSocketManager.getInstance().readUserChat(ChatServiceController.contactMode, ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID));
            } else {
                JniController.getInstance().excuteJNIVoidMethod("readChatMail", new Object[]{ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID), 0});
            }
        }
        chatChannel.markAsRead();
    }

    protected void actualDeleteChannels(List<ChannelListItem> list) {
        String strAppendStr = "";
        String strAppendStr2 = strAppendStr;
        for (int i = 0; i < list.size(); i++) {
            if (list.get(i) != null && (list.get(i) instanceof ChatChannel)) {
                ChatChannel chatChannel = (ChatChannel) list.get(i);
                if (chatChannel.channelType != 0 && chatChannel.channelType != 1 && chatChannel.channelType != 8 && chatChannel.channelType != 10 && chatChannel.channelType != 7) {
                    if (chatChannel.channelType == 2) {
                        String actualUidFromChannelId = ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID);
                        if (StringUtils.isNotEmpty(actualUidFromChannelId)) {
                            strAppendStr = ChannelManager.appendStr(strAppendStr, actualUidFromChannelId);
                        }
                        this.adapter.list.remove(chatChannel);
                    } else if (chatChannel.channelType == 3 || chatChannel.channelType == 11) {
                        ChannelManager.getInstance().deleteChannel(chatChannel);
                        this.adapter.list.remove(chatChannel);
                    } else if (chatChannel.channelType == 4) {
                        strAppendStr2 = ChannelManager.appendStr(strAppendStr2, getUidsByArray(chatChannel.getChannelDeleteUidArray()));
                        if (chatChannel.cannotOperatedForMuti(1)) {
                            if (chatChannel.mailDataList != null) {
                                for (int i2 = 0; i2 < chatChannel.mailDataList.size(); i2++) {
                                    MailData mailData = chatChannel.mailDataList.get(i2);
                                    if (mailData != null && mailData.canDelete()) {
                                        ChannelManager.getInstance().deleteSysMailFromChannel(chatChannel, mailData, true);
                                    }
                                }
                            }
                            DBManager.getInstance().deleteSysMailChannel(chatChannel.getChatTable());
                            chatChannel.querySysMailCountFromDB();
                            chatChannel.queryUnreadSysMailCountFromDB();
                            ChannelManager.getInstance().calulateAllChannelUnreadNum();
                        } else {
                            ChannelManager.getInstance().deleteChannel(chatChannel);
                            this.adapter.list.remove(chatChannel);
                        }
                    }
                }
            }
        }
        notifyDataSetChanged();
        if (StringUtils.isNotEmpty(strAppendStr)) {
            if (ChatServiceController.isNearbyContactMode() || SwitchUtils.websocketDeleteEnable) {
                WebSocketManager.getInstance().deleteUserChat(ChatServiceController.contactMode, strAppendStr);
            } else {
                JniController.getInstance().excuteJNIVoidMethod("deleteMutiChatMail", new Object[]{strAppendStr, Integer.valueOf(ChatServiceController.contactMode)});
            }
        }
        if (StringUtils.isNotEmpty(strAppendStr2)) {
            JniController.getInstance().excuteJNIVoidMethod("deleteMutiMail", new Object[]{strAppendStr2, ""});
        }
    }

    public void afterDeleteMsgChannel() {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, new Object[0]);
        runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity.8
            /* JADX WARN: Removed duplicated region for block: B:20:0x0052  */
            @Override // java.lang.Runnable
            /*
                Code decompiled incorrectly, please refer to instructions dump.
                To view partially-correct add '--show-bad-code' argument
            */
            public void run() {
                /*
                    r5 = this;
                    boolean r0 = com.elex.chatservice.controller.ChatServiceController.isModContactMode()     // Catch: java.lang.Exception -> L6b
                    r1 = 1
                    r2 = 0
                    if (r0 == 0) goto L2d
                    com.elex.chatservice.model.ChannelManager r0 = com.elex.chatservice.model.ChannelManager.getInstance()     // Catch: java.lang.Exception -> L6b
                    java.util.List r0 = r0.getLoadedModChannel()     // Catch: java.lang.Exception -> L6b
                    com.elex.chatservice.model.ChannelManager r3 = com.elex.chatservice.model.ChannelManager.getInstance()     // Catch: java.lang.Exception -> L6b
                    java.util.List r3 = r3.getAllModChannel()     // Catch: java.lang.Exception -> L6b
                    if (r0 == 0) goto L52
                    int r4 = r0.size()     // Catch: java.lang.Exception -> L6b
                    if (r4 != 0) goto L52
                    if (r3 == 0) goto L52
                    int r0 = r0.size()     // Catch: java.lang.Exception -> L6b
                    int r3 = r3.size()     // Catch: java.lang.Exception -> L6b
                    if (r0 >= r3) goto L52
                    goto L53
                L2d:
                    com.elex.chatservice.model.ChannelManager r0 = com.elex.chatservice.model.ChannelManager.getInstance()     // Catch: java.lang.Exception -> L6b
                    java.util.List r0 = r0.getLoadedMessageChannel()     // Catch: java.lang.Exception -> L6b
                    com.elex.chatservice.model.ChannelManager r3 = com.elex.chatservice.model.ChannelManager.getInstance()     // Catch: java.lang.Exception -> L6b
                    java.util.List r3 = r3.getAllMessageChannel()     // Catch: java.lang.Exception -> L6b
                    if (r0 == 0) goto L52
                    int r4 = r0.size()     // Catch: java.lang.Exception -> L6b
                    if (r4 != 0) goto L52
                    if (r3 == 0) goto L52
                    int r0 = r0.size()     // Catch: java.lang.Exception -> L6b
                    int r3 = r3.size()     // Catch: java.lang.Exception -> L6b
                    if (r0 >= r3) goto L52
                    goto L53
                L52:
                    r1 = 0
                L53:
                    com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity r0 = com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity.this     // Catch: java.lang.Exception -> L6b
                    com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerAdapter r0 = r0.adapter     // Catch: java.lang.Exception -> L6b
                    if (r0 == 0) goto L6f
                    if (r1 == 0) goto L63
                    com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity r0 = com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity.this     // Catch: java.lang.Exception -> L6b
                    com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerAdapter r0 = r0.adapter     // Catch: java.lang.Exception -> L6b
                    r0.loadMoreData()     // Catch: java.lang.Exception -> L6b
                    goto L6f
                L63:
                    com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity r0 = com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity.this     // Catch: java.lang.Exception -> L6b
                    com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerAdapter r0 = r0.adapter     // Catch: java.lang.Exception -> L6b
                    r0.refreshAdapterList()     // Catch: java.lang.Exception -> L6b
                    goto L6f
                L6b:
                    r0 = move-exception
                    r0.printStackTrace()
                L6f:
                    return
                */
                throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerActivity.AnonymousClass8.run():void");
            }
        });
    }

    protected void actualRewardChannels(List<ChannelListItem> list) {
        ChatChannel chatChannel;
        String strAppendStr = "";
        for (int i = 0; i < list.size(); i++) {
            if (list.get(i) != null && (list.get(i) instanceof ChatChannel) && (chatChannel = (ChatChannel) list.get(i)) != null && chatChannel.channelType == 4) {
                strAppendStr = ChannelManager.appendStr(strAppendStr, getUidsByArray(chatChannel.getChannelRewardUidArray()));
            }
        }
        if (StringUtils.isNotEmpty(strAppendStr)) {
            JniController.getInstance().excuteJNIVoidMethod("rewardMutiMail", new Object[]{strAppendStr, ""});
            showRewardLoadingPopup();
        }
    }

    public static String getUidsByArray(List<String> list) {
        String str = "";
        for (int i = 0; i < list.size(); i++) {
            String str2 = list.get(i);
            if (!str2.equals("") && !str.contains(str2)) {
                str = str.equals("") ? str2 : str + "," + str2;
            }
        }
        return str;
    }

    @Override // com.elex.chatservice.view.actionbar.RecyclerActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    public void onDestroy() {
        super.onDestroy();
        this.mailReadStateChecked = false;
        SwipeMenuRecyclerListView swipeMenuRecyclerListView = this.mRecyclerView;
        if (swipeMenuRecyclerListView != null) {
            swipeMenuRecyclerListView.setMenuCreator(null);
            this.mRecyclerView.setOnMenuItemClickListener(null);
            this.mRecyclerView = null;
        }
        PullToRefreshSwipeRecyclerView pullToRefreshSwipeRecyclerView = this.channelListPullView;
        if (pullToRefreshSwipeRecyclerView != null) {
            pullToRefreshSwipeRecyclerView.setOnRefreshListener(null);
            this.channelListPullView = null;
        }
        CheckBox checkBox = this.mailButtonBarAll;
        if (checkBox != null) {
            checkBox.setOnClickListener(null);
            this.mailButtonBarAll = null;
        }
        ImageView imageView = this.mailButtonBarDelete;
        if (imageView != null) {
            imageView.setOnClickListener(null);
            this.mailButtonBarDelete = null;
        }
        ImageView imageView2 = this.mailButtonBarWrite;
        if (imageView2 != null) {
            imageView2.setOnClickListener(null);
            this.mailButtonBarWrite = null;
        }
        this.mailButtonBarLayout = null;
        Button button = this.actionbar_editButton;
        if (button != null) {
            button.setOnClickListener(null);
        }
        Button button2 = this.actionbar_returnButton;
        if (button2 != null) {
            button2.setOnClickListener(null);
        }
    }
}
