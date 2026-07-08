package com.elex.ecg.chatui.fragment;

import android.app.Dialog;
import android.content.DialogInterface;
import android.os.Bundle;
import android.os.Looper;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.LinearLayout;
import android.widget.TextView;
import androidx.lifecycle.Observer;
import androidx.recyclerview.widget.DefaultItemAnimator;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import androidx.swiperefreshlayout.widget.SwipeRefreshLayout;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.elex.chatservice.chatui.ChatUIManager;
import com.elex.chatservice.chatui.helper.MessageLimitHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.dot.RedPackageDot;
import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.InputAtContent;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.LiveDataBus;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.translate.TranslateManager;
import com.elex.ecg.chatui.activity.ChatActivity;
import com.elex.ecg.chatui.activity.ChatMainActivity;
import com.elex.ecg.chatui.activity.RedPackageInfoActivity;
import com.elex.ecg.chatui.adapter.ChatAdapter;
import com.elex.ecg.chatui.data.model.ConversationType;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation;
import com.elex.ecg.chatui.data.model.impl.message.MessageHelper;
import com.elex.ecg.chatui.helper.AutoTranslateHelper;
import com.elex.ecg.chatui.helper.ChatUIHelper;
import com.elex.ecg.chatui.helper.GameAction;
import com.elex.ecg.chatui.helper.HornMessageHelper;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.manager.ChatListUIManager;
import com.elex.ecg.chatui.manager.ConversationManager;
import com.elex.ecg.chatui.manager.MessageManager;
import com.elex.ecg.chatui.manager.RedPackageProxyManager;
import com.elex.ecg.chatui.utils.ScaleUtil;
import com.elex.ecg.chatui.view.custom.CustomMarqueeTextView;
import com.elex.ecg.chatui.view.scroll.ChatScrollManager;
import com.elex.ecg.chatui.viewmodel.IConversationListView;
import com.elex.ecg.chatui.viewmodel.IConversationView;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import com.elex.ecg.chatui.voice.VoicePlayer;
import com.elex.ecg.chatui.widget.ChatTipLayout;
import com.elex.ecg.chatui.widget.CrossGroupView;
import com.elex.ecg.chatui.widget.InputAtTextView;
import com.elex.ecg.chatui.widget.InputView;
import com.elex.ecg.chatui.widget.ScrollView;
import com.elex.ecg.chatui.widget.SystemNoticeView;
import io.reactivex.SingleObserver;
import io.reactivex.android.schedulers.AndroidSchedulers;
import io.reactivex.disposables.CompositeDisposable;
import io.reactivex.disposables.Disposable;
import io.reactivex.functions.Consumer;
import io.reactivex.schedulers.Schedulers;
import java.util.ArrayList;
import java.util.List;
import java.util.Timer;
import java.util.TimerTask;
import java.util.concurrent.Executors;

/* JADX INFO: loaded from: classes3.dex */
public class ChatFragment extends BaseFragment {
    private static final int FETCH_POSITION = 2;
    public static final String ID = "conversation_id";
    private static final String TAG = "ChatFragment";
    public static final String TYPE = "conversation_type";
    private IConversationView allianceSystemConversationView;
    private ChatAdapter mAdapter;
    private LinearLayout mContentView;
    private IConversationView mConversation;
    private String mConversationId;
    private CrossGroupView mCrossGroupView;
    private InputView mInputView;
    private IMessage mLastShowMessage;
    private LinearLayoutManager mManager;
    private TextView mNewIndicateView;
    private RecyclerView mRecyclerView;
    private boolean mScrollToUnreadMessaging;
    private ScrollView mScrollView;
    private LinearLayout mSectNoticeLayout;
    private CustomMarqueeTextView mSectNoticeView;
    private SwipeRefreshLayout mSwipeLayout;
    private SystemNoticeView mSystemNoticeView;
    private Timer mTimer;
    private int mUnreadCount;
    private TextView mUnreadIndicateView;
    private boolean mUserScroll;
    private int mUserScrollPosition;
    private int mConversationType = -1;
    private CompositeDisposable mDisposable = new CompositeDisposable();
    private ChatScrollManager mScrollManager = new ChatScrollManager();
    boolean hasAlliance = true;
    private boolean isPrivacyDialogShowing = false;

    static /* synthetic */ void lambda$initNewMessageView$12(View view) {
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
    }

