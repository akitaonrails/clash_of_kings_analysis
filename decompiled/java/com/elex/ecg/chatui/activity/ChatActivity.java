package com.elex.ecg.chatui.activity;

import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;
import androidx.recyclerview.widget.DefaultItemAnimator;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import androidx.swiperefreshlayout.widget.SwipeRefreshLayout;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.elex.chatservice.chatui.ChatUIManager;
import com.elex.chatservice.chatui.helper.MessageLimitHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.dot.RedPackageDot;
import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.chatservice.model.InputAtContent;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.translate.TranslateHelper;
import com.elex.chatservice.translate.TranslateManager;
import com.elex.ecg.chatui.adapter.ChatAdapter;
import com.elex.ecg.chatui.data.model.ConversationType;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.helper.AutoTranslateHelper;
import com.elex.ecg.chatui.helper.ChatUIHelper;
import com.elex.ecg.chatui.helper.GameAction;
import com.elex.ecg.chatui.helper.HornMessageHelper;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.manager.ChatActivityManager;
import com.elex.ecg.chatui.manager.ChatListUIManager;
import com.elex.ecg.chatui.manager.ConversationManager;
import com.elex.ecg.chatui.manager.GroupManager;
import com.elex.ecg.chatui.utils.ScaleUtil;
import com.elex.ecg.chatui.view.scroll.ChatScrollManager;
import com.elex.ecg.chatui.viewmodel.IConversationView;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import com.elex.ecg.chatui.voice.VoicePlayer;
import com.elex.ecg.chatui.widget.CrossGroupView;
import com.elex.ecg.chatui.widget.InputAtTextView;
import com.elex.ecg.chatui.widget.InputView;
import com.elex.ecg.chatui.widget.ScrollView;
import io.reactivex.SingleObserver;
import io.reactivex.android.schedulers.AndroidSchedulers;
import io.reactivex.disposables.Disposable;
import io.reactivex.functions.Consumer;
import io.reactivex.schedulers.Schedulers;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import skin.support.annotation.Skinable;

