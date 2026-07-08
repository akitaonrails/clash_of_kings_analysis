package com.elex.ecg.chatui.fragment;

import android.os.Bundle;
import android.text.TextUtils;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;
import androidx.recyclerview.widget.DefaultItemAnimator;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.ecg.chatui.activity.BlockConversationActivity;
import com.elex.ecg.chatui.activity.ChatActivity;
import com.elex.ecg.chatui.activity.MainActivity;
import com.elex.ecg.chatui.adapter.ConversationAdapter;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.manager.ConversationManager;
import com.elex.ecg.chatui.view.swipe.SwipeLayout;
import com.elex.ecg.chatui.viewmodel.IConversationListView;
import com.elex.ecg.chatui.viewmodel.IConversationView;
import com.elex.ecg.chatui.viewmodel.impl.conversation.BlockConversationItem;
import com.elex.ecg.chatui.widget.CustomDividerItemDecoration;
import io.reactivex.Single;
import io.reactivex.SingleObserver;
import io.reactivex.android.schedulers.AndroidSchedulers;
import io.reactivex.disposables.CompositeDisposable;
import io.reactivex.disposables.Disposable;
import io.reactivex.functions.Consumer;
import io.reactivex.schedulers.Schedulers;

/* JADX INFO: loaded from: classes3.dex */
public class ConversationFragment extends BaseFragment implements BaseQuickAdapter.RequestLoadMoreListener {
    private static final String TAG = "ConversationFragment";
    private static final String TYPE = "conversation_type";
    private static final int TYPE_BLOCK = 1;
    private static final int TYPE_DEFAULT = 0;
    private static final int TYPE_MOD = 2;
    private ConversationAdapter mAdapter;
    private IConversationListView mConversationList;
    private CompositeDisposable mDisposable = new CompositeDisposable();
    private RecyclerView mRecyclerView;

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    protected void onFragmentCreate(Bundle bundle) {
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
    }

