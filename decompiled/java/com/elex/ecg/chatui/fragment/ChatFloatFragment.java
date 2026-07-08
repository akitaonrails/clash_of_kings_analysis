package com.elex.ecg.chatui.fragment;

import android.app.Fragment;
import android.os.Bundle;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import androidx.recyclerview.widget.DefaultItemAnimator;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.amazonaws.services.s3.internal.Constants;
import com.elex.chatservice.chatui.helper.MessageLimitHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.config.PresetStatementManager;
import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.InputAtContent;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.PresetStatement;
import com.elex.ecg.chatui.adapter.ChatFloatAdapter;
import com.elex.ecg.chatui.data.model.ConversationType;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.helper.ChatUIHelper;
import com.elex.ecg.chatui.helper.HornMessageHelper;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.manager.ConversationManager;
import com.elex.ecg.chatui.utils.ScaleUtil;
import com.elex.ecg.chatui.viewmodel.IConversationView;
import com.elex.ecg.chatui.viewmodel.IMessageView;
import com.elex.ecg.chatui.widget.FloatInputView;
import com.elex.ecg.chatui.widget.InputAtTextView;
import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;
import io.reactivex.SingleObserver;
import io.reactivex.android.schedulers.AndroidSchedulers;
import io.reactivex.disposables.CompositeDisposable;
import io.reactivex.disposables.Disposable;
import io.reactivex.functions.Consumer;
import io.reactivex.schedulers.Schedulers;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ChatFloatFragment extends Fragment implements View.OnAttachStateChangeListener {
    public static final String ID = "conversation_id";
    private static final String TAG = "ChatFloatFragment";
    public static final String TYPE = "conversation_type";
    private ChatFloatAdapter mAdapter;
    private IConversationView mConversation;
    private String mConversationId;
    private ChatListStateHelper mHelper;
    private FloatInputView mInputView;
    private LinearLayoutManager mManager;
    private RecyclerView mRecyclerView;
    private int mConversationType = -1;
    private boolean mCreateView = false;
    private boolean mFragmentShow = false;
    private CompositeDisposable mDisposable = new CompositeDisposable();

    @Override // android.app.Fragment
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        onFragmentCreate(bundle);
        onInitData();
    }

    @Override // android.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        super.onCreateView(layoutInflater, viewGroup, bundle);
        View viewInflate = layoutInflater.inflate(R.layout.ecg_cahtui_fragment_chat_float, viewGroup, false);
        viewInflate.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.fragment.ChatFloatFragment.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                SDKLog.d(ChatFloatFragment.TAG, "onClick");
            }
        });
        initRecyclerView(viewInflate);
        initView(viewInflate);
        return viewInflate;
    }

    @Override // android.app.Fragment
    public void onDestroy() {
        super.onDestroy();
        ChatFloatAdapter chatFloatAdapter = this.mAdapter;
        if (chatFloatAdapter != null) {
            chatFloatAdapter.onDestroy();
        }
        this.mDisposable.dispose();
    }

    @Override // android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        SDKLog.d(TAG, "onViewCreated");
        view.addOnAttachStateChangeListener(this);
    }

    @Override // android.view.View.OnAttachStateChangeListener
    public void onViewAttachedToWindow(View view) {
        SDKLog.d(TAG, "onViewAttachedToWindow");
        if (isFragmentShow()) {
            onFragmentShow();
        } else if (isVisible()) {
            onFragmentHide();
        }
    }

    @Override // android.view.View.OnAttachStateChangeListener
    public void onViewDetachedFromWindow(View view) {
        SDKLog.d(TAG, "onViewDetachedFromWindow");
    }

    @Override // android.app.Fragment
    public void onActivityCreated(Bundle bundle) {
        super.onActivityCreated(bundle);
    }

    @Override // android.app.Fragment
    public void setUserVisibleHint(boolean z) {
        super.setUserVisibleHint(z);
        if (isFragmentShow()) {
            onFragmentShow();
        } else if (isVisible()) {
            onFragmentHide();
        }
        if (z) {
            return;
        }
        hideExpandView();
    }

    @Override // android.app.Fragment
    public void onHiddenChanged(boolean z) {
        super.onHiddenChanged(z);
        if (z) {
            onFragmentHide();
        } else {
            onFragmentShow();
        }
        if (z) {
            hideExpandView();
        }
    }

    protected void onFragmentCreate(Bundle bundle) {
        if (bundle == null) {
            this.mConversationId = getArguments().getString("conversation_id");
            this.mConversationType = getArguments().getInt("conversation_type", 0);
        } else {
            this.mConversationId = bundle.getString("conversation_id");
            this.mConversationType = bundle.getInt("conversation_type");
        }
    }

    protected boolean isFragmentShow() {
        return this.mCreateView && getUserVisibleHint() && isVisible();
    }

    protected void onFragmentShow() {
        SDKLog.d(TAG, "onFragmentShow " + this);
        if (this.mFragmentShow) {
            return;
        }
        this.mFragmentShow = true;
        onQueryData();
    }

    protected boolean isFragmentHide() {
        return !isFragmentShow();
    }

    protected void onFragmentHide() {
        SDKLog.d(TAG, "onFragmentHide " + this);
        if (this.mFragmentShow) {
            this.mFragmentShow = false;
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void scrollToBottom() {
        this.mRecyclerView.post(new Runnable() { // from class: com.elex.ecg.chatui.fragment.ChatFloatFragment.2
            @Override // java.lang.Runnable
            public void run() {
                if (ChatFloatFragment.this.mAdapter.getItemCount() > 0) {
                    ChatFloatFragment.this.mRecyclerView.scrollToPosition(ChatFloatFragment.this.mAdapter.getItemCount() - 1);
                }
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
        this.mAdapter = new ChatFloatAdapter(getActivity());
        this.mHelper = new ChatListStateHelper();
        this.mRecyclerView.setAdapter(this.mAdapter);
        this.mRecyclerView.setItemAnimator(new DefaultItemAnimator());
        final int statusBarHeight = ScaleUtil.getStatusBarHeight(getActivity());
        this.mRecyclerView.addOnLayoutChangeListener(new View.OnLayoutChangeListener() { // from class: com.elex.ecg.chatui.fragment.ChatFloatFragment.3
            @Override // android.view.View.OnLayoutChangeListener
            public void onLayoutChange(View view2, int i, int i2, int i3, int i4, int i5, int i6, int i7, int i8) {
                int i9 = i8 - i4;
                int i10 = statusBarHeight;
                if (i9 > i10) {
                    ChatFloatFragment.this.scrollToBottom();
                } else if (i9 == i10) {
                    ChatFloatFragment.this.mRecyclerView.scrollBy(0, i9);
                }
                ChatFloatFragment.this.mHelper.saveChatPosition(ChatFloatFragment.this.mConversation, ChatFloatFragment.this.mRecyclerView);
            }
        });
    }

    @Override // android.app.Fragment
    public void onStart() {
        super.onStart();
    }

    @Override // android.app.Fragment
    public void onStop() {
        super.onStop();
    }

    protected void onQueryData() {
        SDKLog.d(TAG, "onQueryData");
        ConversationManager.getInstance().enterConversation(this.mConversationId, this.mConversationType);
        queryData(false);
    }

    public void hideExpandView() {
        SDKLog.d(TAG, "hideExpandView " + this);
        FloatInputView floatInputView = this.mInputView;
        if (floatInputView == null) {
            return;
        }
        floatInputView.hideSoftKeyBoard();
    }

    protected void initView(View view) {
        initRecyclerView(view);
        initInputView(view);
    }

    protected void onInitData() {
        SDKLog.d(TAG, "onInitData");
        this.mDisposable.add(ConversationManager.getInstance().getChatSubject().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new Consumer<String>() { // from class: com.elex.ecg.chatui.fragment.ChatFloatFragment.4
            @Override // io.reactivex.functions.Consumer
            public void accept(String str) {
                SDKLog.d(ChatFloatFragment.TAG, "accept chat conversationId:" + str);
                if (ChatFloatFragment.this.isCurrentConversation(str)) {
                    ChatFloatFragment.this.queryData(true);
                }
            }
        }));
        PresetStatementManager.getPresetStatement();
        ConversationManager.getInstance().queryPresetStatementList().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new SingleObserver<List<PresetStatement>>() { // from class: com.elex.ecg.chatui.fragment.ChatFloatFragment.5
            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                SDKLog.d(ChatFloatFragment.TAG, "queryPresetStatementList onSubscribe");
                ChatFloatFragment.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(List<PresetStatement> list) {
                SDKLog.d(ChatFloatFragment.TAG, "queryPresetStatementList" + list.size());
                ChatFloatFragment.this.updatePresetStatementList(list);
            }

            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
                SDKLog.e(ChatFloatFragment.TAG, "queryPresetStatementList onError err:", th);
            }
        });
    }

    @Override // android.app.Fragment
    public void onResume() {
        SDKLog.d(TAG, "onResume " + this);
        super.onResume();
        if (isFragmentShow() || isVisible()) {
            onFragmentShow();
        } else {
            onFragmentHide();
        }
        IConversationView iConversationView = this.mConversation;
        if (iConversationView != null) {
            updateInputView(iConversationView);
        }
    }

    @Override // android.app.Fragment
    public void onPause() {
        SDKLog.d(TAG, "onPause " + this);
        super.onPause();
        onFragmentHide();
        markAsRead();
        saveDraft();
    }

    @Override // android.app.Fragment
    public void onDestroyView() {
        super.onDestroyView();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean isCurrentConversation(String str) {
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

    private void markAsRead() {
        IConversationView iConversationView = this.mConversation;
        if (iConversationView != null) {
            iConversationView.markAsRead();
        }
    }

    private void saveDraft() {
        if (this.mConversation == null) {
            return;
        }
        this.mConversation.saveDraft(this.mInputView.getText(), new ArrayList());
    }

    private void initInputView(View view) {
        FloatInputView floatInputView = (FloatInputView) view.findViewById(R.id.ect_chatui_chat_inputview);
        this.mInputView = floatInputView;
        floatInputView.setListener(new FloatInputView.Listener() { // from class: com.elex.ecg.chatui.fragment.ChatFloatFragment.6
            @Override // com.elex.ecg.chatui.widget.FloatInputView.Listener
            public void sendRedPackage() {
            }

            @Override // com.elex.ecg.chatui.widget.FloatInputView.Listener
            public void sendEmoj(Emoji emoji) {
                ChatFloatFragment.this.sendEmoji(emoji);
            }

            @Override // com.elex.ecg.chatui.widget.FloatInputView.Listener
            public boolean sendMessage(String str, boolean z) {
                if (MessageLimitHelper.isLimit(str, String.valueOf(ConversationType.toChannelType(ChatFloatFragment.this.mConversationType)))) {
                    MessageLimitHelper.showLimitTip(ChatFloatFragment.this.getActivity());
                    return false;
                }
                if (z) {
                    ChatFloatFragment.this.sendHornMessage(str);
                    return true;
                }
                ChatFloatFragment.this.sendMessage(str);
                return true;
            }

            @Override // com.elex.ecg.chatui.widget.FloatInputView.Listener
            public boolean sendAtMessage(String str, InputAtTextView.EntryList entryList, boolean z) {
                if (MessageLimitHelper.isLimit(str, String.valueOf(ConversationType.toChannelType(ChatFloatFragment.this.mConversationType)))) {
                    MessageLimitHelper.showLimitTip(ChatFloatFragment.this.getActivity());
                    return false;
                }
                List<InputAtContent> atList = ChatUIHelper.getAtList(entryList);
                if (z) {
                    ChatFloatFragment.this.sendHornMessage(str, atList);
                    return true;
                }
                ChatFloatFragment.this.sendMessage(str, atList);
                return true;
            }

            @Override // com.elex.ecg.chatui.widget.FloatInputView.Listener
            public void sendVoiceMessage(String str, int i) {
                ChatFloatFragment.this.sendVoiceMessage(str, i);
            }

            @Override // com.elex.ecg.chatui.widget.FloatInputView.Listener
            public void sendPresetStatement(PresetStatement presetStatement) {
                ChatFloatFragment.this.sendPresetStatement(presetStatement);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateConversation(IConversationView iConversationView, boolean z) {
        SDKLog.d(TAG, "updateConversation:" + iConversationView);
        IConversationView iConversationView2 = this.mConversation;
        if (iConversationView == iConversationView2) {
            return;
        }
        this.mHelper.saveChatPosition(iConversationView2, this.mRecyclerView);
        this.mConversation = iConversationView;
        updateRecyclerView(iConversationView);
        this.mHelper.restoreChatPosition(this.mConversation, this.mRecyclerView);
        if (z) {
            return;
        }
        updateInputView(iConversationView);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updatePresetStatementList(List<PresetStatement> list) {
        FloatInputView floatInputView = this.mInputView;
        if (floatInputView != null) {
            floatInputView.setPresetStatementList(list);
        }
    }

    private void updateRecyclerView(IConversationView iConversationView) {
        List<IMessageView> messages = iConversationView.getMessages();
        StringBuilder sb = new StringBuilder("size:");
        sb.append(messages == null ? 0 : messages.size());
        sb.append(", hasMoreData");
        sb.append(iConversationView != null ? iConversationView.hasMoreData() : false);
        SDKLog.d(TAG, sb.toString());
        this.mAdapter.setNewData(messages);
    }

    private void updateInputView(IConversationView iConversationView) {
        this.mInputView.setInputEnable(iConversationView.isSendEnable());
        this.mInputView.setInputHint(LanguageManager.getLangByKey(LanguageKeys.CLICK_TO_INPUT));
        if (iConversationView.hasDraft()) {
            if (iConversationView.getDraft() != null) {
                this.mInputView.setInputText(iConversationView.getDraft());
                return;
            } else {
                this.mInputView.setInputText("");
                return;
            }
        }
        this.mInputView.setInputText("");
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void queryData(final boolean z) {
        SDKLog.d(TAG, "queryData");
        ConversationManager.getInstance().querySingleConversation(this.mConversationId, this.mConversationType).subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new SingleObserver<IConversationView>() { // from class: com.elex.ecg.chatui.fragment.ChatFloatFragment.7
            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                SDKLog.d(ChatFloatFragment.TAG, "queryData onSubscribe");
                ChatFloatFragment.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(IConversationView iConversationView) {
                SDKLog.d(ChatFloatFragment.TAG, "queryData onSuccess");
                ChatFloatFragment.this.updateConversation(iConversationView, z);
            }

            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
                SDKLog.e(ChatFloatFragment.TAG, "queryData onError err:", th);
            }
        });
    }

    public boolean isSoftKeyBoardShow() {
        FloatInputView floatInputView = this.mInputView;
        if (floatInputView != null) {
            return floatInputView.isSoftKeyBoardShow();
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
        HornMessageHelper.checkHorn(getActivity(), new HornMessageHelper.Listener() { // from class: com.elex.ecg.chatui.fragment.ChatFloatFragment.8
            @Override // com.elex.ecg.chatui.helper.HornMessageHelper.Listener
            public void onResult(boolean z, boolean z2) {
                if (!z || ChatFloatFragment.this.mConversation == null) {
                    return;
                }
                ChatFloatFragment.this.mConversation.sendHornMessage(str, z2);
            }
        });
        onSendAction();
    }

    public void sendHornMessage(final String str, final List list) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        HornMessageHelper.checkHorn(getActivity(), new HornMessageHelper.Listener() { // from class: com.elex.ecg.chatui.fragment.ChatFloatFragment.9
            @Override // com.elex.ecg.chatui.helper.HornMessageHelper.Listener
            public void onResult(boolean z, boolean z2) {
                if (!z || ChatFloatFragment.this.mConversation == null) {
                    return;
                }
                ChatFloatFragment.this.mConversation.sendHornMessage(str, list, z2);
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

    public void sendPresetStatement(PresetStatement presetStatement) {
        if (presetStatement == null) {
            return;
        }
        IConversationView iConversationView = this.mConversation;
        if (iConversationView != null) {
            iConversationView.sendPresetStatement(presetStatement);
        }
        onSendAction();
    }

    private void onSendAction() {
        scrollToBottom();
        if (SwitchManager.isEnable(Constant.CHAT_UNREAD_CLICK)) {
            markAsRead();
        }
    }

    class ChatListStateHelper {
        ChatPosition mChatPosition;

        ChatListStateHelper() {
        }

        public void saveChatPosition(IConversationView iConversationView, RecyclerView recyclerView) {
            SDKLog.d(ChatFloatFragment.TAG, "saveChatPosition");
            if (check(iConversationView, recyclerView)) {
                this.mChatPosition = getCurrentChatPosition(recyclerView);
                StringBuilder sb = new StringBuilder("saveChatPosition chatPosition: ");
                ChatPosition chatPosition = this.mChatPosition;
                sb.append(chatPosition == null ? Constants.NULL_VERSION_ID : chatPosition.toString());
                SDKLog.d(ChatFloatFragment.TAG, sb.toString());
            }
        }

        private boolean check(IConversationView iConversationView, RecyclerView recyclerView) {
            return (recyclerView == null || iConversationView == null || iConversationView.getConversation() == null) ? false : true;
        }

        public void restoreChatPosition(IConversationView iConversationView, RecyclerView recyclerView) {
            SDKLog.d(ChatFloatFragment.TAG, "restoreChatPosition");
            if (check(iConversationView, recyclerView)) {
                restoreRecyclerViewPosition(recyclerView, iConversationView.getConversation(), iConversationView.getMessages());
            }
        }

        public void scrollToBottom(int i, final RecyclerView recyclerView) {
            if (recyclerView != null) {
                recyclerView.post(new Runnable() { // from class: com.elex.ecg.chatui.fragment.ChatFloatFragment.ChatListStateHelper.1
                    @Override // java.lang.Runnable
                    public void run() {
                        RecyclerView.Adapter adapter = recyclerView.getAdapter();
                        if (adapter != null && adapter.getItemCount() > 0) {
                            recyclerView.scrollToPosition(adapter.getItemCount() - 1);
                        }
                        ChatListStateHelper.this.mChatPosition = null;
                    }
                });
            }
        }

        private void restoreRecyclerViewPosition(RecyclerView recyclerView, IConversation iConversation, List<IMessageView> list) {
            if (list == null || list.isEmpty()) {
                return;
            }
            ChatPosition chatPosition = this.mChatPosition;
            StringBuilder sb = new StringBuilder("restoreRecyclerViewPosition chatPosition: ");
            String string = Constants.NULL_VERSION_ID;
            sb.append(chatPosition == null ? Constants.NULL_VERSION_ID : chatPosition.toString());
            SDKLog.d(ChatFloatFragment.TAG, sb.toString());
            if (chatPosition != null) {
                Position position = chatPosition.getPosition(list);
                if (position != null) {
                    StringBuilder sb2 = new StringBuilder("restoreRecyclerViewPosition position:");
                    if (position != null) {
                        string = position.toString();
                    }
                    sb2.append(string);
                    SDKLog.d(ChatFloatFragment.TAG, sb2.toString());
                    scrollToPosition(recyclerView, position);
                    return;
                }
                scrollToPosition(recyclerView, list.size() - 1, 0);
                return;
            }
            scrollToPosition(recyclerView, list.size() - 1, 0);
        }

        private void scrollToPosition(RecyclerView recyclerView, Position position) {
            scrollToPosition(recyclerView, position.position, position.offset);
        }

        private void scrollToPosition(RecyclerView recyclerView, int i, int i2) {
            if (recyclerView.getScrollState() == 0) {
                RecyclerView.LayoutManager layoutManager = recyclerView.getLayoutManager();
                if (layoutManager instanceof LinearLayoutManager) {
                    ((LinearLayoutManager) layoutManager).scrollToPositionWithOffset(i, i2);
                }
            }
        }

        private ChatPosition getCurrentChatPosition(RecyclerView recyclerView) {
            if (!recyclerView.canScrollVertically(1)) {
                SDKLog.d(ChatFloatFragment.TAG, "canScrollVertically false");
                return null;
            }
            LinearLayoutManager linearLayoutManager = (LinearLayoutManager) recyclerView.getLayoutManager();
            int iFindFirstVisibleItemPosition = linearLayoutManager.findFirstVisibleItemPosition();
            IMessageView iMessageView = (IMessageView) ((ChatFloatAdapter) recyclerView.getAdapter()).getItem(iFindFirstVisibleItemPosition);
            if (iMessageView == null || iMessageView.getMessage() == null) {
                return null;
            }
            String messageId = iMessageView.getMessage().getMessageId();
            if (TextUtils.isEmpty(messageId)) {
                return null;
            }
            View viewFindViewByPosition = linearLayoutManager.findViewByPosition(iFindFirstVisibleItemPosition);
            return new ChatPosition(messageId, viewFindViewByPosition == null ? 0 : viewFindViewByPosition.getTop());
        }
    }

    static class ChatPosition {
        final String messageId;
        final int offset;

        public ChatPosition(String str, int i) {
            this.messageId = str;
            this.offset = i;
        }

        protected boolean isValid() {
            return !TextUtils.isEmpty(this.messageId);
        }

        public Position getPosition(List<IMessageView> list) {
            if (!isValid()) {
                return null;
            }
            for (int i = 0; i < list.size(); i++) {
                IMessageView iMessageView = list.get(i);
                if (iMessageView != null && isEquals(iMessageView.getMessage())) {
                    return new Position(i, this.offset);
                }
            }
            return null;
        }

        protected boolean isEquals(IMessage iMessage) {
            if (iMessage == null) {
                return false;
            }
            if (TextUtils.isEmpty(this.messageId)) {
                return TextUtils.isEmpty(iMessage.getMessageId());
            }
            return this.messageId.equals(iMessage.getMessageId());
        }

        public String toString() {
            return "ChatPosition{messageId='" + this.messageId + "', offset=" + this.offset + DefaultObjectDumpFormatter.TOKEN_INDENT_CLOSE;
        }
    }

    static class Position {
        final int offset;
        final int position;

        public Position(int i) {
            this.position = i;
            this.offset = 0;
        }

        public Position(int i, int i2) {
            this.position = i;
            this.offset = i2;
        }

        public String toString() {
            return "Position{position=" + this.position + ", offset=" + this.offset + DefaultObjectDumpFormatter.TOKEN_INDENT_CLOSE;
        }
    }
}