/* JADX INFO: loaded from: classes3.dex */
@Skinable
public class ChatActivity extends BaseActivity {
    private static final int FETCH_POSITION = 2;
    public static final String FLAG_FINISH = "flag_finish";
    public static final String FLAG_FROM = "flg_from";
    public static final String FLAG_GAME = "flag_game";
    public static final String ID = "conversation_id";
    public static final int REQUEST_CODE_CHAT_INFO = 10000;
    private static final int REQUEST_CODE_GROUP_INFO = 10001;
    private static final String TAG = "ChatActivity";
    public static final String TYPE = "conversation_type";
    private ChatAdapter mAdapter;
    private IConversationView mConversation;
    private String mConversationId;
    private int mConversationType;
    private CrossGroupView mCrossGroupView;
    private int mFlagFrom;
    private boolean mFlagGame;
    private InputView mInputView;
    private LinearLayoutManager mManager;
    private RecyclerView mRecyclerView;
    private ChatScrollManager mScrollManager = new ChatScrollManager();
    private boolean mScrollToUnreadMessaging;
    private ScrollView mScrollView;
    private SwipeRefreshLayout mSwipeLayout;
    private int mUnreadCount;
    private TextView mUnreadIndicateView;
    private boolean mUserScroll;
    private int mUserScrollPosition;

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initData(Bundle bundle) {
        SDKLog.d(TAG, "initData");
        if (bundle == null) {
            this.mConversationId = getIntent().getStringExtra("conversation_id");
            this.mConversationType = getIntent().getIntExtra("conversation_type", 0);
            this.mFlagGame = getIntent().getBooleanExtra(FLAG_GAME, false);
            this.mFlagFrom = getIntent().getIntExtra(FLAG_FROM, 0);
        } else {
            this.mConversationId = bundle.getString("conversation_id");
            this.mConversationType = bundle.getInt("conversation_type", 0);
            this.mFlagGame = bundle.getBoolean(FLAG_GAME, false);
            this.mFlagFrom = bundle.getInt(FLAG_FROM, 0);
        }
        checkConversation();
        if (SwitchManager.isEnable(Constant.CHAT_UI_SCROLL_OP)) {
            this.mScrollManager.addListener(new ChatScrollManager.ScrollListener() { // from class: com.elex.ecg.chatui.activity.ChatActivity.1
                @Override // com.elex.ecg.chatui.view.scroll.ChatScrollManager.ScrollListener
                public void onScrolledToNew() {
                }

                @Override // com.elex.ecg.chatui.view.scroll.ChatScrollManager.ScrollListener
                public void onScrolledToRedPackage() {
                }

                @Override // com.elex.ecg.chatui.view.scroll.ChatScrollManager.ScrollListener
                public void onScrolledToUnread() {
                    ChatActivity.this.markAsRead();
                }
            });
        }
        int i = this.mConversationType;
        if (i == 0 || i == 1 || i == 2 || i == 8) {
            MaskWordManager.showDialog(this);
        }
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void createView() {
        setContentView(R.layout.ecg_chatui_activity_chat);
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initActionbarView() {
        super.initActionbarView();
        this.mActionbar.setDetailEnable(!isDetailDisable());
        this.mActionbar.setChoiceEnable(isChoiceEnable());
    }

    private boolean isDetailDisable() {
        int i = this.mConversationType;
        return i == 0 || i == 1 || i == 8 || i == 10 || !ChatUIManager.isGroupEnable();
    }

    private boolean isChoiceEnable() {
        return ChatUIManager.isCreateGroupEnable(ConversationType.toChannelType(this.mConversationType));
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initView() {
        initScrollView();
        initSwipeRefreshView();
        initUnReadView();
        initRecyclerView();
        initCrossGroupView();
        initInputView();
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initData() {
        SDKLog.d(TAG, "initData");
        this.mDisposable.add(ConversationManager.getInstance().getChatSubject().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new Consumer<String>() { // from class: com.elex.ecg.chatui.activity.ChatActivity.2
            @Override // io.reactivex.functions.Consumer
            public void accept(String str) {
                SDKLog.d(ChatActivity.TAG, "accept chat conversationId:" + str);
                if (!TextUtils.isEmpty(str) && str.equals(ChatActivity.this.mConversationId)) {
                    ChatActivity.this.queryData(true);
                }
            }
        }));
        this.mDisposable.add(ConversationManager.getInstance().getScrollSubject().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new Consumer() { // from class: com.elex.ecg.chatui.activity.ChatActivity.3
            @Override // io.reactivex.functions.Consumer
            public void accept(Object obj) throws Exception {
                SDKLog.d(ChatActivity.TAG, "accept scroll");
                ChatActivity.this.updateScrollView(obj);
            }
        }));
        this.mDisposable.add(TranslateManager.getInstance().getTranslateSubject().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new Consumer<String>() { // from class: com.elex.ecg.chatui.activity.ChatActivity.4
            @Override // io.reactivex.functions.Consumer
            public void accept(String str) {
                SDKLog.d(ChatActivity.TAG, "translate accept");
                ChatActivity.this.updateTranslate();
            }
        }));
        this.mDisposable.add(GroupManager.getInstance().getGroupSubject().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new Consumer<Map<String, String>>() { // from class: com.elex.ecg.chatui.activity.ChatActivity.5
            @Override // io.reactivex.functions.Consumer
            public void accept(Map<String, String> map) {
                ChatActivity.this.onHandleGroupAction(map);
            }
        }));
        ConversationManager.getInstance().enterConversation(this.mConversationId, this.mConversationType);
        queryData(false);
    }

