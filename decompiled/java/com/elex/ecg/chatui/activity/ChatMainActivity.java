package com.elex.ecg.chatui.activity;

import android.app.Activity;
import android.app.AlertDialog;
import android.app.Dialog;
import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.graphics.drawable.AnimationDrawable;
import android.graphics.drawable.Drawable;
import android.os.Bundle;
import android.text.TextUtils;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.widget.CheckBox;
import android.widget.ImageView;
import android.widget.TextView;
import androidx.lifecycle.Observer;
import androidx.viewpager.widget.ViewPager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.config.ChatSetting;
import com.elex.chatservice.config.ConfigManager;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.LiveDataBus;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.translate.TranslateHelper;
import com.elex.ecg.chatui.adapter.ChatMainStatePagerAdapter;
import com.elex.ecg.chatui.data.model.impl.conversation.AllianceSystemConversation;
import com.elex.ecg.chatui.data.model.impl.conversation.CountrySystemConversation;
import com.elex.ecg.chatui.developer.DeveloperClick;
import com.elex.ecg.chatui.fragment.ChatTabFragment;
import com.elex.ecg.chatui.fragment.CustomFragment;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.manager.ChatListUIManager;
import com.elex.ecg.chatui.manager.ConversationManager;
import com.elex.ecg.chatui.manager.GroupManager;
import com.elex.ecg.chatui.manager.MessageManager;
import com.elex.ecg.chatui.view.custom.CustomViewPager;
import com.elex.ecg.chatui.viewmodel.IConversationListView;
import com.elex.ecg.chatui.viewmodel.IConversationView;
import com.elex.ecg.chatui.viewmodel.impl.conversation.BattleItem;
import com.elex.ecg.chatui.viewmodel.impl.conversation.WorldChpTeamItem;
import com.elex.ecg.chatui.widget.Actionbar;
import com.elex.ecg.chatui.widget.ChatTabLayout;
import com.elex.ecg.chatui.widget.TopNoticeView;
import com.elex.timeline.utils.TimeUtil;
import com.google.android.material.tabs.TabLayout;
import io.reactivex.SingleObserver;
import io.reactivex.android.schedulers.AndroidSchedulers;
import io.reactivex.disposables.CompositeDisposable;
import io.reactivex.disposables.Disposable;
import io.reactivex.functions.Consumer;
import io.reactivex.schedulers.Schedulers;
import java.util.Arrays;
import java.util.List;
import java.util.Map;
import net.aihelp.chatservice.ElvaChatServiceHelper;
import pub.devrel.easypermissions.AppSettingsDialog;
import pub.devrel.easypermissions.EasyPermissions;
import skin.support.annotation.Skinable;

/* JADX INFO: loaded from: classes3.dex */
@Skinable
public class ChatMainActivity extends BaseFragmentActivity implements EasyPermissions.PermissionCallbacks {
    private static final String BATTLE_ARGS = "battle_args";
    private static final String CURRENT_CONVERSATIONTYPE_TAB = "current_tab";
    private static final int REQUEST_CODE_CHOICE_MEMBER = 10000;
    private static final String TAG = "ChatMainActivity";
    private static final String WORLD_CHP_TEAM_ARGS = "world_chp_team_args";
    private float downX;
    private float downY;
    private boolean isNeedShowNotice;
    private Actionbar mActionbar;
    private ChatMainStatePagerAdapter mAdapter;
    private boolean mBattle;
    private int mCurrentTabConversationType;
    protected CompositeDisposable mDisposable;
    private View mRedPackageContainer;
    private ImageView mRedPackageTipView;
    private ChatTabLayout mTabLayout;
    private CustomViewPager mViewPager;
    private boolean mWorldChpTeam;
    private TextView tabTitle;