    @Override // androidx.fragment.app.Fragment
    public void onSaveInstanceState(Bundle bundle) {
        super.onSaveInstanceState(bundle);
        bundle.putString("conversation_id", this.mConversationId);
        bundle.putInt("conversation_type", this.mConversationType);
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        super.onCreateView(layoutInflater, viewGroup, bundle);
        View viewInflate = layoutInflater.inflate(R.layout.ecg_chatui_fragment_chat, viewGroup, false);
        initView(viewInflate);
        return viewInflate;
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public void onDestroy() {
        super.onDestroy();
        ScrollView scrollView = this.mScrollView;
        if (scrollView != null) {
            scrollView.onDestroy();
        }
        ChatAdapter chatAdapter = this.mAdapter;
        if (chatAdapter != null) {
            chatAdapter.onDestroy();
        }
        this.mDisposable.dispose();
        Timer timer = this.mTimer;
        if (timer != null) {
            timer.cancel();
            this.mTimer.purge();
            this.mTimer = null;
        }
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    protected void onFragmentCreate(Bundle bundle) {
        SDKLog.d(TAG, "onFragmentCreate");
        if (bundle == null) {
            this.mConversationId = getArguments().getString("conversation_id");
            this.mConversationType = getArguments().getInt("conversation_type", 0);
        } else {
            this.mConversationId = bundle.getString("conversation_id");
            this.mConversationType = bundle.getInt("conversation_type");
        }
        checkConversation();
        if (SwitchManager.isEnable(Constant.CHAT_UI_SCROLL_OP)) {
            this.mScrollManager.addListener(new ChatScrollManager.ScrollListener() { // from class: com.elex.ecg.chatui.fragment.ChatFragment.1
                @Override // com.elex.ecg.chatui.view.scroll.ChatScrollManager.ScrollListener
                public void onScrolledToNew() {
                }

                @Override // com.elex.ecg.chatui.view.scroll.ChatScrollManager.ScrollListener
                public void onScrolledToRedPackage() {
                }

                @Override // com.elex.ecg.chatui.view.scroll.ChatScrollManager.ScrollListener
                public void onScrolledToUnread() {
                    ChatFragment.this.markAsRead();
                }
            });
        }
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    protected void onFragmentShow() {
        SDKLog.d(TAG, "onFragmentCreate");
        super.onFragmentShow();
        resetLastShowMessage();
        IConversationView iConversationView = this.mConversation;
        if (iConversationView != null) {
            this.mScrollManager.update(iConversationView.getConversation(), false);
        }
        setCurrentConversation();
        updateUnhandledRedPackageTip(this.mConversation);
        setCreateGroupEnable();
        setCountryNoticeEnable();
        setAllianceNoticeEnable();
        updateAllianceSystemNotice();
        showPrivacyNotice();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void markNoticeTipShowed(int i) {
        String str;
        if (i == 2) {
            ChatServiceController.shouldShowTipWhenEnterAllianceChannel = false;
            str = Constant.ECG_CHAT_SHOW_ALLIANCE_TIP_KEY;
        } else if (i == 1) {
            ChatServiceController.shouldShowTipWhenEnterCountryChannel = false;
            str = Constant.ECG_CHAT_SHOW_COUNTRY_TIP_KEY;
        } else {
            str = null;
        }
        JniController.getInstance().excuteJNIMethod("saveInfoToGameServer", new Object[]{str});
    }

    protected void showPrivacyNotice() {
        SDKLog.d(TAG, "showPrivacyNotice,mConversationId:" + this.mConversationId + " mConversationType：" + this.mConversationType);
        if (this.isPrivacyDialogShowing) {
            return;
        }
        if (SwitchManager.isEnable(Constant.ECG_CHAT_DONT_SHOW_TIP_TOGGLE)) {
            SDKLog.d(TAG, "开关没有开，不展示聊天提示");
            return;
        }
        this.isPrivacyDialogShowing = true;
        int i = this.mConversationType;
        if (2 == i) {
            if (this.hasAlliance && ChatServiceController.shouldShowTipWhenEnterAllianceChannel && !ChatMainActivity.isInPve()) {
                MessageManager.showChatNotice(getActivity(), LanguageManager.getLangByKey(LanguageKeys.KEY_NOTICE_FIRST_IN_ALLIANCE_CHANNEL), new MessageManager.OnMessageDialogClickListener() { // from class: com.elex.ecg.chatui.fragment.ChatFragment.2
                    @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
                    public void onCancelClick(Dialog dialog) {
                    }

                    @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
                    public void onOkClick(Dialog dialog) {
                        if (dialog != null) {
                            dialog.cancel();
                        }
                        ChatFragment.this.isPrivacyDialogShowing = false;
                        ChatFragment chatFragment = ChatFragment.this;
                        chatFragment.markNoticeTipShowed(chatFragment.mConversationType);
                    }

                    @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
                    public void onDialogShowed(DialogInterface dialogInterface) {
                        ChatFragment chatFragment = ChatFragment.this;
                        chatFragment.markNoticeTipShowed(chatFragment.mConversationType);
                    }

                    @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
                    public void onDialogDismiss(DialogInterface dialogInterface) {
                        ChatFragment.this.isPrivacyDialogShowing = false;
                        ChatFragment chatFragment = ChatFragment.this;
                        chatFragment.markNoticeTipShowed(chatFragment.mConversationType);
                    }
                });
                return;
            }
            return;
        }
        if (1 == i && ChatServiceController.shouldShowTipWhenEnterCountryChannel && !ChatMainActivity.isInPve()) {
            MessageManager.showChatNotice(getActivity(), LanguageManager.getLangByKey(LanguageKeys.KEY_NOTICE_FIRST_IN_COUNTRY_CHANNEL), new MessageManager.OnMessageDialogClickListener() { // from class: com.elex.ecg.chatui.fragment.ChatFragment.3
                @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
                public void onCancelClick(Dialog dialog) {
                }

                @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
                public void onOkClick(Dialog dialog) {
                    if (dialog != null) {
                        dialog.cancel();
                    }
                    ChatFragment.this.isPrivacyDialogShowing = false;
                    ChatFragment chatFragment = ChatFragment.this;
                    chatFragment.markNoticeTipShowed(chatFragment.mConversationType);
                }

                @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
                public void onDialogShowed(DialogInterface dialogInterface) {
                    ChatFragment chatFragment = ChatFragment.this;
                    chatFragment.markNoticeTipShowed(chatFragment.mConversationType);
                }

                @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
                public void onDialogDismiss(DialogInterface dialogInterface) {
                    ChatFragment.this.isPrivacyDialogShowing = false;
                    ChatFragment chatFragment = ChatFragment.this;
                    chatFragment.markNoticeTipShowed(chatFragment.mConversationType);
                }
            });
        }
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    protected void onFragmentHide() {
        SDKLog.d(TAG, "onFragmentHide");
        super.onFragmentHide();
        VoicePlayer.getInstance().onPause();
        setLastShowMessage();
        ChatAdapter chatAdapter = this.mAdapter;
        if (chatAdapter != null) {
            chatAdapter.setChoiceMode(false);
        }
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    protected void onQueryData() {
        ChatAdapter chatAdapter;
        SDKLog.d(TAG, "onQueryData");
        if (!SwitchManager.isEnable(Constant.CHAT_RED_PACKAGE_NEW_UI) || (chatAdapter = this.mAdapter) == null) {
            return;
        }
        chatAdapter.notifyDataSetChanged();
    }

    private void setCurrentConversation() {
        int i = this.mConversationType;
        if (i < 0) {
            return;
        }
        GameAction.setCurrentConversationToGame(this.mConversationId, i);
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    public void hideExpandView() {
        SDKLog.d(TAG, "hideExpandView " + this);
        InputView inputView = this.mInputView;
        if (inputView == null) {
            return;
        }
        inputView.m372lambda$init$6$comelexecgchatuiwidgetInputView();
        this.mInputView.hideEmojiPanel();
    }

    protected void initView(View view) {
        initContentView(view);
        initScrollView(view);
        initSwipeRefreshView(view);
        initUnReadView(view);
        initNewMessageView(view);
        initRecyclerView(view);
        initCrossGroupView(view);
        initInputView(view);
        initSystemNoticeView(view);
        initSectTipNoticeView(view);
    }

    private void initSectTipNoticeView(View view) {
        this.mSectNoticeLayout = (LinearLayout) view.findViewById(R.id.ecg_chatui_sect_tip_notice_lv);
        this.mSectNoticeView = (CustomMarqueeTextView) view.findViewById(R.id.ecg_chatui_sect_tip_notice);
        if (this.mConversationType == 1001) {
            if (TextUtils.isEmpty(ChatServiceController.sect_tip_notice_message)) {
                return;
            }
            showSectNotice(0, ChatServiceController.sect_tip_notice_message);
            return;
        }
        showSectNotice(8, "");
    }

    private void showSectNotice(final int i, final String str) {
        if (Looper.myLooper() != Looper.getMainLooper()) {
            getActivity().runOnUiThread(new Runnable() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda16
                @Override // java.lang.Runnable
                public final void run() {
                    this.f$0.m357x4a52fe2c(i, str);
                }
            });
        } else {
            m357x4a52fe2c(i, str);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX INFO: renamed from: doShowSectNotice, reason: merged with bridge method [inline-methods] */
    public void m357x4a52fe2c(int i, String str) {
        if (this.mContentView == null) {
            SDKLog.d(TAG, "showSectNotice,notice mContentView is null");
            return;
        }
        this.mSectNoticeLayout.setVisibility(i);
        this.mSectNoticeView.setVisibility(i);
        this.mSectNoticeView.setMarqueeNum(-1);
        this.mSectNoticeView.setText(str);
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    protected void onInitData() {
        SDKLog.d(TAG, "onInitData");
        this.mDisposable.add(ConversationManager.getInstance().getChatSubject().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new Consumer() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda17
            @Override // io.reactivex.functions.Consumer
            public final void accept(Object obj) throws Exception {
                this.f$0.m349lambda$onInitData$1$comelexecgchatuifragmentChatFragment((String) obj);
            }
        }));
        this.mDisposable.add(ConversationManager.getInstance().getScrollSubject().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new Consumer() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda18
            @Override // io.reactivex.functions.Consumer
            public final void accept(Object obj) throws Exception {
                this.f$0.m350lambda$onInitData$2$comelexecgchatuifragmentChatFragment(obj);
            }
        }));
        this.mDisposable.add(TranslateManager.getInstance().getTranslateSubject().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new Consumer() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda19
            @Override // io.reactivex.functions.Consumer
            public final void accept(Object obj) throws Exception {
                this.f$0.m351lambda$onInitData$3$comelexecgchatuifragmentChatFragment((String) obj);
            }
        }));
        this.mDisposable.add(RedPackageProxyManager.getInstance().getStatusSubject().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new Consumer() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda20
            @Override // io.reactivex.functions.Consumer
            public final void accept(Object obj) throws Exception {
                this.f$0.m352lambda$onInitData$4$comelexecgchatuifragmentChatFragment((RedPackageProxyManager.RedPackageStatus) obj);
            }
        }));
        ConversationManager.getInstance().enterConversation(this.mConversationId, this.mConversationType);
        queryData(false);
    }

    /* JADX INFO: renamed from: lambda$onInitData$1$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m349lambda$onInitData$1$comelexecgchatuifragmentChatFragment(String str) throws Exception {
        SDKLog.d(TAG, "accept chat conversationId:" + str);
        if (str.equals(BaseConversation.ID_SYSTEM)) {
            updateAllianceSystemNotice();
        }
        if (isCurrentConversation(str)) {
            queryData(true);
        }
    }

    /* JADX INFO: renamed from: lambda$onInitData$2$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m350lambda$onInitData$2$comelexecgchatuifragmentChatFragment(Object obj) throws Exception {
        SDKLog.d(TAG, "accept scroll");
        updateScrollView(obj);
    }

    /* JADX INFO: renamed from: lambda$onInitData$3$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m351lambda$onInitData$3$comelexecgchatuifragmentChatFragment(String str) throws Exception {
        SDKLog.d(TAG, "translate accept");
        updateTranslate();
    }

    /* JADX INFO: renamed from: lambda$onInitData$4$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m352lambda$onInitData$4$comelexecgchatuifragmentChatFragment(RedPackageProxyManager.RedPackageStatus redPackageStatus) throws Exception {
        SDKLog.d(TAG, "accept");
        if (redPackageStatus == null || TextUtils.isEmpty(redPackageStatus.redPackageId)) {
            return;
        }
        this.mAdapter.notifyDataSetChanged();
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public void onActivityCreated(Bundle bundle) {
        super.onActivityCreated(bundle);
        LiveDataBus.get().with("onSectNotice", String.class).observe(getViewLifecycleOwner(), new Observer() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda22
            @Override // androidx.lifecycle.Observer
            public final void onChanged(Object obj) {
                this.f$0.m344x7981e4f9((String) obj);
            }
        });
        LiveDataBus.get().with("sectForceRoomChanged", String.class).observe(getViewLifecycleOwner(), new Observer() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda23
            @Override // androidx.lifecycle.Observer
            public final void onChanged(Object obj) {
                this.f$0.m345x5ec353ba((String) obj);
            }
        });
        LiveDataBus.get().with("onEmojiChange", String.class).observe(getViewLifecycleOwner(), new Observer() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda24
            @Override // androidx.lifecycle.Observer
            public final void onChanged(Object obj) {
                this.f$0.m346x4404c27b((String) obj);
            }
        });
        LiveDataBus.get().with("battleRoomChanged", String.class).observe(getViewLifecycleOwner(), new Observer() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda1
            @Override // androidx.lifecycle.Observer
            public final void onChanged(Object obj) {
                this.f$0.m347x2946313c((String) obj);
            }
        });
        LiveDataBus.get().with("battleCampRoomChanged", String.class).observe(getViewLifecycleOwner(), new Observer() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda2
            @Override // androidx.lifecycle.Observer
            public final void onChanged(Object obj) {
                this.f$0.m348xe879ffd((String) obj);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$onActivityCreated$5$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m344x7981e4f9(String str) {
        if (this.mConversationType == 1001 && !TextUtils.isEmpty(str)) {
            showSectNotice(0, str);
        } else {
            showSectNotice(8, str);
        }
    }

    /* JADX INFO: renamed from: lambda$onActivityCreated$6$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m345x5ec353ba(String str) {
        if (this.mConversationType != 1001 || this.mAdapter == null) {
            return;
        }
        this.mRecyclerView.removeAllViews();
        this.mConversationId = WebSocketManager.getSectForceId();
        onInitData();
    }

    /* JADX INFO: renamed from: lambda$onActivityCreated$7$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m346x4404c27b(String str) {
        InputView inputView = this.mInputView;
        if (inputView != null) {
            inputView.onEmojiChanage();
        }
    }

    /* JADX INFO: renamed from: lambda$onActivityCreated$8$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m347x2946313c(String str) {
        if (this.mConversationType != 1002 || this.mAdapter == null) {
            return;
        }
        this.mRecyclerView.removeAllViews();
        this.mConversationId = WebSocketManager.getBattleRoomId();
        onInitData();
    }

    /* JADX INFO: renamed from: lambda$onActivityCreated$9$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m348xe879ffd(String str) {
        if (this.mConversationType != 1003 || this.mAdapter == null) {
            return;
        }
        this.mRecyclerView.removeAllViews();
        this.mConversationId = WebSocketManager.getBattleCampRoomId();
        onInitData();
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public void onResume() {
        SDKLog.d(TAG, "onResume " + this);
        super.onResume();
        if (!SwitchManager.isEnable(Constant.CHAT_UNREAD_CLICK)) {
            markAsRead();
        }
        IConversationView iConversationView = this.mConversation;
        if (iConversationView != null) {
            updateInputView(iConversationView);
        }
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public void onPause() {
        SDKLog.d(TAG, "onPause " + this);
        VoicePlayer.getInstance().onPause();
        super.onPause();
        markAsRead();
        setAtMeMsgReaded();
        saveDraft();
    }

    @Override // androidx.fragment.app.Fragment
    public void onDestroyView() {
        super.onDestroyView();
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public void setUserVisibleHint(boolean z) {
        SDKLog.d(TAG, "setUserVisibleHint isVisibleToUser:" + z);
        super.setUserVisibleHint(z);
        if (z) {
            return;
        }
        hideExpandView();
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public void onHiddenChanged(boolean z) {
        SDKLog.d(TAG, "onHiddenChanged hidden:" + z);
        super.onHiddenChanged(z);
        if (z) {
            hideExpandView();
        }
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    public void onChoice(boolean z) {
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

    private void setConversationId() {
        IConversationView iConversationView = this.mConversation;
        if (iConversationView == null || iConversationView.getConversation() == null) {
            return;
        }
        this.mConversationId = this.mConversation.getConversation().getId();
    }

    private boolean isCurrentConversation(String str) {
        if (TextUtils.isEmpty(str)) {
            return false;
        }
        if (TextUtils.isEmpty(this.mConversationId)) {
            return true;
        }
        return this.mConversationId.equals(str);
    }

    private void checkConversation() {
        TextUtils.isEmpty(this.mConversationId);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void markAsRead() {
        IConversationView iConversationView = this.mConversation;
        if (iConversationView != null) {
            iConversationView.markAsRead();
        }
        if (SwitchManager.isEnable(Constant.CHAT_UNREAD_CLICK)) {
            updateUnreadCount(this.mConversation);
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

    private void initContentView(View view) {
        this.mContentView = (LinearLayout) view.findViewById(R.id.ecg_chatui_chat_fragment_content);
        ChatTipLayout chatTipLayout = (ChatTipLayout) view.findViewById(R.id.ecg_chatui_chat_fragment_tip);
        if (2 == this.mConversationType) {
            boolean zHasAllianceConversation = ConversationManager.getInstance().hasAllianceConversation();
            this.hasAlliance = zHasAllianceConversation;
            this.mContentView.setVisibility(zHasAllianceConversation ? 0 : 8);
            chatTipLayout.setVisibility(this.hasAlliance ? 8 : 0);
            if (this.hasAlliance) {
                return;
            }
            chatTipLayout.setTitle(LanguageManager.getLangByKey("E100068"));
            chatTipLayout.setButton(LanguageManager.getLangByKey(LanguageKey.KEY_JOIN_ALLIANCE), new View.OnClickListener() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda15
                @Override // android.view.View.OnClickListener
                public final void onClick(View view2) {
                    GameAction.joinAllianceClick();
                }
            });
            return;
        }
        this.mContentView.setVisibility(0);
        chatTipLayout.setVisibility(8);
    }

    private void initScrollView(View view) {
        ScrollView scrollView = (ScrollView) view.findViewById(R.id.ecg_chatui_scroll_layout);
        this.mScrollView = scrollView;
        scrollView.init(this.mConversationType);
    }

    private void initSwipeRefreshView(View view) {
        SwipeRefreshLayout swipeRefreshLayout = (SwipeRefreshLayout) view.findViewById(R.id.ecg_chatui_chat_swipe_layout);
        this.mSwipeLayout = swipeRefreshLayout;
        swipeRefreshLayout.setOnRefreshListener(new SwipeRefreshLayout.OnRefreshListener() { // from class: com.elex.ecg.chatui.fragment.ChatFragment.4
            @Override // androidx.swiperefreshlayout.widget.SwipeRefreshLayout.OnRefreshListener
            public void onRefresh() {
                SDKLog.d(ChatFragment.TAG, "onRefresh");
                ChatFragment.this.queryMore();
            }
        });
    }

    private void initUnReadView(View view) {
        this.mUnreadIndicateView = (TextView) view.findViewById(R.id.ecg_chatui_chat_unread_indicate);
        if (SwitchManager.isEnable(Constant.CHAT_UNREAD_CLICK)) {
            this.mUnreadIndicateView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda12
                @Override // android.view.View.OnClickListener
                public final void onClick(View view2) {
                    this.f$0.m343x4fc3aeee(view2);
                }
            });
        }
    }

    /* JADX INFO: renamed from: lambda$initUnReadView$11$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m343x4fc3aeee(View view) {
        if (SwitchManager.isEnable(Constant.CHAT_UI_SCROLL_OP)) {
            if (!this.mScrollManager.scrollToUnreadMessage(this.mConversation.getConversation(), this.mRecyclerView, true)) {
                queryMore();
            }
        } else {
            scrollToUnreadMessage();
        }
        Executors.newSingleThreadExecutor().execute(new Runnable() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.setAtMeMsgReaded();
            }
        });
    }

    private void initNewMessageView(View view) {
        TextView textView = (TextView) view.findViewById(R.id.ecg_chatui_chat_new_indicate);
        this.mNewIndicateView = textView;
        textView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda5
            @Override // android.view.View.OnClickListener
            public final void onClick(View view2) {
                ChatFragment.lambda$initNewMessageView$12(view2);
            }
        });
    }

    private void initRecyclerView(View view) {
        RecyclerView recyclerView = (RecyclerView) view.findViewById(R.id.ecg_chatui_chat_list);
        this.mRecyclerView = recyclerView;
        recyclerView.setHasFixedSize(true);
        LinearLayoutManager linearLayoutManager = new LinearLayoutManager(getActivity());
        this.mManager = linearLayoutManager;
        this.mRecyclerView.setLayoutManager(linearLayoutManager);
        this.mAdapter = new ChatAdapter(getActivity());
        View viewInflate = LayoutInflater.from(getContext()).inflate(R.layout.ecg_chatui_empty_tip, (ViewGroup) null);
        this.mAdapter.setEmptyView(viewInflate);
        ((TextView) viewInflate.findViewById(R.id.empty_tip)).setText(LanguageManager.getLangByKey(LanguageKeys.MESSAGE_LIST_EMPTY));
        this.mRecyclerView.setAdapter(this.mAdapter);
        this.mRecyclerView.setItemAnimator(new DefaultItemAnimator());
        final int statusBarHeight = ScaleUtil.getStatusBarHeight(getActivity());
        this.mRecyclerView.addOnLayoutChangeListener(new View.OnLayoutChangeListener() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda8
            @Override // android.view.View.OnLayoutChangeListener
            public final void onLayoutChange(View view2, int i, int i2, int i3, int i4, int i5, int i6, int i7, int i8) {
                this.f$0.m341x5540b140(statusBarHeight, view2, i, i2, i3, i4, i5, i6, i7, i8);
            }
        });
        if (SwitchManager.isEnable(Constant.CHAT_UNREAD_CLICK)) {
            this.mRecyclerView.addOnScrollListener(new RecyclerView.OnScrollListener() { // from class: com.elex.ecg.chatui.fragment.ChatFragment.5
                @Override // androidx.recyclerview.widget.RecyclerView.OnScrollListener
                public void onScrollStateChanged(RecyclerView recyclerView2, int i) {
                    SDKLog.d(ChatFragment.TAG, "onScrollStateChanged newState:" + i);
                    super.onScrollStateChanged(recyclerView2, i);
                    ChatListUIManager.getInstance().saveChatPosition(ChatFragment.this.mConversation, recyclerView2);
                    if (SwitchManager.isEnable(Constant.CHAT_UI_SCROLL_OP)) {
                        ChatFragment.this.mScrollManager.onScrollStateChanged(recyclerView2, i);
                    } else if (1 == i) {
                        ChatFragment.this.mUserScroll = true;
                        ChatFragment chatFragment = ChatFragment.this;
                        chatFragment.mUserScrollPosition = chatFragment.mManager.findFirstVisibleItemPosition();
                    } else if (i == 0) {
                        ChatFragment.this.mUserScroll = false;
                        ChatFragment.this.mUserScrollPosition = -1;
                    }
                    if (i == 0) {
                        AutoTranslateHelper.translate(ChatFragment.this.mConversationType, ChatFragment.this.mConversation, ChatFragment.this.mRecyclerView, ChatFragment.this.mAdapter);
                    }
                }

                @Override // androidx.recyclerview.widget.RecyclerView.OnScrollListener
                public void onScrolled(RecyclerView recyclerView2, int i, int i2) {
                    super.onScrolled(recyclerView2, i, i2);
                    if (SwitchManager.isEnable(Constant.CHAT_UI_SCROLL_OP)) {
                        ChatFragment.this.mScrollManager.onScrolled(recyclerView2, i, i2);
                    } else if (ChatFragment.this.mUserScroll) {
                        ChatFragment.this.onScrollToUnreadMessage();
                    }
                }
            });
        }
        this.mAdapter.setUpFetchListener(new BaseQuickAdapter.UpFetchListener() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda9
            @Override // com.chad.library.adapter.base.BaseQuickAdapter.UpFetchListener
            public final void onUpFetch() {
                this.f$0.startUpFetch();
            }
        });
        this.mAdapter.setOnItemClickListener(new BaseQuickAdapter.OnItemClickListener() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda10
            @Override // com.chad.library.adapter.base.BaseQuickAdapter.OnItemClickListener
            public final void onItemClick(BaseQuickAdapter baseQuickAdapter, View view2, int i) {
                ChatFragment.lambda$initRecyclerView$14(baseQuickAdapter, view2, i);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$initRecyclerView$13$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m341x5540b140(int i, View view, int i2, int i3, int i4, int i5, int i6, int i7, int i8, int i9) {
        int i10 = i9 - i5;
        if (i10 > i) {
            scrollToBottom();
        } else if (i10 == i) {
            this.mRecyclerView.scrollBy(0, i10);
        }
        ChatListUIManager.getInstance().saveChatPosition(this.mConversation, this.mRecyclerView);
    }

    static /* synthetic */ void lambda$initRecyclerView$14(BaseQuickAdapter baseQuickAdapter, View view, int i) {
        SDKLog.d(TAG, "onItemClick position:" + i);
        ChatAdapter.setItemChecked(baseQuickAdapter, i);
    }

    private void initCrossGroupView(View view) {
        CrossGroupView crossGroupView = (CrossGroupView) view.findViewById(R.id.ecg_chatui_cross_group_title);
        this.mCrossGroupView = crossGroupView;
        if (this.mConversationType == 7) {
            crossGroupView.setVisibility(0);
        } else {
            crossGroupView.setVisibility(8);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean isInSendTimeLimit(int i) {
        if (i <= 0) {
            return false;
        }
        try {
            Long.valueOf(0L);
            ChatChannel channel = ChannelManager.getInstance().getChannel(i);
            if (channel != null) {
                Long l = channel.latestSendTime;
                if (l.longValue() == 0) {
                    channel.latestSendTime = Long.valueOf(System.currentTimeMillis());
                    return false;
                }
                int limitInterval = MessageLimitHelper.getLimitInterval(String.valueOf(i));
                if (limitInterval > 0) {
                    if (((int) ((System.currentTimeMillis() - l.longValue()) / 1000)) > limitInterval) {
                        channel.latestSendTime = Long.valueOf(System.currentTimeMillis());
                        return false;
                    }
                    MessageLimitHelper.showIntervalLimitTip(getContext(), String.valueOf(limitInterval));
                    return true;
                }
                channel.latestSendTime = Long.valueOf(System.currentTimeMillis());
            }
        } catch (Exception unused) {
        }
        return false;
    }

    private void initInputView(View view) {
        InputView inputView = (InputView) view.findViewById(R.id.ect_chatui_chat_inputview);
        this.mInputView = inputView;
        inputView.setVisibility(this.mConversationType == 0 ? 8 : 0);
        this.mInputView.setListener(new InputView.Listener() { // from class: com.elex.ecg.chatui.fragment.ChatFragment.6
            @Override // com.elex.ecg.chatui.widget.InputView.Listener
            public void sendEmoj(Emoji emoji) {
                if (ChatFragment.this.isInSendTimeLimit(ConversationType.toChannelType(ChatFragment.this.mConversationType))) {
                    return;
                }
                ChatFragment.this.sendEmoji(emoji);
            }

            @Override // com.elex.ecg.chatui.widget.InputView.Listener
            public void sendRedPackage() {
                RedPackageDot.clickRedPackage();
                RedPackageInfoActivity.showActivity(ChatFragment.this.getActivity(), ChatFragment.this.mConversationId, ChatFragment.this.mConversationType);
            }

            @Override // com.elex.ecg.chatui.widget.InputView.Listener
            public boolean sendMessage(String str, boolean z) {
                int channelType = ConversationType.toChannelType(ChatFragment.this.mConversationType);
                if (!MessageLimitHelper.isLimit(str, String.valueOf(channelType))) {
                    if (ChatFragment.this.isInSendTimeLimit(channelType)) {
                        return false;
                    }
                    if (z) {
                        ChatFragment.this.sendHornMessage(str);
                        return true;
                    }
                    ChatFragment.this.sendMessage(str);
                    return true;
                }
                MessageLimitHelper.showLimitTip(ChatFragment.this.getContext());
                return false;
            }

            @Override // com.elex.ecg.chatui.widget.InputView.Listener
            public boolean sendAtMessage(String str, InputAtTextView.EntryList entryList, boolean z) {
                int channelType = ConversationType.toChannelType(ChatFragment.this.mConversationType);
                if (!MessageLimitHelper.isLimit(str, String.valueOf(channelType))) {
                    if (ChatFragment.this.isInSendTimeLimit(channelType)) {
                        return false;
                    }
                    List<InputAtContent> atList = ChatUIHelper.getAtList(entryList);
                    if (z) {
                        ChatFragment.this.sendHornMessage(str, atList);
                        return true;
                    }
                    ChatFragment.this.sendMessage(str, atList);
                    return true;
                }
                MessageLimitHelper.showLimitTip(ChatFragment.this.getContext());
                return false;
            }

            @Override // com.elex.ecg.chatui.widget.InputView.Listener
            public void sendVoiceMessage(String str, int i) {
                ChatFragment.this.sendVoiceMessage(str, i);
            }
        });
    }

    private void initSystemNoticeView(View view) {
        this.mSystemNoticeView = (SystemNoticeView) view.findViewById(R.id.ecg_chatui_system_notice);
        if (SwitchManager.isEnable(Constant.CHAT_ALLIANCE_SYSTEM_NOTICE2)) {
            this.mSystemNoticeView.setVisibility(8);
        } else if (this.mConversationType == 2) {
            ConversationManager.getInstance().querySingleCustomConversationList().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new SingleObserver<IConversationListView>() { // from class: com.elex.ecg.chatui.fragment.ChatFragment.7
                @Override // io.reactivex.SingleObserver
                public void onError(Throwable th) {
                }

                @Override // io.reactivex.SingleObserver
                public void onSubscribe(Disposable disposable) {
                    ChatFragment.this.mDisposable.add(disposable);
                }

                @Override // io.reactivex.SingleObserver
                public void onSuccess(IConversationListView iConversationListView) {
                    for (IConversationView iConversationView : iConversationListView.getConversions()) {
                        if (iConversationView.getConversation() != null && iConversationView.getConversation().getId() != null && iConversationView.getConversation().getId().equals(BaseConversation.ID_SYSTEM_ALLIANCE)) {
                            ChatFragment.this.allianceSystemConversationView = iConversationView;
                            ChatFragment.this.updateAllianceSystemNotice();
                        }
                    }
                }
            });
            this.mSystemNoticeView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda4
                @Override // android.view.View.OnClickListener
                public final void onClick(View view2) {
                    this.f$0.m342xf1222c9a(view2);
                }
            });
        }
    }