    @Override // android.app.Activity
    protected void onSaveInstanceState(Bundle bundle) {
        super.onSaveInstanceState(bundle);
        bundle.putString("conversation_id", this.mConversationId);
        bundle.putInt("conversation_type", this.mConversationType);
        bundle.putInt(FLAG_FROM, this.mFlagFrom);
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity, android.app.Activity
    protected void onResume() {
        super.onResume();
        TranslateHelper.setInChat(true);
        GameAction.setCurrentConversationToGame(this.mConversationId, this.mConversationType, this.mFlagFrom);
        if (!SwitchManager.isEnable(Constant.CHAT_UNREAD_CLICK)) {
            markAsRead();
        }
        IConversationView iConversationView = this.mConversation;
        if (iConversationView != null) {
            updateInputView(iConversationView);
        }
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity, android.app.Activity
    protected void onPause() {
        super.onPause();
        TranslateHelper.setInChat(false);
        VoicePlayer.getInstance().onPause();
        markAsRead();
        saveDraft();
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity, android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
        ScrollView scrollView = this.mScrollView;
        if (scrollView != null) {
            scrollView.onDestroy();
        }
        ChatAdapter chatAdapter = this.mAdapter;
        if (chatAdapter != null) {
            chatAdapter.onDestroy();
        }
    }

    @Override // android.app.Activity
    public void onBackPressed() {
        onBack();
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity, android.app.Activity
    public void finish() {
        super.finish();
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void onBack() {
        ChatActivityManager.onChatActivityBack(this, this.mConversationType, this.mConversationId, this.mFlagFrom, this.mFlagGame);
        ChatListUIManager.getInstance().clear(this.mConversationType, this.mConversationId);
        super.onBack();
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void onClose() {
        if (!ChatListUIManager.isCreateSenesGroup(this.mConversationType, this.mConversationId)) {
            ChatListUIManager.getInstance().clearAll();
        }
        super.onClose();
    }

    @Override // android.app.Activity
    protected void onActivityResult(int i, int i2, Intent intent) {
        super.onActivityResult(i, i2, intent);
        if (10001 == i && -1 == i2 && intent != null && intent.getBooleanExtra(FLAG_FINISH, false)) {
            finish();
        }
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void onDetail() {
        int i = this.mConversationType;
        if (i == 3) {
            ChatInfoActivity.showActivity(this, this.mConversationId, i);
        } else {
            GroupChatInfoActivity.showActivityForResult(this, this.mConversationId, i, 10001);
        }
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void onChoice(boolean z) {
        super.onChoice(z);
        SDKLog.d(TAG, "onChoice:" + z);
        ChatAdapter chatAdapter = this.mAdapter;
        if (chatAdapter != null) {
            if (!z) {
                onGroupMemberChoice(chatAdapter.getChoiceList());
            }
            this.mAdapter.setChoiceMode(z);
        }
    }

    private void checkConversation() {
        if (TextUtils.isEmpty(this.mConversationId)) {
            finish();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void markAsRead() {
        IConversationView iConversationView = this.mConversation;
        if (iConversationView != null) {
            iConversationView.markAsRead();
        }
        if (SwitchManager.isEnable(Constant.CHAT_UNREAD_CLICK)) {
            updateUnreadCount(0);
            this.mScrollToUnreadMessaging = false;
            this.mUserScrollPosition = -1;
        }
    }

    private void saveDraft() {
        if (this.mConversation == null) {
            return;
        }
        this.mConversation.saveDraft(this.mInputView.getText(), ChatUIHelper.getAtList(this.mInputView.getAtList()));
    }

    private void initScrollView() {
        ScrollView scrollView = (ScrollView) findViewById(R.id.ecg_chatui_scroll_layout);
        this.mScrollView = scrollView;
        scrollView.init(this.mConversationType);
    }

    private void initSwipeRefreshView() {
        SwipeRefreshLayout swipeRefreshLayout = (SwipeRefreshLayout) findViewById(R.id.ecg_chatui_chat_swipe_layout);
        this.mSwipeLayout = swipeRefreshLayout;
        swipeRefreshLayout.setOnRefreshListener(new SwipeRefreshLayout.OnRefreshListener() { // from class: com.elex.ecg.chatui.activity.ChatActivity.6
            @Override // androidx.swiperefreshlayout.widget.SwipeRefreshLayout.OnRefreshListener
            public void onRefresh() {
                SDKLog.d(ChatActivity.TAG, "onRefresh");
                ChatActivity.this.queryMore();
            }
        });
    }

    private void initUnReadView() {
        this.mUnreadIndicateView = (TextView) findViewById(R.id.ecg_chatui_chat_unread_indicate);
        if (SwitchManager.isEnable(Constant.CHAT_UNREAD_CLICK)) {
            this.mUnreadIndicateView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.activity.ChatActivity.7
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    if (!SwitchManager.isEnable(Constant.CHAT_UI_SCROLL_OP)) {
                        ChatActivity.this.scrollToUnreadMessage();
                    } else {
                        if (ChatActivity.this.mScrollManager.scrollToUnreadMessage(ChatActivity.this.mConversation.getConversation(), ChatActivity.this.mRecyclerView, true)) {
                            return;
                        }
                        ChatActivity.this.queryMore();
                    }
                }
            });
        }
    }

    private void initRecyclerView() {
        RecyclerView recyclerView = (RecyclerView) findViewById(R.id.ecg_chatui_chat_list);
        this.mRecyclerView = recyclerView;
        recyclerView.setHasFixedSize(true);
        LinearLayoutManager linearLayoutManager = new LinearLayoutManager(this);
        this.mManager = linearLayoutManager;
        this.mRecyclerView.setLayoutManager(linearLayoutManager);
        this.mAdapter = new ChatAdapter(this);
        View viewInflate = LayoutInflater.from(this).inflate(R.layout.ecg_chatui_empty_tip, (ViewGroup) null);
        this.mAdapter.setEmptyView(viewInflate);
        ((TextView) viewInflate.findViewById(R.id.empty_tip)).setText(LanguageManager.getLangByKey(LanguageKeys.MESSAGE_LIST_EMPTY));
        this.mRecyclerView.setAdapter(this.mAdapter);
        this.mRecyclerView.setItemAnimator(new DefaultItemAnimator());
        final int statusBarHeight = ScaleUtil.getStatusBarHeight(this);
        this.mRecyclerView.addOnLayoutChangeListener(new View.OnLayoutChangeListener() { // from class: com.elex.ecg.chatui.activity.ChatActivity.8
            @Override // android.view.View.OnLayoutChangeListener
            public void onLayoutChange(View view, int i, int i2, int i3, int i4, int i5, int i6, int i7, int i8) {
                int i9 = i8 - i4;
                int i10 = statusBarHeight;
                if (i9 > i10) {
                    ChatActivity.this.mRecyclerView.post(new Runnable() { // from class: com.elex.ecg.chatui.activity.ChatActivity.8.1
                        @Override // java.lang.Runnable
                        public void run() {
                            if (ChatActivity.this.mAdapter.getItemCount() > 0) {
                                ChatActivity.this.mRecyclerView.scrollToPosition(ChatActivity.this.mAdapter.getItemCount() - 1);
                            }
                        }
                    });
                } else if (i9 == i10) {
                    ChatActivity.this.mRecyclerView.scrollBy(0, i9);
                }
            }
        });
        if (SwitchManager.isEnable(Constant.CHAT_UNREAD_CLICK)) {
            this.mRecyclerView.addOnScrollListener(new RecyclerView.OnScrollListener() { // from class: com.elex.ecg.chatui.activity.ChatActivity.9
                @Override // androidx.recyclerview.widget.RecyclerView.OnScrollListener
                public void onScrollStateChanged(RecyclerView recyclerView2, int i) {
                    SDKLog.d(ChatActivity.TAG, "onScrollStateChanged newState:" + i);
                    super.onScrollStateChanged(recyclerView2, i);
                    if (SwitchManager.isEnable(Constant.CHAT_UI_SCROLL_OP)) {
                        ChatActivity.this.mScrollManager.onScrollStateChanged(recyclerView2, i);
                    } else if (1 == i) {
                        ChatActivity.this.mUserScroll = true;
                        ChatActivity chatActivity = ChatActivity.this;
                        chatActivity.mUserScrollPosition = chatActivity.mManager.findFirstVisibleItemPosition();
                    } else if (i == 0) {
                        ChatActivity.this.mUserScroll = false;
                        ChatActivity.this.mUserScrollPosition = -1;
                    }
                    if (i == 0) {
                        AutoTranslateHelper.translate(ChatActivity.this.mConversationType, ChatActivity.this.mConversation, ChatActivity.this.mRecyclerView, ChatActivity.this.mAdapter);
                    }
                }

                @Override // androidx.recyclerview.widget.RecyclerView.OnScrollListener
                public void onScrolled(RecyclerView recyclerView2, int i, int i2) {
                    super.onScrolled(recyclerView2, i, i2);
                    ChatListUIManager.getInstance().saveChatPosition(ChatActivity.this.mConversation, recyclerView2);
                    if (SwitchManager.isEnable(Constant.CHAT_UI_SCROLL_OP)) {
                        ChatActivity.this.mScrollManager.onScrolled(recyclerView2, i, i2);
                    } else if (ChatActivity.this.mUserScroll) {
                        ChatActivity.this.onScrollToUnreadMessage();
                    }
                }
            });
        }
        this.mAdapter.setUpFetchListener(new BaseQuickAdapter.UpFetchListener() { // from class: com.elex.ecg.chatui.activity.ChatActivity.10
            @Override // com.chad.library.adapter.base.BaseQuickAdapter.UpFetchListener
            public void onUpFetch() {
                ChatActivity.this.startUpFetch();
            }
        });
        this.mAdapter.setOnItemClickListener(new BaseQuickAdapter.OnItemClickListener() { // from class: com.elex.ecg.chatui.activity.ChatActivity.11
            @Override // com.chad.library.adapter.base.BaseQuickAdapter.OnItemClickListener
            public void onItemClick(BaseQuickAdapter baseQuickAdapter, View view, int i) {
                SDKLog.d(ChatActivity.TAG, "onItemClick position:" + i);
                ChatActivity.this.mAdapter.setItemChecked(i, ChatActivity.this.mAdapter.isItemChecked(i) ^ true);
            }
        });
    }

    private void initCrossGroupView() {
        CrossGroupView crossGroupView = (CrossGroupView) findViewById(R.id.ecg_chatui_cross_group_title);
        this.mCrossGroupView = crossGroupView;
        if (this.mConversationType == 7) {
            crossGroupView.setVisibility(0);
        } else {
            crossGroupView.setVisibility(8);
        }
    }

    private void initInputView() {
        InputView inputView = (InputView) findViewById(R.id.ect_chatui_chat_inputview);
        this.mInputView = inputView;
        inputView.setVisibility(this.mConversationType == 0 ? 8 : 0);
        this.mInputView.setListener(new InputView.Listener() { // from class: com.elex.ecg.chatui.activity.ChatActivity.12
            @Override // com.elex.ecg.chatui.widget.InputView.Listener
            public void sendEmoj(Emoji emoji) {
                ChatActivity.this.sendEmoji(emoji);
            }

            @Override // com.elex.ecg.chatui.widget.InputView.Listener
            public void sendRedPackage() {
                RedPackageDot.clickRedPackage();
                ChatActivity chatActivity = ChatActivity.this;
                RedPackageInfoActivity.showActivity(chatActivity, chatActivity.mConversationId, ChatActivity.this.mConversationType);
            }

            @Override // com.elex.ecg.chatui.widget.InputView.Listener
            public boolean sendMessage(String str, boolean z) {
                if (ChatActivity.this.mConversation == null) {
                    return false;
                }
                if (MessageLimitHelper.isLimit(str, String.valueOf(ConversationType.toChannelType(ChatActivity.this.mConversationType)))) {
                    MessageLimitHelper.showLimitTip(ChatActivity.this);
                    return false;
                }
                if (z) {
                    ChatActivity.this.sendHornMessage(str);
                    return true;
                }
                ChatActivity.this.sendMessage(str);
                return true;
            }

            @Override // com.elex.ecg.chatui.widget.InputView.Listener
            public boolean sendAtMessage(String str, InputAtTextView.EntryList entryList, boolean z) {
                if (ChatActivity.this.mConversation == null) {
                    return false;
                }
                if (MessageLimitHelper.isLimit(str, String.valueOf(ConversationType.toChannelType(ChatActivity.this.mConversationType)))) {
                    MessageLimitHelper.showLimitTip(ChatActivity.this);
                    return false;
                }
                List<InputAtContent> atList = ChatUIHelper.getAtList(entryList);
                if (z) {
                    ChatActivity.this.sendHornMessage(str, atList);
                    return true;
                }
                ChatActivity.this.sendMessage(str, atList);
                return true;
            }

            @Override // com.elex.ecg.chatui.widget.InputView.Listener
            public void sendVoiceMessage(String str, int i) {
                ChatActivity.this.sendVoiceMessage(str, i);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateConversation(IConversationView iConversationView, boolean z) {
        SDKLog.d(TAG, "updateConversation:" + iConversationView);
        if (iConversationView == this.mConversation) {
            return;
        }
        ChatListUIManager.getInstance().saveChatPosition(this.mConversation, this.mRecyclerView);
        this.mConversation = iConversationView;
        updateTitle(iConversationView);
        updateRecyclerView(iConversationView);
        ChatListUIManager.getInstance().restoreChatPosition(this.mConversation, this.mRecyclerView);
        if (SwitchManager.isEnable(Constant.CHAT_UI_SCROLL_OP)) {
            this.mScrollManager.update(iConversationView.getConversation(), z);
        }
        if (z) {
            return;
        }
        updateUnreadCount(iConversationView.getUnreadCount());
        updateScrollView(iConversationView);
        updateCrossGroup(iConversationView);
        updateInputView(iConversationView);
    }

    private void updateScrollView(IConversationView iConversationView) {
        this.mScrollView.init(this.mConversationType);
    }

    private void updateTitle(IConversationView iConversationView) {
        if (iConversationView != null) {
            this.mActionbar.setTitle(iConversationView.getTitle());
        } else {
            this.mActionbar.setTitle((CharSequence) null);
        }
    }

    private void updateCrossGroup(IConversationView iConversationView) {
        if (iConversationView == null || this.mConversationType != 7) {
            this.mCrossGroupView.setVisibility(8);
        } else {
            this.mCrossGroupView.setConversation(iConversationView);
            this.mCrossGroupView.setVisibility(0);
        }
    }

    private void updateUnreadCount(int i) {
        this.mUnreadCount = i;
        if (SwitchManager.isDisable(Constant.CHAT_UNREAD_CLICK)) {
            return;
        }
        this.mUnreadIndicateView.setText(LanguageManager.getLangByKey(LanguageKeys.NEW_MESSAGE_ALERT, this.mUnreadCount + ""));
        this.mUnreadIndicateView.setVisibility(this.mUnreadCount >= 10 ? 0 : 8);
    }

    private void updateRecyclerView(IConversationView iConversationView) {
        List<IMessageView> messages = iConversationView.getMessages();
        StringBuilder sb = new StringBuilder("size:");
        sb.append(messages == null ? 0 : messages.size());
        sb.append(", hasMoreData");
        sb.append(iConversationView == null ? false : iConversationView.hasMoreData());
        SDKLog.d(TAG, sb.toString());
        ArrayList arrayList = new ArrayList();
        for (IMessageView iMessageView : messages) {
            if (iMessageView != null && iMessageView.getMessage() != null && iMessageView.getMessage().getSender() != null) {
                UserInfo user = UserManager.getInstance().getUser(iMessageView.getMessage().getSender().getFriendId());
                if (user == null || !user.isAccountDestroy()) {
                }
            }
            arrayList.add(iMessageView);
        }
        this.mAdapter.setNewData(arrayList);
        this.mSwipeLayout.setEnabled(iConversationView.hasMoreData());
        this.mSwipeLayout.setRefreshing(false);
        this.mAdapter.setUpFetchEnable(iConversationView.hasMoreData());
        this.mAdapter.setStartUpFetchPosition(2);
        RecyclerView recyclerView = this.mRecyclerView;
        if (recyclerView != null) {
            recyclerView.postDelayed(new Runnable() { // from class: com.elex.ecg.chatui.activity.ChatActivity.13
                @Override // java.lang.Runnable
                public void run() {
                    if (ChatActivity.this.mAdapter != null) {
                        ChatActivity.this.mAdapter.setUpFetching(false);
                    }
                }
            }, 500L);
        } else {
            this.mAdapter.setUpFetching(false);
        }
    }

    private void updateInputView(IConversationView iConversationView) {
        this.mInputView.setEnable(iConversationView.isVoiceEnable(), iConversationView.isHornEnable(), iConversationView.isRedPackageEnable(), true);
        this.mInputView.setInputEnable(iConversationView.isSendEnable());
        this.mInputView.setInputHint(iConversationView.getSendHint());
        this.mInputView.setData(iConversationView.getAtList());
        if (iConversationView.hasDraft()) {
            if (iConversationView.getDraft() != null) {
                this.mInputView.setInputText(iConversationView.getDraft());
            } else {
                this.mInputView.setInputText("");
            }
            List<InputAtTextView.Entry> atList = ChatUIHelper.getAtList(iConversationView.getDraftAtList());
            if (atList == null || atList.isEmpty()) {
                return;
            }
            this.mInputView.setInputAtList(atList);
            return;
        }
        this.mInputView.setInputText("");
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void queryData(final boolean z) {
        SDKLog.d(TAG, "queryData");
        ConversationManager.getInstance().querySingleConversation(this.mConversationId, this.mConversationType).subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new SingleObserver<IConversationView>() { // from class: com.elex.ecg.chatui.activity.ChatActivity.14
            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                SDKLog.d(ChatActivity.TAG, "queryData onSubscribe");
                ChatActivity.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(IConversationView iConversationView) {
                SDKLog.d(ChatActivity.TAG, "queryData onSuccess");
                ChatActivity.this.updateConversation(iConversationView, z);
                if (SwitchManager.isEnable(Constant.CHAT_UNREAD_CLICK)) {
                    if (!SwitchManager.isEnable(Constant.CHAT_UI_SCROLL_OP)) {
                        if (ChatActivity.this.mScrollToUnreadMessaging) {
                            ChatActivity.this.scrollToUnreadMessage();
                        }
                    } else {
                        ChatActivity.this.mScrollManager.scrollToUnreadMessage(ChatActivity.this.mConversation.getConversation(), ChatActivity.this.mRecyclerView, false);
                    }
                }
                if (z) {
                    return;
                }
                AutoTranslateHelper.translate(ChatActivity.this.mConversationType, ChatActivity.this.mConversation, ChatActivity.this.mRecyclerView, ChatActivity.this.mAdapter);
            }

            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
                SDKLog.e(ChatActivity.TAG, "queryData onError:", th);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void startUpFetch() {
        SDKLog.d(TAG, "startUpFetch");
        this.mSwipeLayout.setRefreshing(true);
        this.mAdapter.setUpFetching(true);
        queryMore();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void queryMore() {
        SDKLog.d(TAG, "queryMore");
        ConversationManager.getInstance().querySingleMoreMessage(this.mConversationId, this.mConversationType).subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new SingleObserver<Boolean>() { // from class: com.elex.ecg.chatui.activity.ChatActivity.15
            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                SDKLog.d(ChatActivity.TAG, "queryMore onSubscribe");
                ChatActivity.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(Boolean bool) {
                SDKLog.d(ChatActivity.TAG, "queryMore onSuccess");
                ChatActivity.this.updateSwipeLayout(bool);
            }

            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
                SDKLog.e(ChatActivity.TAG, "queryMore onError", th);
                ChatActivity.this.updateSwipeLayout(false);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateSwipeLayout(Boolean bool) {
        this.mSwipeLayout.setRefreshing(false);
        if (bool != null && bool.booleanValue()) {
            this.mSwipeLayout.setEnabled(true);
            this.mAdapter.setUpFetchEnable(true);
        } else {
            this.mSwipeLayout.setEnabled(false);
            this.mAdapter.setUpFetchEnable(false);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateScrollView(Object obj) {
        IConversationView iConversationView = this.mConversation;
        if (iConversationView == null || !iConversationView.isCountry()) {
            return;
        }
        this.mScrollView.showHornScrollText(obj);
    }

    public boolean isSoftKeyBoardShow() {
        InputView inputView = this.mInputView;
        if (inputView != null) {
            return inputView.isSoftKeyBoardShow();
        }
        return false;
    }

    public void sendMessage(String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        IConversationView iConversationView = this.mConversation;
        if (iConversationView != null) {
            iConversationView.sendMessage(str);
        }
        onSendAction();
    }

    public void sendMessage(String str, List list) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        IConversationView iConversationView = this.mConversation;
        if (iConversationView != null) {
            iConversationView.sendMessage(str, list);
        }
        onSendAction();
    }

    public void sendHornMessage(final String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        HornMessageHelper.checkHorn(this, new HornMessageHelper.Listener() { // from class: com.elex.ecg.chatui.activity.ChatActivity.16
            @Override // com.elex.ecg.chatui.helper.HornMessageHelper.Listener
            public void onResult(boolean z, boolean z2) {
                if (!z || ChatActivity.this.mConversation == null) {
                    return;
                }
                ChatActivity.this.mConversation.sendHornMessage(str, z2);
            }
        });
        onSendAction();
    }

    public void sendHornMessage(final String str, final List list) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        HornMessageHelper.checkHorn(this, new HornMessageHelper.Listener() { // from class: com.elex.ecg.chatui.activity.ChatActivity.17
            @Override // com.elex.ecg.chatui.helper.HornMessageHelper.Listener
            public void onResult(boolean z, boolean z2) {
                if (!z || ChatActivity.this.mConversation == null) {
                    return;
                }
                ChatActivity.this.mConversation.sendHornMessage(str, list, z2);
            }
        });
        onSendAction();
    }

    public void sendEmoji(Emoji emoji) {
        if (emoji == null) {
            return;
        }
        IConversationView iConversationView = this.mConversation;
        if (iConversationView != null) {
            iConversationView.sendEmoji(emoji);
        }
        onSendAction();
    }

    public void sendVoiceMessage(String str, int i) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        IConversationView iConversationView = this.mConversation;
        if (iConversationView != null) {
            iConversationView.sendVoice(str, i);
        }
        onSendAction();
    }

    private void onSendAction() {
        this.mRecyclerView.scrollToPosition(this.mAdapter.getItemCount() - 1);
        if (SwitchManager.isEnable(Constant.CHAT_UNREAD_CLICK)) {
            markAsRead();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateTranslate() {
        ChatAdapter chatAdapter = this.mAdapter;
        if (chatAdapter != null) {
            chatAdapter.setUpFetching(true);
            boolean zIsScrollToBottom = isScrollToBottom();
            this.mAdapter.notifyDataSetChanged();
            if (zIsScrollToBottom) {
                scrollToBottom();
            }
            RecyclerView recyclerView = this.mRecyclerView;
            if (recyclerView != null) {
                recyclerView.postDelayed(new Runnable() { // from class: com.elex.ecg.chatui.activity.ChatActivity.18
                    @Override // java.lang.Runnable
                    public void run() {
                        if (ChatActivity.this.mAdapter != null) {
                            ChatActivity.this.mAdapter.setUpFetching(false);
                        }
                    }
                }, 500L);
            } else {
                this.mAdapter.setUpFetching(false);
            }
        }
    }

    private boolean isScrollToBottom() {
        LinearLayoutManager linearLayoutManager;
        return (this.mAdapter == null || (linearLayoutManager = this.mManager) == null || linearLayoutManager.findLastVisibleItemPosition() != this.mAdapter.getItemCount() - 1) ? false : true;
    }

    private void scrollToBottom() {
        RecyclerView recyclerView = this.mRecyclerView;
        if (recyclerView != null) {
            recyclerView.post(new Runnable() { // from class: com.elex.ecg.chatui.activity.ChatActivity.19
                @Override // java.lang.Runnable
                public void run() {
                    if (ChatActivity.this.mAdapter.getItemCount() > 0) {
                        ChatActivity.this.mRecyclerView.scrollToPosition(ChatActivity.this.mAdapter.getItemCount() - 1);
                    }
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void scrollToUnreadMessage() {
        SDKLog.d(TAG, "scrollToUnreadMessage unreadCount:" + this.mUnreadCount);
        IConversationView iConversationView = this.mConversation;
        if (iConversationView != null && iConversationView.hasUnread()) {
            this.mScrollToUnreadMessaging = true;
            int itemCount = this.mAdapter.getItemCount() - this.mConversation.getUnreadCount();
            if (itemCount < 0) {
                if (this.mConversation.hasMoreData()) {
                    queryMore();
                    return;
                } else {
                    this.mRecyclerView.scrollToPosition(0);
                    markAsRead();
                    return;
                }
            }
            int i = itemCount;
            while (true) {
                if (i < 0) {
                    break;
                }
                if (isUnreadMessage((IMessageView) this.mAdapter.getItem(i))) {
                    SDKLog.d(TAG, "scrollToUnreadMessage position:" + i);
                    this.mRecyclerView.scrollToPosition(i);
                    markAsRead();
                    break;
                }
                i--;
            }
            if (this.mScrollToUnreadMessaging) {
                if (this.mConversation.hasMoreData()) {
                    queryMore();
                    return;
                } else {
                    this.mRecyclerView.scrollToPosition(itemCount);
                    markAsRead();
                    return;
                }
            }
            return;
        }
        markAsRead();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onScrollToUnreadMessage() {
        SDKLog.d(TAG, "onScrollToUnreadMessage userScrollPosition" + this.mUserScrollPosition);
        IConversationView iConversationView = this.mConversation;
        if (iConversationView != null && iConversationView.hasUnread()) {
            int iFindFirstVisibleItemPosition = this.mManager.findFirstVisibleItemPosition();
            SDKLog.d(TAG, "onScrollToUnreadMessage position:" + iFindFirstVisibleItemPosition);
            if (this.mUserScrollPosition >= 0 && iFindFirstVisibleItemPosition >= 0) {
                boolean zIsUnreadMessage = false;
                int i = iFindFirstVisibleItemPosition;
                while (true) {
                    if (i >= this.mUserScrollPosition) {
                        break;
                    }
                    SDKLog.d(TAG, "onScrollToUnreadMessage index:" + i);
                    zIsUnreadMessage = isUnreadMessage((IMessageView) this.mAdapter.getItem(i));
                    if (zIsUnreadMessage) {
                        markAsRead();
                        break;
                    }
                    i++;
                }
                if (zIsUnreadMessage) {
                    iFindFirstVisibleItemPosition = -1;
                }
                this.mUserScrollPosition = iFindFirstVisibleItemPosition;
                return;
            }
            if (this.mConversation.hasMoreData()) {
                queryMore();
                return;
            } else {
                markAsRead();
                return;
            }
        }
        markAsRead();
    }

    private void onGroupMemberChoice(List<String> list) {
        try {
            SDKLog.d(TAG, "onGroupMemberChoice members:" + list.size());
            GroupManager.getInstance().createGroup(list, 3);
        } catch (Exception e) {
            SDKLog.e(TAG, "onGroupMemberChoice err:", e);
        }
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
                        showActivity(this, str, Integer.parseInt(map.get(GroupManager.GROUP_ARG_TYPE)));
                    }
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "onHandleGroupAction", e);
            }
        }
    }

    private boolean isUnreadMessage(IMessageView iMessageView) {
        IMessage unreadMessage;
        if (iMessageView == null || iMessageView.getMessage() == null || (unreadMessage = this.mConversation.getUnreadMessage()) == null) {
            return false;
        }
        return unreadMessage.isEqualsMessage(iMessageView.getMessage());
    }

    public static void showActivity(Context context, String str, int i) {
        ChatActivityManager.showChatActivity(context, str, i);
    }

    public static void showActivity(Context context, String str, int i, int i2) {
        ChatActivityManager.showChatActivity(context, str, i, i2);
    }

    public static void showActivity(Context context, IConversation iConversation) {
        if (iConversation != null) {
            showActivity(context, iConversation.getId(), iConversation.getType());
        }
    }
}