    @Override // com.elex.ecg.chatui.activity.BaseFragmentActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        setContentView(R.layout.ecg_chatui_activity_chat_main);
        initData(bundle);
        initActionbarView();
        initView();
        initViewPager();
        initTWNoticeView();
        MaskWordManager.showDialog(this);
        this.isNeedShowNotice = getApplication().getSharedPreferences("ChatLimitNotice", 0).getBoolean("ifNeedShowNotice", false);
        LiveDataBus.get().with("sectForceRoomChanged", String.class).observe(this, new Observer() { // from class: com.elex.ecg.chatui.activity.ChatMainActivity$$ExternalSyntheticLambda1
            @Override // androidx.lifecycle.Observer
            public final void onChanged(Object obj) {
                this.f$0.m328lambda$onCreate$0$comelexecgchatuiactivityChatMainActivity((String) obj);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$onCreate$0$com-elex-ecg-chatui-activity-ChatMainActivity, reason: not valid java name */
    /* synthetic */ void m328lambda$onCreate$0$comelexecgchatuiactivityChatMainActivity(String str) {
        initViewPager();
    }

    @Override // androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onSaveInstanceState(Bundle bundle) {
        super.onSaveInstanceState(bundle);
        bundle.putInt(CURRENT_CONVERSATIONTYPE_TAB, this.mCurrentTabConversationType);
        bundle.putBoolean(BATTLE_ARGS, this.mBattle);
        bundle.putBoolean(WORLD_CHP_TEAM_ARGS, this.mWorldChpTeam);
    }

    @Override // com.elex.ecg.chatui.activity.BaseFragmentActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onResume() {
        SDKLog.d(TAG, "onResume");
        super.onResume();
        TranslateHelper.setInChat(true);
        initDisposable();
        if (this.isNeedShowNotice) {
            showNoticeDialog();
        }
    }

    @Override // androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onPause() {
        SDKLog.d(TAG, "onPause");
        super.onPause();
        TranslateHelper.setInChat(false);
        clearDisposable();
    }

    @Override // androidx.activity.ComponentActivity, android.app.Activity
    public void onBackPressed() {
        onBack();
    }

    @Override // com.elex.ecg.chatui.activity.BaseFragmentActivity, android.app.Activity
    public void finish() {
        SDKLog.d(TAG, "finish");
        super.finish();
    }

    @Override // com.elex.ecg.chatui.activity.BaseFragmentActivity
    protected void onBack() {
        ChatListUIManager.getInstance().clearAll();
        super.onBack();
    }

    @Override // com.elex.ecg.chatui.activity.BaseFragmentActivity
    protected void onClose() {
        ChatListUIManager.getInstance().clearAll();
        super.onClose();
    }

    @Override // com.elex.ecg.chatui.activity.BaseFragmentActivity
    protected void onChoice(boolean z) {
        CustomViewPager customViewPager;
        super.onChoice(z);
        SDKLog.d(TAG, "onChoice:" + z);
        ChatMainStatePagerAdapter chatMainStatePagerAdapter = this.mAdapter;
        if (chatMainStatePagerAdapter == null || (customViewPager = this.mViewPager) == null) {
            return;
        }
        chatMainStatePagerAdapter.onChoice(customViewPager.getCurrentItem(), z);
    }