    /* JADX INFO: renamed from: lambda$initSystemNoticeView$15$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m342xf1222c9a(View view) {
        ChatActivity.showActivity(getActivity(), this.allianceSystemConversationView.getConversation());
        this.mSystemNoticeView.setVisibility(8);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateConversation(IConversationView iConversationView, boolean z) {
        SDKLog.d(TAG, "updateConversation:" + iConversationView);
        if (iConversationView == this.mConversation) {
            return;
        }
        ChatListUIManager.getInstance().saveChatPosition(this.mConversation, this.mRecyclerView);
        this.mConversation = iConversationView;
        setConversationId();
        updateRecyclerView(iConversationView);
        ChatListUIManager.getInstance().restoreChatPosition(this.mConversation, this.mRecyclerView);
        if (SwitchManager.isEnable(Constant.CHAT_UI_SCROLL_OP)) {
            this.mScrollManager.update(iConversationView.getConversation(), z);
        }
        if (z) {
            updateTabTip(iConversationView);
            updateUnhandledRedPackageTip(iConversationView);
            return;
        }
        setLastShowMessage();
        updateTabTip(iConversationView);
        updateUnhandledRedPackageTip(iConversationView);
        updateUnreadCount(iConversationView);
        updateScrollView(iConversationView);
        updateCrossGroup(iConversationView);
        updateInputView(iConversationView);
    }

    private void updateScrollView(IConversationView iConversationView) {
        this.mScrollView.init(this.mConversationType);
    }

    private void updateCrossGroup(IConversationView iConversationView) {
        if (iConversationView == null || this.mConversationType != 7) {
            this.mCrossGroupView.setVisibility(8);
        } else {
            this.mCrossGroupView.setConversation(iConversationView);
            this.mCrossGroupView.setVisibility(0);
        }
    }

    private void updateUnreadCount(IConversationView iConversationView) {
        this.mUnreadCount = iConversationView != null ? iConversationView.getUnreadCount() : 0;
        if (SwitchManager.isDisable(Constant.CHAT_UNREAD_CLICK)) {
            return;
        }
        if (hasAtMeMsg(iConversationView)) {
            this.mUnreadIndicateView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_AT_ME));
            this.mUnreadIndicateView.setVisibility(0);
            return;
        }
        this.mUnreadIndicateView.setText(LanguageManager.getLangByKey(LanguageKeys.NEW_MESSAGE_ALERT, this.mUnreadCount + ""));
        this.mUnreadIndicateView.setVisibility(this.mUnreadCount < 10 ? 8 : 0);
    }

    private boolean hasAtMeMsg(IConversationView iConversationView) {
        ChatChannel chatChannel;
        return (iConversationView == null || iConversationView.getConversation() == null || iConversationView.getConversation().getConversation() == null || !(iConversationView.getConversation().getConversation() instanceof ChatChannel) || (chatChannel = (ChatChannel) iConversationView.getConversation().getConversation()) == null || !chatChannel.hasAtMeMsg()) ? false : true;
    }

    private void updateNewMessageCount(int i) {
        this.mNewIndicateView.setText(LanguageManager.getLangByKey(LanguageKeys.NEW_MESSAGE_ALERT, this.mUnreadCount + ""));
    }

    private void updateRecyclerView(IConversationView iConversationView) {
        List<IMessageView> messages = iConversationView.getMessages();
        ArrayList arrayList = new ArrayList();
        for (IMessageView iMessageView : messages) {
            UserInfo user = UserManager.getInstance().getUser(iMessageView.getMessage().getSender().getFriendId());
            if (user != null && user.isAccountDestroy()) {
                arrayList.add(iMessageView);
            }
        }
        if (!arrayList.isEmpty()) {
            messages.removeAll(arrayList);
        }
        StringBuilder sb = new StringBuilder("size:");
        sb.append(messages == null ? 0 : messages.size());
        sb.append(", hasMoreData");
        sb.append(iConversationView == null ? false : iConversationView.hasMoreData());
        SDKLog.d(TAG, sb.toString());
        this.mAdapter.setNewData(messages);
        this.mSwipeLayout.setEnabled(iConversationView.hasMoreData());
        this.mSwipeLayout.setRefreshing(false);
        this.mAdapter.setUpFetchEnable(iConversationView.hasMoreData());
        this.mAdapter.setStartUpFetchPosition(2);
        RecyclerView recyclerView = this.mRecyclerView;
        if (recyclerView != null) {
            recyclerView.postDelayed(new Runnable() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda14
                @Override // java.lang.Runnable
                public final void run() {
                    this.f$0.m358xd745d32a();
                }
            }, 500L);
        } else {
            this.mAdapter.setUpFetching(false);
        }
    }

    /* JADX INFO: renamed from: lambda$updateRecyclerView$16$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m358xd745d32a() {
        ChatAdapter chatAdapter = this.mAdapter;
        if (chatAdapter != null) {
            chatAdapter.setUpFetching(false);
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

    private void queryData(final boolean z) {
        SDKLog.d(TAG, "queryData");
        ConversationManager.getInstance().querySingleConversation(this.mConversationId, this.mConversationType).subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new SingleObserver<IConversationView>() { // from class: com.elex.ecg.chatui.fragment.ChatFragment.8
            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                SDKLog.d(ChatFragment.TAG, "queryData onSubscribe");
                ChatFragment.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(IConversationView iConversationView) {
                SDKLog.d(ChatFragment.TAG, "queryData onSuccess");
                ChatFragment.this.updateConversation(iConversationView, z);
                if (SwitchManager.isEnable(Constant.CHAT_UNREAD_CLICK)) {
                    if (!SwitchManager.isEnable(Constant.CHAT_UI_SCROLL_OP)) {
                        if (ChatFragment.this.mScrollToUnreadMessaging) {
                            ChatFragment.this.scrollToUnreadMessage();
                        }
                    } else {
                        ChatFragment.this.mScrollManager.scrollToUnreadMessage(iConversationView.getConversation(), ChatFragment.this.mRecyclerView, false);
                    }
                }
                if (SwitchManager.isEnable(Constant.CHAT_UNREAD_RED_ENVELOPE)) {
                    ChatFragment.this.mScrollManager.scrollToRedPackageMessage(iConversationView.getConversation(), ChatFragment.this.mRecyclerView, false);
                }
                if (z) {
                    return;
                }
                AutoTranslateHelper.translate(ChatFragment.this.mConversationType, ChatFragment.this.mConversation, ChatFragment.this.mRecyclerView, ChatFragment.this.mAdapter);
            }

            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
                SDKLog.e(ChatFragment.TAG, "queryData onError err:", th);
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
        ConversationManager.getInstance().querySingleMoreMessage(this.mConversationId, this.mConversationType).subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new SingleObserver<Boolean>() { // from class: com.elex.ecg.chatui.fragment.ChatFragment.9
            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                SDKLog.d(ChatFragment.TAG, "queryMore onSubscribe");
                ChatFragment.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(Boolean bool) {
                SDKLog.d(ChatFragment.TAG, "queryMore onSuccess");
                ChatFragment.this.updateSwipeLayout(bool);
            }

            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
                SDKLog.e(ChatFragment.TAG, "queryMore onError:", th);
                ChatFragment.this.updateSwipeLayout(false);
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

    private void updateScrollView(Object obj) {
        SDKLog.d(TAG, "updateScrollView");
        IConversationView iConversationView = this.mConversation;
        if (iConversationView == null || !iConversationView.isCountry() || this.mConversationType == 8) {
            return;
        }
        this.mScrollView.showHornScrollText(obj);
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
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
        HornMessageHelper.checkHorn(getActivity(), new HornMessageHelper.Listener() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda21
            @Override // com.elex.ecg.chatui.helper.HornMessageHelper.Listener
            public final void onResult(boolean z, boolean z2) {
                this.f$0.m354x6c2d3976(str, z, z2);
            }
        });
        onSendAction();
    }

    /* JADX INFO: renamed from: lambda$sendHornMessage$17$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m354x6c2d3976(String str, boolean z, boolean z2) {
        IConversationView iConversationView;
        if (!z || (iConversationView = this.mConversation) == null) {
            return;
        }
        iConversationView.sendHornMessage(str, z2);
    }

    public void sendHornMessage(final String str, final List list) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        HornMessageHelper.checkHorn(getActivity(), new HornMessageHelper.Listener() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda6
            @Override // com.elex.ecg.chatui.helper.HornMessageHelper.Listener
            public final void onResult(boolean z, boolean z2) {
                this.f$0.m355x516ea837(str, list, z, z2);
            }
        });
        onSendAction();
    }

    /* JADX INFO: renamed from: lambda$sendHornMessage$18$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m355x516ea837(String str, List list, boolean z, boolean z2) {
        IConversationView iConversationView;
        if (!z || (iConversationView = this.mConversation) == null) {
            return;
        }
        iConversationView.sendHornMessage(str, list, z2);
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
        scrollToBottom();
        if (SwitchManager.isEnable(Constant.CHAT_UNREAD_CLICK)) {
            markAsRead();
        }
    }

    private void setLastShowMessage() {
        IMessageView iMessageView;
        IConversationView iConversationView = this.mConversation;
        if (iConversationView == null || (iMessageView = (IMessageView) MessageHelper.getLastMessage(iConversationView.getMessages())) == null) {
            return;
        }
        this.mLastShowMessage = iMessageView.getMessage();
    }

    private void resetLastShowMessage() {
        this.mLastShowMessage = null;
        setTabTip(0);
    }

    private void updateUnhandledRedPackageTip(IConversationView iConversationView) {
        SDKLog.d(TAG, "updateUnhandledRedPackageTip");
        try {
            if (!SwitchManager.isDisable(Constant.CHAT_UNREAD_RED_ENVELOPE) && iConversationView != null && isFragmentShow() && ChatMainActivity.checkActivity(getActivity())) {
                View.OnClickListener onClickListener = new View.OnClickListener() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda7
                    @Override // android.view.View.OnClickListener
                    public final void onClick(View view) {
                        this.f$0.m360xebf1c8ae(view);
                    }
                };
                SDKLog.d(TAG, "showUnhandledRedPackageTip conversationType:" + this.mConversationType + ", visibility:" + iConversationView.hasUnhandledRP());
                if (getParentFragment() != null && (getParentFragment() instanceof ChatTabFragment)) {
                    ((ChatTabFragment) getParentFragment()).showUnhandledRedPackageTip(this, iConversationView.hasUnhandledRP(), onClickListener);
                } else if (getActivity() != null && (getActivity() instanceof ChatMainActivity)) {
                    ((ChatMainActivity) getActivity()).showUnhandledRedPackageTip(iConversationView.hasUnhandledRP(), onClickListener);
                }
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "updateUnhandledRedPackageTip err:", e);
        }
    }

    /* JADX INFO: renamed from: lambda$updateUnhandledRedPackageTip$19$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m360xebf1c8ae(View view) {
        scrollToRedPackageMessage();
    }

    private void updateTabTip(IConversationView iConversationView) {
        if (isFragmentShow() || this.mLastShowMessage == null || iConversationView == null) {
            return;
        }
        List<IMessageView> messages = iConversationView.getMessages();
        int i = 0;
        for (int size = messages.size() - 1; size >= 0; size--) {
            IMessageView iMessageView = messages.get(size);
            if (iMessageView != null && iMessageView.getMessage() != null) {
                IMessage message = iMessageView.getMessage();
                if (this.mLastShowMessage.isEqualsMessage(message)) {
                    break;
                } else if (message.isReceive()) {
                    i++;
                }
            }
        }
        setTabTip(i);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateAllianceSystemNotice() {
        IConversationView iConversationView;
        try {
            if (!SwitchManager.isEnable(Constant.CHAT_ALLIANCE_SYSTEM_NOTICE2) && this.mConversationType == 2 && (iConversationView = this.allianceSystemConversationView) != null && this.mSystemNoticeView != null) {
                List<IMessageView> messages = iConversationView.getMessages();
                if (messages.size() != 0) {
                    this.mSystemNoticeView.setTitle(messages.get(messages.size() - 1).getMessage());
                }
                if (this.allianceSystemConversationView.getUnreadCount() == 0) {
                    this.mSystemNoticeView.setVisibility(8);
                    return;
                }
                this.mSystemNoticeView.setVisibility(0);
                Timer timer = this.mTimer;
                if (timer != null && timer != null) {
                    timer.cancel();
                    this.mTimer.purge();
                    this.mTimer = null;
                }
                this.mTimer = new Timer(ThreadFactoryUtils.timerName(TAG));
                AnonymousClass10 anonymousClass10 = new AnonymousClass10();
                Timer timer2 = this.mTimer;
                if (timer2 != null) {
                    timer2.schedule(anonymousClass10, 10000L);
                }
            }
        } catch (Exception e) {
            SDKLog.d(TAG, "updateAllianceSystemNotice err:" + e);
        }
    }

    /* JADX INFO: renamed from: com.elex.ecg.chatui.fragment.ChatFragment$10, reason: invalid class name */
    class AnonymousClass10 extends TimerTask {
        AnonymousClass10() {
        }