    @Override // androidx.fragment.app.Fragment
    public void onSaveInstanceState(Bundle bundle) {
        super.onSaveInstanceState(bundle);
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        super.onCreateView(layoutInflater, viewGroup, bundle);
        View viewInflate = layoutInflater.inflate(R.layout.ecg_chatui_fragment_messages, viewGroup, false);
        initRecyclerView(viewInflate);
        return viewInflate;
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public void onDestroy() {
        super.onDestroy();
        this.mDisposable.dispose();
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    protected void onInitData() {
        this.mDisposable.add(ConversationManager.getInstance().getChatSubject().subscribe(new Consumer<String>() { // from class: com.elex.ecg.chatui.fragment.ConversationFragment.1
            @Override // io.reactivex.functions.Consumer
            public void accept(String str) {
                Log.d(ConversationFragment.TAG, "accept");
                if (TextUtils.isEmpty(str)) {
                    return;
                }
                ConversationFragment.this.onQueryData();
            }
        }));
    }

    private void initRecyclerView(View view) {
        RecyclerView recyclerView = (RecyclerView) view.findViewById(R.id.ecg_chatui_messages_list);
        this.mRecyclerView = recyclerView;
        recyclerView.setLayoutManager(new LinearLayoutManager(getActivity()));
        this.mAdapter = new ConversationAdapter();
        View viewInflate = LayoutInflater.from(getContext()).inflate(R.layout.ecg_chatui_empty_tip, (ViewGroup) null);
        this.mAdapter.setEmptyView(viewInflate);
        TextView textView = (TextView) viewInflate.findViewById(R.id.empty_tip);
        int i = getArguments() != null ? getArguments().getInt("conversation_type", 0) : 0;
        if (i == 1) {
            textView.setText(LanguageManager.getLangByKey(LanguageKeys.BLOCK_LIST_EMPTY));
        } else if (i == 2) {
            textView.setText(LanguageManager.getLangByKey(LanguageKeys.MOD_LIST_EMPTY));
        } else {
            textView.setText(LanguageManager.getLangByKey(LanguageKeys.MESSAGE_LIST_EMPTY));
        }
        this.mRecyclerView.setAdapter(this.mAdapter);
        if (SwitchManager.isEnable(Constant.CHAT_MESSAGE_DELETE)) {
            this.mAdapter.setOnItemChildClickListener(new BaseQuickAdapter.OnItemChildClickListener() { // from class: com.elex.ecg.chatui.fragment.ConversationFragment.2
                @Override // com.chad.library.adapter.base.BaseQuickAdapter.OnItemChildClickListener
                public void onItemChildClick(BaseQuickAdapter baseQuickAdapter, View view2, int i2) {
                    Log.d(ConversationFragment.TAG, "setOnItemChildClickListener view:" + view2 + ", id:" + view2.getId() + ", position:" + i2);
                    if (R.id.ecg_chatui_fragment_messages_item_delete == view2.getId()) {
                        ConversationFragment.this.onItemDeleteClick(i2);
                    } else {
                        if (SwipeLayout.getViewCache() != null) {
                            return;
                        }
                        ConversationFragment.this.onItemContentClick(i2);
                    }
                }
            });
        } else {
            this.mAdapter.setOnItemClickListener(new BaseQuickAdapter.OnItemClickListener() { // from class: com.elex.ecg.chatui.fragment.ConversationFragment.3
                @Override // com.chad.library.adapter.base.BaseQuickAdapter.OnItemClickListener
                public void onItemClick(BaseQuickAdapter baseQuickAdapter, View view2, int i2) {
                    Log.d(ConversationFragment.TAG, "onItemClick");
                    ConversationFragment.this.onItemContentClick(i2);
                }
            });
        }
        this.mRecyclerView.setItemAnimator(new DefaultItemAnimator());
        this.mRecyclerView.addItemDecoration(new CustomDividerItemDecoration(getContext(), 1));
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onItemContentClick(int i) {
        Log.d(TAG, "onItemContentClick position:" + i);
        IConversationView item = this.mAdapter.getItem(i);
        if (item == null || item.getConversation() == null) {
            if (item instanceof BlockConversationItem) {
                BlockConversationActivity.showActivity(getActivity());
                return;
            } else {
                Log.e(TAG, "onItemContentClick itemView or conversation is null!");
                return;
            }
        }
        ChatActivity.showActivity(getActivity(), item.getConversation());
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onItemDeleteClick(int i) {
        Log.d(TAG, "onItemDeleteClick position:" + i);
        IConversationView item = this.mAdapter.getItem(i);
        if (item == null || item.getConversation() == null) {
            Log.e(TAG, "onItemDeleteClick itemView or conversation is null!");
        } else if (item.deleteEnable()) {
            item.delete();
        } else {
            Log.e(TAG, "onItemDeleteClick itemView is not enable delete!");
        }
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    protected void onQueryData() {
        Log.d(TAG, "onQueryData");
        getConversationSingle().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new SingleObserver<IConversationListView>() { // from class: com.elex.ecg.chatui.fragment.ConversationFragment.4
            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
            }

            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                ConversationFragment.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(IConversationListView iConversationListView) {
                ConversationFragment.this.updateConversationList(iConversationListView);
            }
        });
    }

    private Single<IConversationListView> getConversationSingle() {
        int i = getArguments() != null ? getArguments().getInt("conversation_type", 0) : 0;
        if (i == 1) {
            return ConversationManager.getInstance().querySingleBlockConversationList();
        }
        if (i == 2) {
            return ConversationManager.getInstance().querySingleModConversationList();
        }
        return ConversationManager.getInstance().querySingleConversationList();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateConversationList(IConversationListView iConversationListView) {
        Log.d(TAG, "updateConversationList:" + iConversationListView.getConversions().size());
        if (iConversationListView == this.mConversationList) {
            return;
        }
        this.mConversationList = iConversationListView;
        this.mAdapter.replaceData(iConversationListView.getConversions());
        updateUnreadCount(iConversationListView.getUnreadCount());
    }

    @Override // com.chad.library.adapter.base.BaseQuickAdapter.RequestLoadMoreListener
    public void onLoadMoreRequested() {
        Log.d(TAG, "onLoadMoreRequested");
    }

    private void updateUnreadCount(int i) {
        if (getActivity() == null || getActivity().isFinishing() || !(getActivity() instanceof MainActivity)) {
            return;
        }
        ((MainActivity) getActivity()).updateUnreadCount(i);
    }

    public static ConversationFragment newInstance() {
        return new ConversationFragment();
    }

    public static Bundle getBlockArgs() {
        Bundle bundle = new Bundle();
        bundle.putInt("conversation_type", 1);
        return bundle;
    }

    public static Bundle getModArgs() {
        Bundle bundle = new Bundle();
        bundle.putInt("conversation_type", 2);
        return bundle;
    }
}