    protected void onCountryNotice() {
        if (isInPve()) {
            MessageManager.showChatNotice(this, LanguageManager.getLangByKey(LanguageKeys.KEY_NOTICE_FORBIDDEN_OPERATE_IN_PVE), new MessageManager.OnMessageDialogClickListener() { // from class: com.elex.ecg.chatui.activity.ChatMainActivity.1
                @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
                public void onCancelClick(Dialog dialog) {
                }

                @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
                public void onDialogDismiss(DialogInterface dialogInterface) {
                }

                @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
                public void onDialogShowed(DialogInterface dialogInterface) {
                }

                @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
                public void onOkClick(Dialog dialog) {
                    dialog.cancel();
                }
            });
        } else {
            ConversationManager.getInstance().querySingleCustomConversationList().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new SingleObserver<IConversationListView>() { // from class: com.elex.ecg.chatui.activity.ChatMainActivity.2
                @Override // io.reactivex.SingleObserver
                public void onError(Throwable th) {
                }

                @Override // io.reactivex.SingleObserver
                public void onSubscribe(Disposable disposable) {
                    ChatMainActivity.this.mDisposable.add(disposable);
                }

                @Override // io.reactivex.SingleObserver
                public void onSuccess(IConversationListView iConversationListView) {
                    for (IConversationView iConversationView : iConversationListView.getConversions()) {
                        if (iConversationView.getConversation() instanceof CountrySystemConversation) {
                            ChatActivity.showActivity(this, iConversationView.getConversation());
                        }
                    }
                }
            });
        }
    }

    protected void onAllianceNotice() {
        ConversationManager.getInstance().querySingleCustomConversationList().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new SingleObserver<IConversationListView>() { // from class: com.elex.ecg.chatui.activity.ChatMainActivity.3
            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
            }

            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                ChatMainActivity.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(IConversationListView iConversationListView) {
                for (IConversationView iConversationView : iConversationListView.getConversions()) {
                    if (iConversationView.getConversation() instanceof AllianceSystemConversation) {
                        ChatActivity.showActivity(this, iConversationView.getConversation());
                    }
                }
            }
        });
    }

    private void initFragments() {
        String battleTitle;
        if (isInPve()) {
            battleTitle = com.elex.ecg.chatui.language.LanguageManager.getLangKey(LanguageKey.KEY_ADA_WORLD);
        } else {
            battleTitle = this.mBattle ? BattleItem.getBattleTitle() : com.elex.ecg.chatui.language.LanguageManager.getLangKey("105300");
        }
        if (ChatServiceController.isBattleChatEnable()) {
            this.mAdapter.addFrag(ChatTabFragment.newInstance(1002), 1002, com.elex.ecg.chatui.language.LanguageManager.getLangKey(LanguageKey.KEY_BATTLE_CHAT));
            this.mAdapter.addFrag(ChatTabFragment.newInstance(1003), 1003, com.elex.ecg.chatui.language.LanguageManager.getLangKey(LanguageKey.KEY_BATTLE_CHAT_CAMP));
        } else {
            this.mAdapter.addFrag(ChatTabFragment.newInstance(1), 1, battleTitle);
            this.mAdapter.addFrag(ChatTabFragment.newInstance(2), 2, this.mWorldChpTeam ? WorldChpTeamItem.getWorldChpTeamTitle() : com.elex.ecg.chatui.language.LanguageManager.getLangKey(LanguageKey.KEY_ALLIANCE));
        }
        if (ChatServiceController.isSectForceEnable() && !ChatServiceController.isBattleChatEnable()) {
            this.mAdapter.addFrag(ChatTabFragment.newInstance(1001), 1001, com.elex.ecg.chatui.language.LanguageManager.getLangKey(LanguageKey.KEY_SECT_FORCE));
        }
        if (SwitchManager.isDisable(Constant.CHAT_SA_CAMP_CHANNEL_DONT_SHOW_TOGGLE) && !TextUtils.isEmpty(ChatServiceController.saCampId)) {
            this.mAdapter.addFrag(ChatTabFragment.newInstance(1000), 1000, com.elex.ecg.chatui.language.LanguageManager.getLangKey(LanguageKey.KEY_SA_CAMP_TEAM));
        } else {
            this.mAdapter.addFrag(CustomFragment.newInstance(), 999, com.elex.ecg.chatui.language.LanguageManager.getLangKey(LanguageKey.KEY_OTHER));
        }
        this.mAdapter.notifyDataSetChanged();
    }

    public void setTabTip(int i, int i2) {
        SDKLog.d(TAG, "setTabTip tab:" + i + ", count:" + i2);
        if (isInPve()) {
            Log.d(TAG, "user in pve mode,regardless of tab tip");
            return;
        }
        int battleCampChatTipByBattleType = 0;
        if (i == 1) {
            if (ConfigManager.getInstance().getChatSetting() != null) {
                battleCampChatTipByBattleType = ConfigManager.getInstance().getChatSetting().getCountryTabTip();
            }
        } else if (i == 2) {
            if (ConfigManager.getInstance().getChatSetting() != null) {
                battleCampChatTipByBattleType = ConfigManager.getInstance().getChatSetting().getAllianceTabTip();
            }
        } else if (i == 1000) {
            if (ConfigManager.getInstance().getChatSetting() != null) {
                battleCampChatTipByBattleType = ConfigManager.getInstance().getChatSetting().getSaCampTip();
            }
        } else if (i == 1001) {
            if (ConfigManager.getInstance().getChatSetting() != null) {
                battleCampChatTipByBattleType = ConfigManager.getInstance().getChatSetting().getSectForceTip();
            }
        } else if (i == 1002) {
            if (ConfigManager.getInstance().getChatSetting() != null) {
                battleCampChatTipByBattleType = ConfigManager.getInstance().getChatSetting().getBattleChatTipByBattleType(ChatServiceController.battleType);
            }
        } else if (i != 1003) {
            battleCampChatTipByBattleType = -1;
        } else if (ConfigManager.getInstance().getChatSetting() != null) {
            battleCampChatTipByBattleType = ConfigManager.getInstance().getChatSetting().getBattleCampChatTipByBattleType(ChatServiceController.battleType);
        }
        ChatMainStatePagerAdapter chatMainStatePagerAdapter = this.mAdapter;
        if (chatMainStatePagerAdapter != null) {
            chatMainStatePagerAdapter.updateTabLayout(i, battleCampChatTipByBattleType, i2);
        }
    }

    public boolean isSoftKeyBoardShow() {
        ChatMainStatePagerAdapter chatMainStatePagerAdapter = this.mAdapter;
        if (chatMainStatePagerAdapter != null) {
            return chatMainStatePagerAdapter.isSoftKeyBoardShow(this.mViewPager.getCurrentItem());
        }
        return false;
    }

    private void initDisposable() {
        clearDisposable();
        CompositeDisposable compositeDisposable = new CompositeDisposable();
        this.mDisposable = compositeDisposable;
        compositeDisposable.add(GroupManager.getInstance().getGroupSubject().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new Consumer() { // from class: com.elex.ecg.chatui.activity.ChatMainActivity$$ExternalSyntheticLambda3
            @Override // io.reactivex.functions.Consumer
            public final void accept(Object obj) {
                this.f$0.onHandleGroupAction((Map) obj);
            }
        }));
    }

    private void clearDisposable() {
        CompositeDisposable compositeDisposable = this.mDisposable;
        if (compositeDisposable == null || compositeDisposable.isDisposed()) {
            return;
        }
        this.mDisposable.dispose();
    }

    protected void initData(Bundle bundle) {
        if (bundle == null) {
            this.mCurrentTabConversationType = getIntent().getIntExtra(CURRENT_CONVERSATIONTYPE_TAB, 0);
            this.mBattle = getIntent().getBooleanExtra(BATTLE_ARGS, false);
            this.mWorldChpTeam = getIntent().getBooleanExtra(WORLD_CHP_TEAM_ARGS, false);
        } else {
            this.mCurrentTabConversationType = bundle.getInt(CURRENT_CONVERSATIONTYPE_TAB, 0);
            this.mBattle = bundle.getBoolean(BATTLE_ARGS, false);
            this.mWorldChpTeam = bundle.getBoolean(WORLD_CHP_TEAM_ARGS, false);
        }
        ChatServiceController.isInWorldChpTeam = this.mWorldChpTeam;
    }

    public boolean isBattleEnter() {
        return this.mBattle;
    }

    public boolean isWorldChpTeamEnter() {
        return this.mWorldChpTeam;
    }

    private void initActionbarView() {
        Actionbar actionbar = (Actionbar) findViewById(R.id.ecg_chatui_actionbar);
        this.mActionbar = actionbar;
        actionbar.setTitle(com.elex.ecg.chatui.language.LanguageManager.getLangKey("164322"));
        this.mActionbar.setAddEnable(false);
        this.mActionbar.setOnDeveloperClick(new DeveloperClick());
        this.mActionbar.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.activity.ChatMainActivity$$ExternalSyntheticLambda0
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m326xb591c866(view);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$initActionbarView$1$com-elex-ecg-chatui-activity-ChatMainActivity, reason: not valid java name */
    /* synthetic */ void m326xb591c866(View view) {
        if (view.getId() == R.id.ecg_chatui_actionbar_back) {
            onBack();
            return;
        }
        if (view.getId() == R.id.ecg_chatui_actionbar_add) {
            onAdd();
            return;
        }
        if (view.getId() == R.id.ecg_chatui_actionbar_close) {
            onClose();
            return;
        }
        if (view.getId() == R.id.ecg_chatui_actionbar_choice) {
            onChoice(this.mActionbar.isChoiceChecked());
        } else if (view.getId() == R.id.ecg_chatui_actionbar_country_notice) {
            onCountryNotice();
        } else if (view.getId() == R.id.ecg_chatui_actionbar_alliance_notice) {
            onAllianceNotice();
        }
    }

    private void initView() {
        ChatTabLayout chatTabLayout = (ChatTabLayout) findViewById(R.id.ecg_chatui_chat_tab_layout);
        this.mTabLayout = chatTabLayout;
        chatTabLayout.setPVE(isInPve());
        this.tabTitle = (TextView) findViewById(R.id.ecg_chatui_activity_chat_tab_title);
        CustomViewPager customViewPager = (CustomViewPager) findViewById(R.id.ecg_chatui_chat_view_pager);
        this.mViewPager = customViewPager;
        customViewPager.addOnPageChangeListener(new TabLayout.TabLayoutOnPageChangeListener(this.mTabLayout));
        this.mViewPager.addOnPageChangeListener(new ViewPager.OnPageChangeListener() { // from class: com.elex.ecg.chatui.activity.ChatMainActivity.4
            @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
            public void onPageScrollStateChanged(int i) {
            }

            @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
            public void onPageScrolled(int i, float f, int i2) {
            }

            @Override // androidx.viewpager.widget.ViewPager.OnPageChangeListener
            public void onPageSelected(int i) {
                SDKLog.d(ChatMainActivity.TAG, "onPageSelected position:" + i);
                ChatMainActivity chatMainActivity = ChatMainActivity.this;
                chatMainActivity.mCurrentTabConversationType = chatMainActivity.mAdapter.getConversationTypeByPosition(i);
                if (ChatServiceController.isEatChickenBattle()) {
                    ChatMainActivity.this.mAdapter.onPageSelected(ChatMainActivity.this.mAdapter.getPositionByConversationType(2));
                } else {
                    ChatMainActivity.this.mAdapter.onPageSelected(i);
                }
            }
        });
        this.mTabLayout.addOnTabSelectedListener(new TabLayout.OnTabSelectedListener() { // from class: com.elex.ecg.chatui.activity.ChatMainActivity.5
            @Override // com.google.android.material.tabs.TabLayout.BaseOnTabSelectedListener
            public void onTabReselected(TabLayout.Tab tab) {
            }

            @Override // com.google.android.material.tabs.TabLayout.BaseOnTabSelectedListener
            public void onTabUnselected(TabLayout.Tab tab) {
            }

            @Override // com.google.android.material.tabs.TabLayout.BaseOnTabSelectedListener
            public void onTabSelected(TabLayout.Tab tab) {
                if (!ChatMainActivity.isInPve() || tab.getPosition() == ChatMainActivity.this.mAdapter.getPositionByConversationType(1)) {
                    if (ChatServiceController.isEatChickenBattle()) {
                        ChatMainActivity.this.mCurrentTabConversationType = 2;
                        ChatMainActivity.this.mViewPager.setCurrentItem(ChatMainActivity.this.mAdapter.getPositionByConversationType(2));
                    } else {
                        ChatMainActivity chatMainActivity = ChatMainActivity.this;
                        chatMainActivity.mCurrentTabConversationType = chatMainActivity.mAdapter.getConversationTypeByPosition(tab.getPosition());
                        ChatMainActivity.this.mViewPager.setCurrentItem(tab.getPosition());
                    }
                }
            }
        });
    }

    private void initViewPager() {
        ChatMainStatePagerAdapter chatMainStatePagerAdapter = new ChatMainStatePagerAdapter(getSupportFragmentManager(), this, this.mViewPager, this.mTabLayout);
        this.mAdapter = chatMainStatePagerAdapter;
        this.mViewPager.setAdapter(chatMainStatePagerAdapter);
        initFragments();
        int tab = getTab(this.mCurrentTabConversationType);
        if (ChatServiceController.isEatChickenBattle()) {
            this.mViewPager.setCanScroll(false);
            this.mTabLayout.setVisibility(8);
            this.tabTitle.setVisibility(0);
            this.tabTitle.setText(com.elex.ecg.chatui.language.LanguageManager.getLangKey(LanguageKey.KEY_TEAM, ""));
        } else {
            this.mViewPager.setCanScroll(true);
            this.mTabLayout.setVisibility(0);
            this.tabTitle.setVisibility(8);
        }
        if (isInPve()) {
            this.mViewPager.setCanScroll(false);
        }
        updateTabTitle();
        this.mViewPager.setOffscreenPageLimit(this.mTabLayout.getTabCount());
        this.mViewPager.setCurrentItem(tab);
        if (isInPve()) {
            this.mViewPager.setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.ecg.chatui.activity.ChatMainActivity$$ExternalSyntheticLambda2
                @Override // android.view.View.OnTouchListener
                public final boolean onTouch(View view, MotionEvent motionEvent) {
                    return this.f$0.m327x27ac19e3(view, motionEvent);
                }
            });
        }
        this.mTabLayout.setTabSelect(this.mTabLayout.getTabAt(tab), true);
        initRedPackageView();
    }

    /* JADX INFO: renamed from: lambda$initViewPager$2$com-elex-ecg-chatui-activity-ChatMainActivity, reason: not valid java name */
    /* synthetic */ boolean m327x27ac19e3(View view, MotionEvent motionEvent) {
        int action = motionEvent.getAction();
        if (action != 0) {
            if (action != 2) {
                return false;
            }
            return Math.abs(motionEvent.getX() - this.downX) > Math.abs(motionEvent.getY() - this.downY);
        }
        this.downX = motionEvent.getX();
        this.downY = motionEvent.getY();
        return false;
    }

    private void initTWNoticeView() {
        final ChatSetting chatSetting = ConfigManager.getInstance().getChatSetting();
        TopNoticeView topNoticeView = (TopNoticeView) findViewById(R.id.ecg_chatui_top_notice);
        if (!chatSetting.isTopNoticeOpen()) {
            topNoticeView.setVisibility(8);
            return;
        }
        topNoticeView.setVisibility(0);
        topNoticeView.setTitle(com.elex.ecg.chatui.language.LanguageManager.getLangKey(chatSetting.getTopNoticeDialog()));
        topNoticeView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.activity.ChatMainActivity$$ExternalSyntheticLambda4
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                ElvaChatServiceHelper.showFAQ(chatSetting.getTopNoticeFaq());
            }
        });
    }

    private void initRedPackageView() {
        this.mRedPackageContainer = findViewById(R.id.ecg_chatui_chat_new_red_packag_container);
        this.mRedPackageTipView = (ImageView) findViewById(R.id.ecg_chatui_chat_new_red_package);
    }

    private void updateTabTitle() {
        this.mTabLayout.setTitle(this.mAdapter.getTitles());
    }

    public void showUnhandledRedPackageTip(boolean z, View.OnClickListener onClickListener) {
        SDKLog.d(TAG, "showUnhandledRedPackageTip visibility:" + z);
        try {
            this.mRedPackageContainer.setVisibility(z ? 0 : 8);
            this.mRedPackageContainer.setOnClickListener(onClickListener);
            Drawable drawable = this.mRedPackageTipView.getDrawable();
            if (z) {
                if (drawable instanceof AnimationDrawable) {
                    ((AnimationDrawable) drawable).start();
                }
            } else if (drawable instanceof AnimationDrawable) {
                ((AnimationDrawable) drawable).stop();
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "showUnhandledRedPackageTip err:", e);
        }
    }

    public void setCreateGroupEnable(boolean z) {
        Actionbar actionbar = this.mActionbar;
        if (actionbar != null) {
            actionbar.setChoiceEnable(z);
        }
    }

    public void setCountryNoticeEnable(boolean z) {
        Actionbar actionbar = this.mActionbar;
        if (actionbar != null) {
            actionbar.setCountryNoticeEnable(z);
        }
    }

    public void setAllianceNoticeEnable(boolean z) {
        Actionbar actionbar = this.mActionbar;
        if (actionbar != null) {
            actionbar.setAllianceNoticeEnable(z);
        }
    }

    public void onGroupMemberChoice(List<String> list) {
        try {
            SDKLog.d(TAG, "onGroupMemberChoice members:" + list.size());
            GroupManager.getInstance().createGroup(list, 3);
        } catch (Exception e) {
            SDKLog.e(TAG, "onGroupMemberChoice err:", e);
        }
    }

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    public void onActivityResult(int i, int i2, Intent intent) {
        super.onActivityResult(i, i2, intent);
        if (i == 10000 && i2 == -1) {
            onMemberChoiceResult(intent.getStringArrayListExtra(FriedChoiceActivity.EXTRA_RESULT));
        }
    }

    public void startGroupMemberChoice() {
        FriedChoiceActivity.showActivityForResult(this, 10000);
    }

    private void onMemberChoiceResult(List<String> list) {
        SDKLog.d(TAG, "onMemberChoiceResult members:" + list.size());
        GroupManager.getInstance().createGroup(list, 1);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onHandleGroupAction(Map<String, String> map) {
        if (map != null) {
            try {
                if (map.isEmpty()) {
                    return;
                }
                String str = map.get(GroupManager.GROUP_ARG_ID);
                String str2 = map.get(GroupManager.ACTION_NAME);
                if (!TextUtils.isEmpty(str) && GroupManager.ACTION_GROUP_CREATE.equals(str2)) {
                    String str3 = map.get(GroupManager.GROUP_ARG_CREATOR);
                    if (GroupManager.getInstance().isCurrentCreator(str3)) {
                        SDKLog.d(TAG, "onHandleGroupAction groupId:" + str + ", action:" + str2 + ", creator:" + str3);
                        String str4 = map.get(GroupManager.GROUP_ARG_TYPE);
                        if (str4 != null && !TextUtils.isEmpty(str4)) {
                            ChatActivity.showActivity(this, str, Integer.parseInt(str4));
                            return;
                        }
                        SDKLog.d(TAG, "before showActivity ,check type result type is null/empty");
                    }
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "onHandleGroupAction", e);
            }
        }
    }

    private void onAdd() {
        startGroupMemberChoice();
    }

    public void enterBattle() {
        String battleTitle;
        this.mBattle = !this.mBattle;
        if (isInPve()) {
            battleTitle = com.elex.ecg.chatui.language.LanguageManager.getLangKey(LanguageKey.KEY_ADA_WORLD);
        } else {
            battleTitle = this.mBattle ? BattleItem.getBattleTitle() : com.elex.ecg.chatui.language.LanguageManager.getLangKey("105300");
        }
        ChatMainStatePagerAdapter chatMainStatePagerAdapter = this.mAdapter;
        if (chatMainStatePagerAdapter != null) {
            chatMainStatePagerAdapter.updateTitle(1, battleTitle);
        }
        updateTabTitle();
    }

    public void enterWorldChpTeam() {
        ChatMainStatePagerAdapter chatMainStatePagerAdapter = this.mAdapter;
        if (chatMainStatePagerAdapter != null) {
            chatMainStatePagerAdapter.updateTitle(2, this.mWorldChpTeam ? WorldChpTeamItem.getWorldChpTeamTitle() : com.elex.ecg.chatui.language.LanguageManager.getLangKey(LanguageKey.KEY_ALLIANCE));
        }
        updateTabTitle();
    }

    private int getTab(int i) {
        ChatMainStatePagerAdapter chatMainStatePagerAdapter = this.mAdapter;
        if (chatMainStatePagerAdapter == null) {
            return -1;
        }
        if (i == 2 || i == 10) {
            i = 2;
        }
        return chatMainStatePagerAdapter.getPositionByConversationType(i);
    }

    public static boolean checkActivity(Activity activity) {
        if (activity == null || activity.isFinishing()) {
            return false;
        }
        return activity instanceof ChatMainActivity;
    }

    public static void showActivity(Context context, int i) {
        SDKLog.d(TAG, "showActivity conversationType:" + i);
        showActivity(context, i, i == 8, ConversationManager.getInstance().hasWorldChpTeamConversation() || i == 10);
    }

    public static void showActivity(Context context, int i, boolean z, boolean z2) {
        try {
            SDKLog.d(TAG, "showActivity chatTab:" + i + ", battle:" + z + ", worldChpTeam:" + z2);
            if (isInPve()) {
                Log.d(TAG, "user is in pve mode,only Country available");
                i = 1;
            }
            if (!(context instanceof Activity)) {
                SDKLog.d(TAG, "showActivity not support.");
                return;
            }
            Activity activity = (Activity) context;
            Intent intent = new Intent(activity, (Class<?>) ChatMainActivity.class);
            intent.putExtra(CURRENT_CONVERSATIONTYPE_TAB, i);
            intent.putExtra(BATTLE_ARGS, z);
            intent.putExtra(WORLD_CHP_TEAM_ARGS, z2);
            intent.addFlags(131072);
            intent.addFlags(67108864);
            activity.startActivity(intent);
            activity.overridePendingTransition(com.elex.chatservice.R.anim.in_from_right, com.elex.chatservice.R.anim.out_to_left);
        } catch (Exception e) {
            SDKLog.e(TAG, "showActivity", e);
        }
    }

    @Override // pub.devrel.easypermissions.EasyPermissions.PermissionCallbacks
    public void onPermissionsGranted(int i, List<String> list) {
        SDKLog.d(TAG, "onPermissionsGranted requestCode: " + i + ", perms:" + Arrays.toString(list.toArray()));
    }

    @Override // pub.devrel.easypermissions.EasyPermissions.PermissionCallbacks
    public void onPermissionsDenied(int i, List<String> list) {
        String langKey;
        SDKLog.d(TAG, "onPermissionsDenied requestCode: " + i + ", perms:" + Arrays.toString(list.toArray()));
        if (i == 10001) {
            langKey = com.elex.ecg.chatui.language.LanguageManager.getLangKey(LanguageKey.KEY_VOICE_PERMISSION_TIP);
        } else if (i != 10002) {
            langKey = "";
        } else {
            langKey = com.elex.ecg.chatui.language.LanguageManager.getLangKey(LanguageKeys.PERMISSION_MANUAL_WRITE_SD_CARD);
        }
        if (EasyPermissions.somePermissionPermanentlyDenied(this, list)) {
            new AppSettingsDialog.Builder(this).setTitle(com.elex.ecg.chatui.language.LanguageManager.getLangKey(LanguageKeys.REQUEST_PERMISSION)).setRationale(langKey).setPositiveButton(com.elex.ecg.chatui.language.LanguageManager.getLangKey(LanguageKeys.BTN_OPEN_LOCATION)).build().show();
        }
    }

    @Override // com.elex.ecg.chatui.activity.BaseFragmentActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    public void onRequestPermissionsResult(int i, String[] strArr, int[] iArr) {
        SDKLog.d(TAG, "onRequestPermissionsResult requestCode: " + i + ", \npermissions: " + Arrays.toString(strArr) + ", \ngrantResults: " + Arrays.toString(iArr));
        super.onRequestPermissionsResult(i, strArr, iArr);
        EasyPermissions.onRequestPermissionsResult(i, strArr, iArr, this);
    }

    private void showNoticeDialog() {
        ViewGroup viewGroup = (ViewGroup) LayoutInflater.from(this).inflate(R.layout.ecg_cahtui_law_notice_dialog, (ViewGroup) null);
        ((TextView) viewGroup.findViewById(R.id.ecg_chatui_notice_dialog_content)).setText(R.string.chat_notice_follow_law);
        final CheckBox checkBox = (CheckBox) viewGroup.findViewById(R.id.ecg_chatui_notice_dialog_not_show_checkbox);
        checkBox.setText(R.string.chat_notice_not_show_for_a_month);
        new AlertDialog.Builder(this).setCancelable(false).setView(viewGroup).setNegativeButton("OK", new DialogInterface.OnClickListener() { // from class: com.elex.ecg.chatui.activity.ChatMainActivity$$ExternalSyntheticLambda5
            @Override // android.content.DialogInterface.OnClickListener
            public final void onClick(DialogInterface dialogInterface, int i) {
                this.f$0.m329x54b2deae(checkBox, dialogInterface, i);
            }
        }).create().show();
    }

    /* JADX INFO: renamed from: lambda$showNoticeDialog$4$com-elex-ecg-chatui-activity-ChatMainActivity, reason: not valid java name */
    /* synthetic */ void m329x54b2deae(CheckBox checkBox, DialogInterface dialogInterface, int i) {
        if (checkBox.isChecked()) {
            getApplication().getSharedPreferences("ChatLimitNotice", 0).edit().putLong("nextTimeToshowNotice", System.currentTimeMillis() + TimeUtil.MONTH).apply();
            getApplication().getSharedPreferences("ChatLimitNotice", 0).edit().putBoolean("ifNeedShowNotice", false).apply();
        }
        dialogInterface.dismiss();
    }

    public static boolean isInPve() {
        return SwitchManager.isEnable(Constant.ECG_CHAT_PVE_SUPPORT_SWITCH) && UserManager.getInstance().getCurrentUser() != null && UserManager.getInstance().getCurrentUser().isPVE;
    }
}