        /* JADX INFO: renamed from: lambda$run$0$com-elex-ecg-chatui-fragment-ChatFragment$10, reason: not valid java name */
        /* synthetic */ void m361lambda$run$0$comelexecgchatuifragmentChatFragment$10() {
            ChatFragment.this.mSystemNoticeView.setVisibility(8);
        }

        @Override // java.util.TimerTask, java.lang.Runnable
        public void run() {
            ChatFragment.this.getActivity().runOnUiThread(new Runnable() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$10$$ExternalSyntheticLambda0
                @Override // java.lang.Runnable
                public final void run() {
                    this.f$0.m361lambda$run$0$comelexecgchatuifragmentChatFragment$10();
                }
            });
        }
    }

    private void setCreateGroupEnable() {
        SDKLog.d(TAG, "setCreateGroupEnable");
        try {
            if (!ChatMainActivity.checkActivity(getActivity())) {
                SDKLog.d(TAG, "activity is not ChatMainActivity or finish!");
                return;
            }
            boolean zIsCreateGroupEnable = ChatUIManager.isCreateGroupEnable(ConversationType.toChannelType(this.mConversationType));
            SDKLog.d(TAG, "setCreateGroupEnable enable:" + zIsCreateGroupEnable);
            if (getParentFragment() != null && (getParentFragment() instanceof ChatTabFragment)) {
                ((ChatTabFragment) getParentFragment()).setCreateGroupEnable(this, zIsCreateGroupEnable);
            } else {
                if (getActivity() == null || !(getActivity() instanceof ChatMainActivity)) {
                    return;
                }
                ((ChatMainActivity) getActivity()).setCreateGroupEnable(zIsCreateGroupEnable);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "setCreateGroupEnable err:", e);
        }
    }

    private void setCountryNoticeEnable() {
        SDKLog.d(TAG, "setCountryNoticeEnable");
        try {
            if (!ChatMainActivity.checkActivity(getActivity())) {
                SDKLog.d(TAG, "activity is not ChatMainActivity or finish!");
                return;
            }
            boolean z = true;
            if (this.mConversationType != 1) {
                z = false;
            }
            SDKLog.d(TAG, "setCountryNoticeEnable enable:" + z);
            if (getParentFragment() != null && (getParentFragment() instanceof ChatTabFragment)) {
                ((ChatTabFragment) getParentFragment()).setCountryNoticeEnable(this, z);
            } else {
                if (getActivity() == null || !(getActivity() instanceof ChatMainActivity)) {
                    return;
                }
                ((ChatMainActivity) getActivity()).setCountryNoticeEnable(z);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "setCountryNoticeEnable err:", e);
        }
    }

    private void setAllianceNoticeEnable() {
        SDKLog.d(TAG, "setAllianceNoticeEnable");
        try {
            if (!ChatMainActivity.checkActivity(getActivity())) {
                SDKLog.d(TAG, "activity is not ChatMainActivity or finish!");
                return;
            }
            boolean z = this.mConversationType == 2;
            SDKLog.d(TAG, "setAllianceNoticeEnable enable:" + z);
            if (getParentFragment() != null && (getParentFragment() instanceof ChatTabFragment)) {
                ((ChatTabFragment) getParentFragment()).setAllianceNoticeEnable(this, z);
            } else {
                if (getActivity() == null || !(getActivity() instanceof ChatMainActivity)) {
                    return;
                }
                ((ChatMainActivity) getActivity()).setAllianceNoticeEnable(z);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "setAllianceNoticeEnable err:", e);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void setAtMeMsgReaded() {
        ChatChannel chatChannel;
        IConversationView iConversationView = this.mConversation;
        if (iConversationView != null && iConversationView.getConversation() != null && this.mConversation.getConversation().getConversation() != null && (this.mConversation.getConversation().getConversation() instanceof ChatChannel) && (chatChannel = (ChatChannel) this.mConversation.getConversation().getConversation()) != null) {
            ChannelManager.getInstance().setAtMeMsgReaded(chatChannel, 0);
        }
        requireActivity().runOnUiThread(new Runnable() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda13
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m356x9187d3c7();
            }
        });
    }

    /* JADX INFO: renamed from: lambda$setAtMeMsgReaded$20$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m356x9187d3c7() {
        updateUnreadCount(this.mConversation);
    }

    private void onGroupMemberChoice(List<String> list) {
        SDKLog.d(TAG, "onGroupMemberChoice");
        if (list != null) {
            try {
                if (!list.isEmpty()) {
                    if (!ChatMainActivity.checkActivity(getActivity())) {
                        SDKLog.d(TAG, "activity is not ChatMainActivity or finish!");
                        return;
                    }
                    SDKLog.d(TAG, "onGroupMemberChoice members:" + list.size());
                    if (getParentFragment() != null && (getParentFragment() instanceof ChatTabFragment)) {
                        ((ChatTabFragment) getParentFragment()).onGroupMemberChoice(this, list);
                        return;
                    } else {
                        if (getActivity() == null || !(getActivity() instanceof ChatMainActivity)) {
                            return;
                        }
                        ((ChatMainActivity) getActivity()).onGroupMemberChoice(list);
                        return;
                    }
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "onGroupMemberChoice err:", e);
                return;
            }
        }
        SDKLog.d(TAG, "onGroupMemberChoice members is null!");
    }

    private void setTabTip(int i) {
        SDKLog.d(TAG, "setTabTip count:" + i);
        try {
            if (!ChatMainActivity.checkActivity(getActivity())) {
                SDKLog.d(TAG, "activity is not ChatMainActivity or finish!");
                return;
            }
            if (getParentFragment() != null && (getParentFragment() instanceof ChatTabFragment)) {
                ((ChatTabFragment) getParentFragment()).setTabTip(this, i);
            } else {
                if (getActivity() == null || !(getActivity() instanceof ChatMainActivity)) {
                    return;
                }
                ((ChatMainActivity) getActivity()).setTabTip(2, i);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "setTabTip err:", e);
        }
    }

    private boolean isScrollToBottom() {
        LinearLayoutManager linearLayoutManager;
        return (this.mAdapter == null || (linearLayoutManager = this.mManager) == null || linearLayoutManager.findLastVisibleItemPosition() != this.mAdapter.getItemCount() - 1) ? false : true;
    }

    private void scrollToBottom() {
        this.mRecyclerView.post(new Runnable() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda3
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m353x5967627e();
            }
        });
    }

    /* JADX INFO: renamed from: lambda$scrollToBottom$21$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m353x5967627e() {
        if (this.mAdapter.getItemCount() > 0) {
            this.mRecyclerView.scrollToPosition(this.mAdapter.getItemCount() - 1);
        }
    }

    private void updateTranslate() {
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
                recyclerView.postDelayed(new Runnable() { // from class: com.elex.ecg.chatui.fragment.ChatFragment$$ExternalSyntheticLambda11
                    @Override // java.lang.Runnable
                    public final void run() {
                        this.f$0.m359x33a88987();
                    }
                }, 500L);
            } else {
                this.mAdapter.setUpFetching(false);
            }
        }
    }

    /* JADX INFO: renamed from: lambda$updateTranslate$22$com-elex-ecg-chatui-fragment-ChatFragment, reason: not valid java name */
    /* synthetic */ void m359x33a88987() {
        ChatAdapter chatAdapter = this.mAdapter;
        if (chatAdapter != null) {
            chatAdapter.setUpFetching(false);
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

    private void scrollToRedPackageMessage() {
        SDKLog.d(TAG, "scrollToRedPackageMessage unreadCount:" + this.mUnreadCount);
        if (this.mScrollManager.scrollToRedPackageMessage(this.mConversation.getConversation(), this.mRecyclerView, true)) {
            return;
        }
        queryMore();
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

    private boolean isUnreadMessage(IMessageView iMessageView) {
        IMessage unreadMessage;
        if (iMessageView == null || iMessageView.getMessage() == null || (unreadMessage = this.mConversation.getUnreadMessage()) == null) {
            return false;
        }
        return unreadMessage.isEqualsMessage(iMessageView.getMessage());
    }

    public static ChatFragment newInstance(int i) {
        String battleCampChannelId;
        if (i == 1000) {
            battleCampChannelId = WebSocketManager.getSaCampId();
        } else if (i == 1001) {
            battleCampChannelId = WebSocketManager.getSectForceId();
        } else if (i == 1002) {
            battleCampChannelId = WebSocketManager.getBattleChannelId();
        } else {
            battleCampChannelId = i == 1003 ? WebSocketManager.getBattleCampChannelId() : null;
        }
        return newInstance(battleCampChannelId, i);
    }

    public static ChatFragment newInstance(String str, int i) {
        ChatFragment chatFragment = new ChatFragment();
        Bundle bundle = new Bundle();
        bundle.putString("conversation_id", str);
        bundle.putInt("conversation_type", i);
        chatFragment.setArguments(bundle);
        return chatFragment;
    }
}
