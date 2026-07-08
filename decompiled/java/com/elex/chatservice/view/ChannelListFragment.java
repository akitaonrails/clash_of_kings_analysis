package com.elex.chatservice.view;

import android.app.Activity;
import android.content.ComponentName;
import android.content.Intent;
import android.content.pm.ApplicationInfo;
import android.content.pm.ResolveInfo;
import android.graphics.Color;
import android.graphics.Point;
import android.graphics.drawable.ColorDrawable;
import android.net.Uri;
import android.os.Bundle;
import android.util.TypedValue;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.widget.AdapterView;
import android.widget.CheckBox;
import android.widget.CompoundButton;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ListAdapter;
import android.widget.RelativeLayout;
import android.widget.TextView;
import com.alibaba.fastjson.asm.Opcodes;
import com.baoyz.swipemenulistview.SwipeMenu;
import com.baoyz.swipemenulistview.SwipeMenuCreator;
import com.baoyz.swipemenulistview.SwipeMenuItem;
import com.baoyz.swipemenulistview.SwipeMenuLayout;
import com.baoyz.swipemenulistview.SwipeMenuListView;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatDot;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.MenuController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.controller.SwitchUtils;
import com.elex.chatservice.model.ApplicationItem;
import com.elex.chatservice.model.ChannelListItem;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.FlyMutiRewardInfo;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.LocalConfig;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.NearByManager;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.db.DBDefinition;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.model.mail.MailData;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.view.actionbar.ActionBarFragment;
import com.elex.chatservice.view.adapter.AbstractMailListAdapter;
import com.elex.chatservice.view.adapter.MainChannelAdapter;
import com.elex.chatservice.view.adapter.SysMailAdapter;
import com.elex.chatservice.view.banner.BannerAdapter;
import com.elex.chatservice.view.banner.BannerInfo;
import com.elex.chatservice.view.banner.ViewFlow;
import com.lee.pullrefresh.ui.PullToRefreshBase;
import com.lee.pullrefresh.ui.PullToRefreshSwipeListView;
import com.nineoldandroids.view.ViewHelper;
import com.parse.ParseException;
import java.util.ArrayList;
import java.util.List;
import java.util.Timer;
import java.util.TimerTask;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ChannelListFragment extends ActionBarFragment {
    private static final String TAG = "ChannelListFragment";
    protected static boolean dataChanged = false;
    protected static int lastScrollX = -1;
    protected static int lastScrollY = -1;
    protected static String lastSecondChannelId = "";
    public static boolean preventSecondChannelId = false;
    public static boolean rememberSecondChannelId = false;
    protected static int secondLastScrollX = -1;
    protected static int secondLastScrollY = -1;
    protected ChannelListActivity channelListActivity;
    private RelativeLayout channelListFragmentLayout;
    protected PullToRefreshSwipeListView channelListPullView;
    private FrameLayout channel_list_layout;
    private TextView checkboxLabel;
    private ImageView introducer_hand;
    private BannerAdapter mBannerAdapter;
    protected SwipeMenuListView mListView;
    private ViewFlow mViewFlow;
    private View mailButtonBarAll;
    private ImageView mailButtonBarDelete;
    private LinearLayout mailButtonBarLayout;
    private ImageView mailButtonBarReward;
    private CheckBox mailButtonBarUnread;
    private ImageView mailButtonBarWrite;
    private RelativeLayout mail_reward_layout;
    private ViewTreeObserver.OnGlobalLayoutListener onGlobalLayoutListener;
    private Timer timer;
    protected TextView tip_no_mail_textView;
    protected AbstractMailListAdapter adapter = null;
    public String channelId = "";
    private boolean allSelectedValue = false;
    public boolean mailReadStateChecked = false;
    private boolean isInEditMode = false;
    private boolean saveLocalConfig = false;
    private float offsetX = 0.0f;
    private int count = 0;
    private int toXDelta = 0;

    public void comfirmOperateMutiMail(List<ChannelListItem> list, int i) {
    }

    protected void jumpToSecondaryList() {
    }

    protected void onClearMenuClick(int i) {
    }

    protected void onDeleteMenuClick(int i) {
    }

    protected void onReadMenuClick(int i) {
    }

    protected void onRewardAllMenuClick(int i) {
    }

    protected void openItem(ChannelListItem channelListItem) {
    }

    protected void readDummyItem(int i) {
    }

    protected void restorePosition() {
    }

    static /* synthetic */ float access$2116(ChannelListFragment channelListFragment, float f) {
        float f2 = channelListFragment.offsetX + f;
        channelListFragment.offsetX = f2;
        return f2;
    }

    static /* synthetic */ float access$2124(ChannelListFragment channelListFragment, float f) {
        float f2 = channelListFragment.offsetX - f;
        channelListFragment.offsetX = f2;
        return f2;
    }

    static /* synthetic */ int access$2408(ChannelListFragment channelListFragment) {
        int i = channelListFragment.count;
        channelListFragment.count = i + 1;
        return i;
    }

    public boolean isInEditMode() {
        return this.isInEditMode;
    }

    public SwipeMenuListView getListView() {
        return this.mListView;
    }

    /* JADX WARN: Unsupported multi-entry loop pattern (BACK_EDGE: B:17:0x007e -> B:19:0x0081). Please report as a decompilation issue!!! */
    private void initBanner() {
        if (ChannelManager.bannerEnable) {
            if (StringUtils.isNotEmpty(this.channelId) && this.channelId.equals(MailManager.CHANNELID_NEAR_BY)) {
                return;
            }
            try {
                List<BannerInfo> bannerInfoList = ChannelManager.getInstance().getBannerInfoList();
                if (bannerInfoList != null && bannerInfoList.size() > 0) {
                    LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_VIEW, "list size:", Integer.valueOf(bannerInfoList.size()));
                    this.mBannerAdapter = new BannerAdapter(this.activity, bannerInfoList);
                    this.mViewFlow.setVisibility(0);
                    this.mViewFlow.setAdapter(this.mBannerAdapter);
                    this.mViewFlow.setmSideBuffer(bannerInfoList.size());
                    this.mViewFlow.setCurrentAdapterIndex(bannerInfoList.size() * 1000);
                    this.mViewFlow.setTimeSpan(8000L);
                    this.mViewFlow.startAutoFlowTimer();
                } else {
                    this.mViewFlow.setVisibility(8);
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    @Override // androidx.fragment.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_MAIL, TAG);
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
        int i = ChatServiceController.isNewMailUIEnable ? R.layout.cs__channel_list_new : R.layout.cs__channel_list;
        if (ConfigManager.getInstance().needRTL()) {
            i = R.layout.cs__channel_list_new_ar;
        }
        return layoutInflater.inflate(i, viewGroup, false);
    }

    public static void onChannelAdd() {
        dataChanged = true;
        if (ChatServiceController.getChannelListFragment() != null) {
            try {
                ChatServiceController.getChannelListFragment().reload();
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
        AbstractMailListAdapter abstractMailListAdapter;
        chatChannel.refreshRenderData();
        ChannelManager.getInstance().addToLoadedChannel(chatChannel);
        ChannelListFragment msgListFragment = ChatServiceController.isNewMailUIEnable ? ChatServiceController.getMsgListFragment() : ChatServiceController.getMainListFragment();
        if (msgListFragment != null && (abstractMailListAdapter = msgListFragment.adapter) != null && abstractMailListAdapter.list != null) {
            for (int i = 0; i < msgListFragment.adapter.list.size(); i++) {
                ChannelListItem channelListItem = msgListFragment.adapter.list.get(i);
                if ((channelListItem instanceof ChatChannel) && chatChannel.channelID.equals(((ChatChannel) channelListItem).channelID)) {
                    dataChanged = false;
                    msgListFragment.adapter.refreshOrder();
                    return;
                }
            }
            onChannelAdd();
        }
        if (ChatServiceController.getMainListFragment() != null) {
            ChatServiceController.getMainListFragment().notifyDataSetChanged();
        }
    }

    private static void refreshModChannel(ChatChannel chatChannel) {
        if (chatChannel == null || !chatChannel.isModChannel()) {
            return;
        }
        dataChanged = true;
    }

    public static void onChannelRefresh() {
        dataChanged = true;
        if (ChatServiceController.getMainListFragment() == null || ChatServiceController.getMainListFragment().adapter == null) {
            return;
        }
        ChatServiceController.getMainListFragment().refreshChannel();
    }

    public static void onMailDataAdded(MailData mailData) {
        dataChanged = true;
        if (ChatServiceController.getSysMailListFragment() != null) {
            ChatServiceController.getSysMailListFragment().refreshMailDataList(mailData);
        }
    }

    public static void onMailDataRefresh(MailData mailData) {
        dataChanged = true;
        if (ChatServiceController.getSysMailListFragment() != null) {
            ChatServiceController.getSysMailListFragment().updateMailDataList(mailData);
        }
    }

    public void reload() {
        if (this.adapter == null || this.activity == null) {
            return;
        }
        this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChannelListFragment.1
            @Override // java.lang.Runnable
            public void run() {
                try {
                    ChannelListFragment.this.adapter.reloadData();
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    @Override // androidx.fragment.app.Fragment
    public void onResume() {
        super.onResume();
        LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "onResume+ChannelListFragment");
        if (this.channelId.equals(MailManager.CHANNELID_MOD)) {
            ChatServiceController.contactMode = 1;
        } else if (this.channelId.equals(MailManager.CHANNELID_DRIFTING_BOTTLE)) {
            ChatServiceController.contactMode = 2;
        } else if (this.channelId.equals(MailManager.CHANNELID_NEAR_BY)) {
            ChatServiceController.contactMode = 3;
        } else {
            LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "onResume+ChannelListFragment+赋值=0");
            ChatServiceController.contactMode = 0;
        }
        ImageView imageView = this.introducer_hand;
        if (imageView != null && imageView.getVisibility() != 8) {
            this.introducer_hand.setVisibility(8);
        }
        refreshTitleLabel();
        if (!this.inited) {
            this.activity.showProgressBar();
            onBecomeVisible();
            return;
        }
        if (dataChanged || ChannelManager.getInstance().isInRootChannelList) {
            reload();
            dataChanged = false;
        } else {
            AbstractMailListAdapter abstractMailListAdapter = this.adapter;
            if (abstractMailListAdapter != null) {
                abstractMailListAdapter.refreshOrder();
            }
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
        if (this.tip_no_mail_textView == null || !ChatServiceController.isNewMailUIEnable) {
            return;
        }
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
        this.tip_no_mail_textView.setVisibility(8);
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment, androidx.fragment.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        TextView textView;
        super.onViewCreated(view, bundle);
        this.channelListFragmentLayout = (RelativeLayout) view.findViewById(R.id.channelListFragmentLayout);
        PullToRefreshSwipeListView pullToRefreshSwipeListView = (PullToRefreshSwipeListView) view.findViewById(R.id.channelListPullView);
        this.channelListPullView = pullToRefreshSwipeListView;
        pullToRefreshSwipeListView.setLanguage(LanguageManager.getLangByKey(LanguageKeys.TIP_LOADING));
        SwipeMenuListView refreshableView = this.channelListPullView.getRefreshableView();
        this.mListView = refreshableView;
        refreshableView.setCacheColorHint(0);
        if (ChatServiceController.isNewMailUIEnable) {
            this.mListView.setDivider(null);
            ImageUtil.setYRepeatingBG(this.activity, this.channelListPullView, R.drawable.mail_list_bg);
        } else {
            this.mListView.setDivider(this.activity.getResources().getDrawable(R.drawable.mail_separate3));
        }
        this.channelListPullView.setOnRefreshListener(new PullToRefreshBase.OnRefreshListener<SwipeMenuListView>() { // from class: com.elex.chatservice.view.ChannelListFragment.2
            @Override // com.lee.pullrefresh.ui.PullToRefreshBase.OnRefreshListener
            public void onPullDownToRefresh(PullToRefreshBase<SwipeMenuListView> pullToRefreshBase) {
            }

            @Override // com.lee.pullrefresh.ui.PullToRefreshBase.OnRefreshListener
            public void onPullUpToRefresh(PullToRefreshBase<SwipeMenuListView> pullToRefreshBase) {
                if (ChannelListFragment.this.adapter != null) {
                    if (ChannelListFragment.this.mailReadStateChecked && ChannelListFragment.this.adapter.hasMoreUnreadData()) {
                        ChannelListFragment.this.adapter.loadMoreUnreadData();
                    } else if (!ChannelListFragment.this.mailReadStateChecked && ChannelListFragment.this.adapter.hasMoreData()) {
                        ChannelListFragment.this.adapter.loadMoreData();
                    }
                    LogUtil.trackPageView("LoadMoreList-" + ChannelListFragment.this.channelId);
                }
            }
        });
        this.channel_list_layout = (FrameLayout) view.findViewById(R.id.channel_list_layout);
        ImageView imageView = (ImageView) view.findViewById(R.id.introducer_hand);
        this.introducer_hand = imageView;
        imageView.setVisibility(8);
        this.tip_no_mail_textView = (TextView) view.findViewById(R.id.tip_no_mail);
        if (ChatServiceController.isNewMailUIEnable && (textView = this.tip_no_mail_textView) != null) {
            textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_NO_MAIL));
            this.tip_no_mail_textView.setVisibility(8);
        }
        this.mailButtonBarLayout = (LinearLayout) view.findViewById(R.id.mailButtonBarLayout);
        this.mailButtonBarWrite = (ImageView) view.findViewById(R.id.mailButtonBarWrite);
        this.mailButtonBarReward = (ImageView) view.findViewById(R.id.mailButtonBarReward);
        this.mail_reward_layout = (RelativeLayout) view.findViewById(R.id.mail_reward_layout);
        if (StringUtils.isNotEmpty(this.channelId) && (this.channelId.equals(MailManager.CHANNELID_RECYCLE_BIN) || ChannelManager.isMainMsgChannel(this.channelId))) {
            this.mail_reward_layout.setVisibility(8);
        } else {
            this.mail_reward_layout.setVisibility(0);
        }
        this.mailButtonBarAll = view.findViewById(R.id.mailButtonBarAll);
        this.checkboxLabel = (TextView) view.findViewById(R.id.checkboxLabel);
        this.mailButtonBarDelete = (ImageView) view.findViewById(R.id.mailButtonBarDelete);
        CheckBox checkBox = (CheckBox) view.findViewById(R.id.mailButtonBarUnread);
        this.mailButtonBarUnread = checkBox;
        checkBox.setChecked(false);
        this.mailReadStateChecked = false;
        if (ChatServiceController.isNewMailUIEnable) {
            showBottomBar(false);
        }
        refreshTitleLabel();
        getTitleLabel().setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChannelListFragment.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
            }
        });
        showEditButton(true);
        getEditButton().setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChannelListFragment.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChannelListFragment.this.enterEditMode();
            }
        });
        getReturnButton().setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChannelListFragment.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChannelListFragment.this.exitEditMode();
            }
        });
        this.mailButtonBarAll.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChannelListFragment.6
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChannelListFragment.this.selectAll();
            }
        });
        TextView textView2 = this.checkboxLabel;
        if (textView2 != null) {
            textView2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChannelListFragment.7
                @Override // android.view.View.OnClickListener
                public void onClick(View view2) {
                    ((CheckBox) ChannelListFragment.this.mailButtonBarAll).setChecked(!((CheckBox) ChannelListFragment.this.mailButtonBarAll).isChecked());
                    ChannelListFragment.this.selectAll();
                }
            });
        }
        this.mailButtonBarDelete.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChannelListFragment.8
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChannelListFragment.this.operateMultiple(1);
                LogUtil.trackAction("click_" + ChannelListFragment.this.channelId + "_deletebar");
            }
        });
        this.mailButtonBarWrite.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChannelListFragment.9
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChannelListFragment.this.exitEditMode();
                ChannelListFragment.this.writeNewMail();
                LogUtil.trackAction("click_" + ChannelListFragment.this.channelId + "_writebar");
            }
        });
        this.mailButtonBarReward.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChannelListFragment.10
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                ChannelListFragment.this.operateMultiple(2);
                LogUtil.trackAction("click_" + ChannelListFragment.this.channelId + "_rewardbar");
            }
        });
        this.mailButtonBarUnread.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.chatservice.view.ChannelListFragment.11
            @Override // android.widget.CompoundButton.OnCheckedChangeListener
            public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                if (z) {
                    ChannelListFragment.this.mailReadStateChecked = true;
                    ChannelListFragment.this.adapter.reloadData();
                    LogUtil.trackAction("check" + ChannelListFragment.this.channelId + "_unreadbar");
                } else {
                    ChannelListFragment.this.mailReadStateChecked = false;
                    ChannelListFragment.this.adapter.reloadData();
                    LogUtil.trackAction("uncheck" + ChannelListFragment.this.channelId + "_unreadbar");
                }
                ChannelListFragment.this.refreshScrollLoadEnabled();
            }
        });
        this.mListView.setMenuCreator(new SwipeMenuCreator() { // from class: com.elex.chatservice.view.ChannelListFragment.12
            @Override // com.baoyz.swipemenulistview.SwipeMenuCreator
            public void create(SwipeMenu swipeMenu) {
                int viewType = swipeMenu.getViewType();
                if (viewType == 1) {
                    SwipeMenuItem swipeMenuItem = new SwipeMenuItem(ChannelListFragment.this.channelListActivity.getApplicationContext());
                    swipeMenuItem.setBackground(new ColorDrawable(Color.rgb(Opcodes.GETFIELD, 0, 0)));
                    swipeMenuItem.setTitle(LanguageManager.getLangByKey("108523"));
                    swipeMenuItem.setTitleSize(ScaleUtil.getAdjustTextSize(14.0f, ConfigManager.scaleRatio * ChannelListFragment.this.activity.getScreenCorrectionFactor()));
                    swipeMenuItem.setTitleColor(-1);
                    swipeMenuItem.setWidth(ChannelListFragment.this.dp2px(ScaleUtil.getAdjustTextSize(80.0f, ConfigManager.scaleRatio * ChannelListFragment.this.activity.getScreenCorrectionFactor())));
                    swipeMenu.addMenuItem(swipeMenuItem);
                    return;
                }
                if (viewType == 2) {
                    SwipeMenuItem swipeMenuItem2 = new SwipeMenuItem(ChannelListFragment.this.channelListActivity.getApplicationContext());
                    swipeMenuItem2.setBackground(new ColorDrawable(Color.rgb(ParseException.OPERATION_FORBIDDEN, ParseException.OPERATION_FORBIDDEN, ParseException.OPERATION_FORBIDDEN)));
                    swipeMenuItem2.setTitle(LanguageManager.getLangByKey(LanguageKeys.MENU_MARKASREAD));
                    swipeMenuItem2.setTitleSize(ScaleUtil.getAdjustTextSize(14.0f, ConfigManager.scaleRatio * ChannelListFragment.this.activity.getScreenCorrectionFactor()));
                    swipeMenuItem2.setTitleColor(-1);
                    swipeMenuItem2.setWidth(ChannelListFragment.this.dp2px(ScaleUtil.getAdjustTextSize(80.0f, ConfigManager.scaleRatio * ChannelListFragment.this.activity.getScreenCorrectionFactor())));
                    SwipeMenuItem swipeMenuItem3 = new SwipeMenuItem(ChannelListFragment.this.channelListActivity.getApplicationContext());
                    swipeMenuItem3.setBackground(new ColorDrawable(Color.rgb(Opcodes.GETFIELD, 0, 0)));
                    swipeMenuItem3.setTitle(LanguageManager.getLangByKey("108523"));
                    swipeMenuItem3.setTitleSize(ScaleUtil.getAdjustTextSize(14.0f, ConfigManager.scaleRatio * ChannelListFragment.this.activity.getScreenCorrectionFactor()));
                    swipeMenuItem3.setTitleColor(-1);
                    swipeMenuItem3.setWidth(ChannelListFragment.this.dp2px(ScaleUtil.getAdjustTextSize(80.0f, ConfigManager.scaleRatio * ChannelListFragment.this.activity.getScreenCorrectionFactor())));
                    if (ConfigManager.getInstance().needRTL()) {
                        swipeMenu.addMenuItem(swipeMenuItem3);
                        swipeMenu.addMenuItem(swipeMenuItem2);
                        return;
                    } else {
                        swipeMenu.addMenuItem(swipeMenuItem2);
                        swipeMenu.addMenuItem(swipeMenuItem3);
                        return;
                    }
                }
                if (viewType == 3) {
                    SwipeMenuItem swipeMenuItem4 = new SwipeMenuItem(ChannelListFragment.this.channelListActivity.getApplicationContext());
                    swipeMenuItem4.setBackground(new ColorDrawable(Color.rgb(ParseException.OPERATION_FORBIDDEN, ParseException.OPERATION_FORBIDDEN, ParseException.OPERATION_FORBIDDEN)));
                    swipeMenuItem4.setTitle(LanguageManager.getLangByKey(LanguageKeys.MENU_MARKASREAD));
                    swipeMenuItem4.setTitleSize(ScaleUtil.getAdjustTextSize(14.0f, ConfigManager.scaleRatio * ChannelListFragment.this.activity.getScreenCorrectionFactor()));
                    swipeMenuItem4.setTitleColor(-1);
                    swipeMenuItem4.setWidth(ChannelListFragment.this.dp2px(ScaleUtil.getAdjustTextSize(80.0f, ConfigManager.scaleRatio * ChannelListFragment.this.activity.getScreenCorrectionFactor())));
                    swipeMenu.addMenuItem(swipeMenuItem4);
                    return;
                }
                if (viewType != 4) {
                    if (viewType != 5) {
                        return;
                    }
                    SwipeMenuItem swipeMenuItem5 = new SwipeMenuItem(ChannelListFragment.this.channelListActivity.getApplicationContext());
                    swipeMenuItem5.setBackground(new ColorDrawable(Color.rgb(Opcodes.GETFIELD, 0, 0)));
                    swipeMenuItem5.setTitle(LanguageManager.getLangByKey(LanguageKeys.MENU_CLEAR));
                    swipeMenuItem5.setTitleSize(ScaleUtil.getAdjustTextSize(14.0f, ConfigManager.scaleRatio * ChannelListFragment.this.activity.getScreenCorrectionFactor()));
                    swipeMenuItem5.setTitleColor(-1);
                    swipeMenuItem5.setWidth(ChannelListFragment.this.dp2px(ScaleUtil.getAdjustTextSize(80.0f, ConfigManager.scaleRatio * ChannelListFragment.this.activity.getScreenCorrectionFactor())));
                    swipeMenu.addMenuItem(swipeMenuItem5);
                    return;
                }
                SwipeMenuItem swipeMenuItem6 = new SwipeMenuItem(ChannelListFragment.this.channelListActivity.getApplicationContext());
                swipeMenuItem6.setBackground(new ColorDrawable(Color.rgb(ParseException.OPERATION_FORBIDDEN, ParseException.OPERATION_FORBIDDEN, ParseException.OPERATION_FORBIDDEN)));
                swipeMenuItem6.setTitle(LanguageManager.getLangByKey(LanguageKeys.MENU_MARKASREAD));
                swipeMenuItem6.setTitleSize(ScaleUtil.getAdjustTextSize(14.0f, ConfigManager.scaleRatio * ChannelListFragment.this.activity.getScreenCorrectionFactor()));
                swipeMenuItem6.setTitleColor(-1);
                swipeMenuItem6.setWidth(ChannelListFragment.this.dp2px(ScaleUtil.getAdjustTextSize(80.0f, ConfigManager.scaleRatio * ChannelListFragment.this.activity.getScreenCorrectionFactor())));
                SwipeMenuItem swipeMenuItem7 = new SwipeMenuItem(ChannelListFragment.this.channelListActivity.getApplicationContext());
                swipeMenuItem7.setBackground(new ColorDrawable(Color.rgb(Opcodes.IINC, 98, 44)));
                swipeMenuItem7.setTitle(LanguageManager.getLangByKey(LanguageKeys.MENU_REWARD_ALL));
                swipeMenuItem7.setTitleSize(ScaleUtil.getAdjustTextSize(14.0f, ConfigManager.scaleRatio * ChannelListFragment.this.activity.getScreenCorrectionFactor()));
                swipeMenuItem7.setTitleColor(-1);
                swipeMenuItem7.setWidth(ChannelListFragment.this.dp2px(ScaleUtil.getAdjustTextSize(80.0f, ConfigManager.scaleRatio * ChannelListFragment.this.activity.getScreenCorrectionFactor())));
                if (ConfigManager.getInstance().needRTL()) {
                    swipeMenu.addMenuItem(swipeMenuItem7);
                    swipeMenu.addMenuItem(swipeMenuItem6);
                } else {
                    swipeMenu.addMenuItem(swipeMenuItem6);
                    swipeMenu.addMenuItem(swipeMenuItem7);
                }
            }
        });
        this.mListView.setOnItemClickListener(new AdapterView.OnItemClickListener() { // from class: com.elex.chatservice.view.ChannelListFragment.13
            @Override // android.widget.AdapterView.OnItemClickListener
            public void onItemClick(AdapterView<?> adapterView, View view2, int i, long j) {
                ChannelListFragment.this.onListItemClick(adapterView, view2, i);
            }
        });
        this.mListView.setOnMenuItemClickListener(new SwipeMenuListView.OnMenuItemClickListener() { // from class: com.elex.chatservice.view.ChannelListFragment.14
            @Override // com.baoyz.swipemenulistview.SwipeMenuListView.OnMenuItemClickListener
            public boolean onMenuItemClick(int i, SwipeMenu swipeMenu, int i2) {
                int viewType = swipeMenu.getViewType();
                if (ChannelListFragment.this.adapter instanceof MainChannelAdapter) {
                    if (i2 == 0) {
                        if (viewType == 4) {
                            if (ConfigManager.getInstance().needRTL()) {
                                ChannelListFragment.this.onRewardAllMenuClick(i);
                            } else {
                                ChannelListFragment.this.onReadMenuClick(i);
                            }
                        } else if (viewType == 5) {
                            ChannelListFragment.this.onClearMenuClick(i);
                        } else {
                            ChannelListFragment.this.onReadMenuClick(i);
                        }
                    } else if (i2 == 1 && viewType == 4) {
                        if (ConfigManager.getInstance().needRTL()) {
                            ChannelListFragment.this.onReadMenuClick(i);
                        } else {
                            ChannelListFragment.this.onRewardAllMenuClick(i);
                        }
                    }
                    return true;
                }
                ChannelListItem item = ChannelListFragment.this.adapter.getItem(i);
                if (item != null) {
                    if (item.isUnread()) {
                        if (i2 != 0) {
                            if (i2 == 1 && viewType == 2) {
                                if (ConfigManager.getInstance().needRTL()) {
                                    ChannelListFragment.this.onReadMenuClick(i);
                                } else {
                                    ChannelListFragment.this.onDeleteMenuClick(i);
                                }
                            }
                        } else if (viewType != 2 || ConfigManager.getInstance().needRTL()) {
                            ChannelListFragment.this.onDeleteMenuClick(i);
                        } else {
                            ChannelListFragment.this.onReadMenuClick(i);
                        }
                        return true;
                    }
                    if (i2 == 0) {
                        ChannelListFragment.this.onDeleteMenuClick(i);
                        return true;
                    }
                }
                return false;
            }
        });
        ViewFlow viewFlow = (ViewFlow) view.findViewById(R.id.viewflow);
        this.mViewFlow = viewFlow;
        if (viewFlow != null) {
            viewFlow.setVisibility(8);
        }
        this.onGlobalLayoutListener = new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.ChannelListFragment.15
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                ChannelListFragment.this.adjustHeight();
            }
        };
        this.channelListFragmentLayout.getChildAt(0).getViewTreeObserver().addOnGlobalLayoutListener(this.onGlobalLayoutListener);
        ((ChannelListActivity) getActivity()).fragment = this;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void selectAll() {
        AbstractMailListAdapter abstractMailListAdapter = this.adapter;
        if (abstractMailListAdapter == null || abstractMailListAdapter.list == null) {
            return;
        }
        this.allSelectedValue = !this.allSelectedValue;
        for (ChannelListItem channelListItem : this.adapter.list) {
            if (channelListItem != null) {
                channelListItem.checked = this.allSelectedValue;
            }
        }
        notifyDataSetChanged();
    }

    public void refreshTitle() {
        if (this.activity != null) {
            this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChannelListFragment.16
                @Override // java.lang.Runnable
                public void run() {
                    ChannelListFragment.this.refreshTitleLabel();
                }
            });
        }
    }

    public void refreshTitleLabel() {
        if (ServiceInterface.isHandlingGetNewMailMsg || MailManager.hasMoreNewMailToGet) {
            getTitleLabel().setText(LanguageManager.getLangByKey(LanguageKeys.TIP_LOADING));
        } else {
            setTitleLabel();
        }
    }

    protected void setTitleLabel() {
        getTitleLabel().setText(LanguageManager.getLangByKey(LanguageKeys.TITLE_MAIL));
    }

    protected void writeNewMail() {
        ServiceInterface.showWriteMailActivity(this.channelListActivity, false, null, null, null);
    }

    public void onLoadMoreComplete() {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        if (this.activity != null) {
            this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChannelListFragment.17
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        ChannelListFragment.this.notifyDataSetChanged();
                        ChannelListFragment.this.channelListPullView.onPullDownRefreshComplete();
                        ChannelListFragment.this.channelListPullView.onPullUpRefreshComplete();
                        ChannelListFragment.this.refreshScrollLoadEnabled();
                        if (ChannelListFragment.this.adapter != null) {
                            ChannelListFragment.this.adapter.isLoadingMore = false;
                            ChannelListFragment.this.adapter.refreshAdapterList();
                        }
                        ChannelListFragment.this.activity.hideProgressBar();
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            });
        }
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment
    protected void onBecomeVisible() {
        if (this.inited) {
            this.activity.hideProgressBar();
            return;
        }
        jumpToSecondaryList();
        this.timerDelay = 0;
        startTimer();
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment
    protected void createList() {
        this.adapter.fragment = this;
        refreshScrollLoadEnabled();
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment
    protected void renderList() {
        AbstractMailListAdapter abstractMailListAdapter = this.adapter;
        if (abstractMailListAdapter != null) {
            this.mListView.setAdapter((ListAdapter) abstractMailListAdapter);
        }
        restorePosition();
        this.activity.hideProgressBar();
        initBanner();
    }

    protected void enterEditMode() {
        this.isInEditMode = true;
        showEditButton(false);
        showBottomBar(true);
    }

    protected void exitEditMode() {
        this.isInEditMode = false;
        showEditButton(true);
        showBottomBar(false);
    }

    public void notifyDataSetChanged() {
        try {
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
            AbstractMailListAdapter abstractMailListAdapter = this.adapter;
            if (abstractMailListAdapter != null) {
                abstractMailListAdapter.notifyDataSetChangedOnUI();
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public void showMutiRewardFlyAnimation(FlyMutiRewardInfo flyMutiRewardInfo) {
        if (this.activity != null) {
            this.activity.showFlyMutiReward(flyMutiRewardInfo);
        }
    }

    private void openDummyChannel(ChannelListItem channelListItem, int i) {
        if (i % 2 == 0) {
            ServiceInterface.showChatActivity((Activity) this.channelListActivity, 0, false);
        } else {
            ServiceInterface.showChannelListActivity(this.channelListActivity, true, 4, "dummyList", false);
        }
    }

    protected void openChannel(ChatChannel chatChannel) {
        int i;
        MailData newWorldBossMailData;
        ChatServiceController.isCreateChatRoom = false;
        if (chatChannel.channelType < 4 || chatChannel.channelType == 11) {
            if (chatChannel.channelType == 2 || chatChannel.channelType == 3 || chatChannel.channelType == 11) {
                if (chatChannel.isMainMsgChannel()) {
                    ServiceInterface.showChannelListActivity(this.channelListActivity, false, 2, chatChannel.channelID, false);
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
                ServiceInterface.showChatActivity((Activity) this.channelListActivity, chatChannel.channelType, false);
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
            ServiceInterface.showChatActivity((Activity) this.channelListActivity, chatChannel.channelType, false);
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
            stopRewardMenuAnimationTimer();
            ServiceInterface.showChannelListActivity(this.channelListActivity, true, 4, chatChannel.channelID, false);
            LogUtil.trackPageView("openChannel_" + chatChannel.channelID);
        }
    }

    public void showRewardMenuIntroduceAniamtion() {
        ChatChannel chatChannel;
        AbstractMailListAdapter abstractMailListAdapter = this.adapter;
        if (abstractMailListAdapter == null || abstractMailListAdapter.list == null || this.adapter.list.size() <= 0) {
            return;
        }
        SDKLog.d(TAG, "showRewardMenuIntroduceAniamtion 1");
        ArrayList<ChannelListItem> arrayList = this.adapter.list;
        for (int i = 0; i < arrayList.size(); i++) {
            ChannelListItem channelListItem = arrayList.get(i);
            if (channelListItem != null && (channelListItem instanceof ChatChannel) && (chatChannel = (ChatChannel) channelListItem) != null && chatChannel.isRewardAllChannel() && chatChannel.hasMailDataInDBByType(4) && i >= this.mListView.getFirstVisiblePosition() && i <= this.mListView.getLastVisiblePosition()) {
                SDKLog.d(TAG, "showRewardMenuIntroduceAniamtion 2");
                int[] iArr = {0, 0};
                this.channel_list_layout.getLocationInWindow(iArr);
                SwipeMenuListView swipeMenuListView = this.mListView;
                View childAt = swipeMenuListView.getChildAt(i - swipeMenuListView.getFirstVisiblePosition());
                if (childAt == null || !(childAt instanceof SwipeMenuLayout)) {
                    return;
                }
                final SwipeMenuLayout swipeMenuLayout = (SwipeMenuLayout) childAt;
                int[] iArr2 = {0, 0};
                childAt.getLocationInWindow(iArr2);
                int i2 = iArr2[1] - iArr[1];
                int screenWidth = -ScaleUtil.dip2px(10.0f);
                this.mListView.smoothCloseMenu();
                if (!ConfigManager.getInstance().needRTL()) {
                    screenWidth = ScaleUtil.getScreenWidth() - ((int) ((((double) ScaleUtil.dip2px(30.0f)) * ConfigManager.scaleRatio) * this.activity.getScreenCorrectionFactor()));
                }
                this.introducer_hand.setVisibility(0);
                FrameLayout.LayoutParams layoutParams = (FrameLayout.LayoutParams) this.introducer_hand.getLayoutParams();
                layoutParams.topMargin = i2;
                layoutParams.leftMargin = screenWidth;
                this.introducer_hand.setLayoutParams(layoutParams);
                ViewHelper.setTranslationX(this.introducer_hand, 0.0f);
                this.offsetX = 0.0f;
                this.toXDelta = dp2px(ScaleUtil.getAdjustTextSize(80.0f, ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor())) * 2;
                this.count = 0;
                swipeMenuLayout.setIsOpen(true);
                this.timer = new Timer(ThreadFactoryUtils.timerName(TAG));
                this.timer.scheduleAtFixedRate(new TimerTask() { // from class: com.elex.chatservice.view.ChannelListFragment.18
                    @Override // java.util.TimerTask, java.lang.Runnable
                    public void run() {
                        if (ChannelListFragment.this.activity != null) {
                            ChannelListFragment.this.activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChannelListFragment.18.1
                                @Override // java.lang.Runnable
                                public void run() throws Throwable {
                                    if (!ChannelListFragment.this.saveLocalConfig) {
                                        LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
                                        if (localConfig == null || localConfig.isRewardMenuAnimationShowed()) {
                                            if (localConfig == null) {
                                                LocalConfig localConfig2 = new LocalConfig();
                                                localConfig2.setRewardMenuAnimationShowed(true);
                                                ConfigManager.getInstance().setLocalConfig(localConfig2);
                                            }
                                            ChannelListFragment.this.saveLocalConfig = true;
                                        } else {
                                            localConfig.setRewardMenuAnimationShowed(true);
                                        }
                                        ConfigManager.getInstance().saveLocalConfig();
                                        ChannelListFragment.this.saveLocalConfig = true;
                                    }
                                    if (!ConfigManager.getInstance().needRTL()) {
                                        ChannelListFragment.access$2124(ChannelListFragment.this, 1.0f);
                                    } else {
                                        ChannelListFragment.access$2116(ChannelListFragment.this, 1.0f);
                                    }
                                    if (Math.abs(ChannelListFragment.this.offsetX) <= ChannelListFragment.this.toXDelta) {
                                        ViewHelper.setTranslationX(ChannelListFragment.this.introducer_hand, ChannelListFragment.this.offsetX);
                                        swipeMenuLayout.setIsOpen(true);
                                        swipeMenuLayout.swipe((int) Math.abs(ChannelListFragment.this.offsetX));
                                    } else {
                                        if (ChannelListFragment.this.count >= 300) {
                                            if (ChannelListFragment.this.count >= 300) {
                                                ChannelListFragment.this.introducer_hand.setVisibility(8);
                                                swipeMenuLayout.smoothCloseMenu();
                                                ChannelListFragment.this.stopRewardMenuAnimationTimer();
                                                return;
                                            }
                                            return;
                                        }
                                        ChannelListFragment.access$2408(ChannelListFragment.this);
                                    }
                                }
                            });
                        } else {
                            ChannelListFragment.this.stopRewardMenuAnimationTimer();
                        }
                    }
                }, 0L, 2L);
                return;
            }
        }
    }

    public void stopRewardMenuAnimationTimer() {
        Timer timer = this.timer;
        if (timer != null) {
            timer.cancel();
            this.timer.purge();
            this.timer = null;
        }
    }

    private void transportAndShowMailData(MailData mailData) {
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
                this.activity.showProgressBar();
            }
            if (mailData.getChannelId().equals(MailManager.CHANNELID_RESOURCE) || mailData.getChannelId().equals(MailManager.CHANNELID_KNIGHT) || mailData.getChannelId().equals(MailManager.CHANNELID_MONSTER) || mailData.getChannelId().equals(MailManager.CHANNELID_NEW_WORLD_BOSS)) {
                return;
            }
            MailManager.getInstance().transportNeiberMailData(mailData, true, true);
        }
    }

    protected void openMail(MailData mailData) {
        if (mailData != null) {
            LogUtil.trackPageView("ShowSysMail-" + mailData.channelId);
            transportAndShowMailData(mailData);
            readSystemMail(mailData);
        }
    }

    private void readSystemMail(MailData mailData) {
        if (mailData.isUnread()) {
            mailData.setStatus(1);
            JniController.getInstance().excuteJNIVoidMethod("readMail", new Object[]{mailData.getUid(), Integer.valueOf(mailData.getType())});
            ChatChannel chatChannel = ((SysMailAdapter) this.adapter).parentChannel;
            if (chatChannel != null && StringUtils.isNotEmpty(mailData.getRewardId()) && mailData.getRewardStatus() == 1) {
                refreshRewardMailChannel(mailData, chatChannel);
            } else {
                DBManager.getInstance().updateMail(mailData);
            }
            if (chatChannel != null) {
                if (chatChannel.unreadCount > 0) {
                    chatChannel.unreadCount--;
                    ChannelManager.getInstance().calulateAllChannelUnreadNum();
                }
                chatChannel.latestModifyTime = TimeManager.getInstance().getCurrentTimeMS();
                DBManager.getInstance().updateChannel(chatChannel);
            }
        }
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

    private void open(ApplicationInfo applicationInfo) {
        Intent intent = new Intent("android.intent.action.MAIN", (Uri) null);
        intent.addCategory("android.intent.category.LAUNCHER");
        intent.setPackage(applicationInfo.packageName);
        List<ResolveInfo> listQueryIntentActivities = this.channelListActivity.getPackageManager().queryIntentActivities(intent, 0);
        if (listQueryIntentActivities == null || listQueryIntentActivities.size() <= 0) {
            return;
        }
        ResolveInfo resolveInfo = listQueryIntentActivities.get(0);
        String str = resolveInfo.activityInfo.packageName;
        String str2 = resolveInfo.activityInfo.name;
        Intent intent2 = new Intent("android.intent.action.MAIN");
        intent2.addCategory("android.intent.category.LAUNCHER");
        intent2.setComponent(new ComponentName(str, str2));
        startActivity(intent2);
        this.channelListActivity.overridePendingTransition(R.anim.in_from_right, R.anim.out_to_left);
    }

    public boolean handleBackPressed() {
        if (!this.isInEditMode) {
            return false;
        }
        exitEditMode();
        return true;
    }

    protected void showEditButton(boolean z) {
        getEditButton().setVisibility(z ? 0 : 8);
        getReturnButton().setVisibility(z ? 8 : 0);
    }

    private void showBottomBar(boolean z) {
        this.mailButtonBarLayout.setVisibility(z ? 0 : 8);
    }

    public void adjustHeight() {
        if (!ConfigManager.getInstance().scaleFontandUI) {
            this.adjustSizeCompleted = true;
            return;
        }
        if (this.adjustSizeCompleted) {
            return;
        }
        if (ChatServiceController.isNewMailUIEnable && this.mailButtonBarLayout.getWidth() != 0) {
            RelativeLayout.LayoutParams layoutParams = (RelativeLayout.LayoutParams) this.mailButtonBarLayout.getLayoutParams();
            layoutParams.height = (int) (ConfigManager.scaleRatioButton * 70.0d);
            this.mailButtonBarLayout.setLayoutParams(layoutParams);
        }
        int iDip2px = (int) (((double) ScaleUtil.dip2px(65.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
        ViewFlow viewFlow = this.mViewFlow;
        if (viewFlow != null) {
            RelativeLayout.LayoutParams layoutParams2 = (RelativeLayout.LayoutParams) viewFlow.getLayoutParams();
            layoutParams2.height = iDip2px;
            this.mViewFlow.setLayoutParams(layoutParams2);
        }
        if (this.introducer_hand != null) {
            SDKLog.d(TAG, "introducer_hand!=null");
            FrameLayout.LayoutParams layoutParams3 = (FrameLayout.LayoutParams) this.introducer_hand.getLayoutParams();
            layoutParams3.width = (int) (((double) ScaleUtil.dip2px(40.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
            layoutParams3.height = (int) (((double) ScaleUtil.dip2px(36.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
            this.introducer_hand.setLayoutParams(layoutParams3);
        }
        this.adjustSizeCompleted = true;
        showBottomBar(false);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public int dp2px(int i) {
        return (int) TypedValue.applyDimension(1, i, getResources().getDisplayMetrics());
    }

    protected Point getCurrentPos() {
        SwipeMenuListView swipeMenuListView = this.mListView;
        if (swipeMenuListView == null) {
            return null;
        }
        int firstVisiblePosition = swipeMenuListView.getFirstVisiblePosition();
        View childAt = this.mListView.getChildAt(0);
        return new Point(firstVisiblePosition, childAt != null ? childAt.getTop() - this.mListView.getPaddingTop() : 0);
    }

    protected void deleteDummyItem(int i) {
        this.adapter.list.remove(i);
        notifyDataSetChanged();
    }

    protected void readChannel(int i) {
        ChatChannel chatChannel = (ChatChannel) this.adapter.getItem(i);
        if (chatChannel.channelType == 0 || chatChannel.channelType == 1 || chatChannel.channelType == 8 || chatChannel.channelType == 10 || chatChannel.channelType == 7) {
            return;
        }
        if (chatChannel.channelType == 2) {
            ChatServiceController.getChannelListFragment().actualReadSingleChannel(chatChannel);
        } else if (chatChannel.channelType == 3 || chatChannel.channelType == 11) {
            ChatServiceController.getChannelListFragment().actualReadSingleChannel(chatChannel);
        }
    }

    protected void deleteChannel(int i) {
        String langByKey;
        ChatChannel chatChannel = (ChatChannel) this.adapter.getItem(i);
        if (ChatServiceController.getChannelListFragment() == null || chatChannel.channelType == 0 || chatChannel.channelType == 1 || chatChannel.channelType == 8 || chatChannel.channelType == 7 || chatChannel.channelType == 10) {
            return;
        }
        if (chatChannel.channelType == 2) {
            ChatServiceController.getChannelListFragment().actualDeleteSingleChannel(chatChannel);
            return;
        }
        if (chatChannel.channelType == 3 || chatChannel.channelType == 11) {
            ChatServiceController.getChannelListFragment().actualDeleteSingleChannel(chatChannel);
        } else if (chatChannel.channelType == 4) {
            if (chatChannel.cannotOperatedForMuti(1)) {
                langByKey = LanguageManager.getLangByKey(LanguageKeys.MAIL_DELETE_NOTIFY_REWARD_OR_LOCK);
            } else {
                langByKey = LanguageManager.getLangByKey(LanguageKeys.MAIL_DELETE_THESE_COMFIRM);
            }
            MenuController.showDeleteChannelConfirm(langByKey, chatChannel);
        }
    }

    protected void deleteSysMail(int i) {
        MailData mailData;
        if (this.adapter.getCount() > 0 && (mailData = (MailData) this.adapter.getItem(i)) != null) {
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
            if (ChatServiceController.getChannelListFragment() != null) {
                ChatServiceController.getChannelListFragment().actualDeleteSingleSysMail(mailData);
            }
        }
    }

    protected void readSysMail(int i) {
        MailData mailData;
        if (this.adapter.getCount() > 0 && (mailData = (MailData) this.adapter.getItem(i)) != null) {
            ChatServiceController.getChannelListFragment().actualReadSingleSysMail(mailData);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Removed duplicated region for block: B:57:0x00bc  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void operateMultiple(int r9) {
        /*
            r8 = this;
            java.util.ArrayList r0 = new java.util.ArrayList
            r0.<init>()
            com.elex.chatservice.view.adapter.AbstractMailListAdapter r1 = r8.adapter
            java.util.ArrayList<com.elex.chatservice.model.ChannelListItem> r1 = r1.list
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
            com.elex.chatservice.controller.MenuController.showOperateMutiMail(r1, r0, r9)
            return
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.ChannelListFragment.operateMultiple(int):void");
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

    public void actualReadSingleSysMail(MailData mailData) {
        readSystemMail(mailData);
        AbstractMailListAdapter abstractMailListAdapter = this.adapter;
        if (abstractMailListAdapter != null) {
            abstractMailListAdapter.notifyDataSetChangedOnUI();
        }
    }

    public void actualDeleteSingleChannel(ChatChannel chatChannel) {
        ArrayList arrayList = new ArrayList();
        arrayList.add(chatChannel);
        actualDeleteChannels(arrayList);
    }

    public void actualReadSingleChannel(ChatChannel chatChannel) {
        if (chatChannel.channelType == 2 || chatChannel.channelType == 3 || chatChannel.channelType == 11) {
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
            chatChannel.markAsRead();
            if (ChatServiceController.getChannelListFragment() != null) {
                ChatServiceController.getChannelListFragment().notifyDataSetChanged();
            }
        }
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
        this.adapter.notifyDataSetChangedOnUI();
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

    /* JADX WARN: Removed duplicated region for block: B:40:0x00be  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void afterDeleteMsgChannel() {
        /*
            Method dump skipped, instruction units count: 205
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.ChannelListFragment.afterDeleteMsgChannel():void");
    }

    protected void actualRewardChannels(List<ChannelListItem> list) {
        ChatChannel chatChannel;
        String strAppendStr = "";
        for (int i = 0; i < list.size(); i++) {
            if (list.get(i) != null && (list.get(i) instanceof ChatChannel) && (chatChannel = (ChatChannel) list.get(i)) != null && chatChannel.channelType == 4) {
                String uidsByArray = getUidsByArray(chatChannel.getChannelRewardUidArray());
                chatChannel.getChannelRewardTypes();
                strAppendStr = ChannelManager.appendStr(strAppendStr, uidsByArray);
            }
        }
        if (strAppendStr.equals("")) {
            return;
        }
        JniController.getInstance().excuteJNIVoidMethod("rewardMutiMail", new Object[]{strAppendStr, ""});
        this.activity.showRewardLoadingPopup();
    }

    protected void actualDeleteSysMails(List<ChannelListItem> list) {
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

    protected void actualRewardSysMails(List<ChannelListItem> list) {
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

    protected void onListItemClick(AdapterView<?> adapterView, View view, int i) {
        ChannelListItem channelListItem = (ChannelListItem) adapterView.getItemAtPosition(i);
        if (channelListItem == null) {
            return;
        }
        if (this.isInEditMode) {
            CheckBox checkBox = (CheckBox) view.findViewById(R.id.channel_checkBox);
            channelListItem.checked = !channelListItem.checked;
            checkBox.setChecked(channelListItem.checked);
        } else {
            if (ChatServiceController.getInstance().isInDummyHost()) {
                if (ChatServiceController.isNewMailUIEnable) {
                    openItem((ChannelListItem) adapterView.getItemAtPosition(i));
                    return;
                } else {
                    openDummyChannel((ApplicationItem) adapterView.getItemAtPosition(i), i);
                    return;
                }
            }
            openItem(channelListItem);
        }
    }

    @Override // com.elex.chatservice.view.actionbar.ActionBarFragment, androidx.fragment.app.Fragment
    public void onDestroy() {
        FrameLayout frameLayout;
        SDKLog.d(TAG, "channelListfragment onDestory");
        stopRewardMenuAnimationTimer();
        AbstractMailListAdapter abstractMailListAdapter = this.adapter;
        if (abstractMailListAdapter != null) {
            abstractMailListAdapter.destroy();
            this.adapter = null;
        }
        this.mailReadStateChecked = false;
        SwipeMenuListView swipeMenuListView = this.mListView;
        if (swipeMenuListView != null) {
            swipeMenuListView.setMenuCreator(null);
            this.mListView.setOnItemClickListener(null);
            this.mListView.setOnMenuItemClickListener(null);
            this.mListView = null;
        }
        PullToRefreshSwipeListView pullToRefreshSwipeListView = this.channelListPullView;
        if (pullToRefreshSwipeListView != null) {
            pullToRefreshSwipeListView.setOnRefreshListener(null);
            this.channelListPullView = null;
        }
        View view = this.mailButtonBarAll;
        if (view != null) {
            view.setOnClickListener(null);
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
        TextView textView = this.checkboxLabel;
        if (textView != null) {
            textView.setOnClickListener(null);
            this.checkboxLabel = null;
        }
        this.mailButtonBarLayout = null;
        if (getTitleLabel() != null) {
            getTitleLabel().setOnClickListener(null);
        }
        if (getEditButton() != null) {
            getEditButton().setOnClickListener(null);
        }
        if (getReturnButton() != null) {
            getReturnButton().setOnClickListener(null);
        }
        if (this.activity != null && (frameLayout = (FrameLayout) this.activity.findViewById(android.R.id.content)) != null && frameLayout.getChildAt(0) != null && frameLayout.getChildAt(0).getViewTreeObserver() != null) {
            frameLayout.getChildAt(0).getViewTreeObserver().removeOnGlobalLayoutListener(this.onGlobalLayoutListener);
        }
        this.onGlobalLayoutListener = null;
        if (getActivity() != null) {
            ((ChannelListActivity) getActivity()).fragment = null;
        }
        super.onDestroy();
    }
}
