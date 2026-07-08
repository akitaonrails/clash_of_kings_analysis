package com.elex.ecg.chatui.fragment;

import android.os.Bundle;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import androidx.recyclerview.widget.DefaultItemAnimator;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.UserInfo;
import com.elex.ecg.chatui.activity.BlockConversationActivity;
import com.elex.ecg.chatui.activity.ChatActivity;
import com.elex.ecg.chatui.activity.ChatFriendActivity;
import com.elex.ecg.chatui.activity.ChatMainActivity;
import com.elex.ecg.chatui.activity.ModConversationActivity;
import com.elex.ecg.chatui.activity.ShieldFriendActivity;
import com.elex.ecg.chatui.adapter.ConversationAdapter;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.helper.GameAction;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.manager.ConversationManager;
import com.elex.ecg.chatui.view.swipe.SwipeLayout;
import com.elex.ecg.chatui.viewmodel.IConversationListView;
import com.elex.ecg.chatui.viewmodel.IConversationView;
import com.elex.ecg.chatui.viewmodel.impl.conversation.BlockConversationItem;
import com.elex.ecg.chatui.viewmodel.impl.conversation.CustomListItem;
import com.elex.ecg.chatui.viewmodel.impl.conversation.ModConversationItem;
import com.elex.ecg.chatui.widget.CustomDividerItemDecoration;
import io.reactivex.SingleObserver;
import io.reactivex.android.schedulers.AndroidSchedulers;
import io.reactivex.disposables.CompositeDisposable;
import io.reactivex.disposables.Disposable;
import io.reactivex.functions.Consumer;
import io.reactivex.schedulers.Schedulers;
import java.util.ArrayList;

/* JADX INFO: loaded from: classes3.dex */
public class CustomFragment extends BaseFragment {
    private static final String TAG = "com.elex.ecg.chatui.fragment.CustomFragment";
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
        View viewInflate = layoutInflater.inflate(R.layout.ecg_chatui_fragment_custom, viewGroup, false);
        initRecyclerView(viewInflate);
        return viewInflate;
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public void onDestroy() {
        super.onDestroy();
        this.mDisposable.dispose();
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    protected void onFragmentShow() {
        super.onFragmentShow();
        setCurrentConversation();
        updateUnhandledRedPackageTip();
        setCreateGroupEnable();
        setCountryNoticeEnable();
        setAllianceNoticeEnable();
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    protected void onInitData() {
        this.mDisposable.add(ConversationManager.getInstance().getChatSubject().subscribe(new Consumer<String>() { // from class: com.elex.ecg.chatui.fragment.CustomFragment.1
            @Override // io.reactivex.functions.Consumer
            public void accept(String str) {
                SDKLog.d(CustomFragment.TAG, "accept");
                if (TextUtils.isEmpty(str)) {
                    return;
                }
                CustomFragment.this.onQueryData();
            }
        }));
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public void setUserVisibleHint(boolean z) {
        super.setUserVisibleHint(z);
        if (z) {
            setCurrentConversation();
        }
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public void onHiddenChanged(boolean z) {
        super.onHiddenChanged(z);
        if (z) {
            return;
        }
        setCurrentConversation();
    }

    private void setCurrentConversation() {
        GameAction.setCurrentConversationToGame(null, 999);
    }

    private void updateUnhandledRedPackageTip() {
        try {
            if (ChatMainActivity.checkActivity(getActivity()) && isFragmentShow()) {
                ((ChatMainActivity) getActivity()).showUnhandledRedPackageTip(false, null);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "updateUnhandledRedPackageTip err:", e);
        }
    }

    private void setCreateGroupEnable() {
        try {
            if (ChatMainActivity.checkActivity(getActivity()) && isFragmentShow()) {
                ((ChatMainActivity) getActivity()).setCreateGroupEnable(false);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "setCreateGroupEnable err:", e);
        }
    }

    private void setCountryNoticeEnable() {
        try {
            if (ChatMainActivity.checkActivity(getActivity()) && isFragmentShow()) {
                ((ChatMainActivity) getActivity()).setCountryNoticeEnable(false);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "setCountryNoticeEnable err:", e);
        }
    }

    private void setAllianceNoticeEnable() {
        try {
            if (ChatMainActivity.checkActivity(getActivity()) && isFragmentShow()) {
                ((ChatMainActivity) getActivity()).setAllianceNoticeEnable(false);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "setAllianceNoticeEnable err:", e);
        }
    }

    private void initRecyclerView(View view) {
        RecyclerView recyclerView = (RecyclerView) view.findViewById(R.id.ecg_chatui_custom_list);
        this.mRecyclerView = recyclerView;
        recyclerView.setLayoutManager(new LinearLayoutManager(getActivity()));
        ConversationAdapter conversationAdapter = new ConversationAdapter();
        this.mAdapter = conversationAdapter;
        this.mRecyclerView.setAdapter(conversationAdapter);
        if (SwitchManager.isEnable(Constant.CHAT_MESSAGE_DELETE)) {
            this.mAdapter.setOnItemChildClickListener(new BaseQuickAdapter.OnItemChildClickListener() { // from class: com.elex.ecg.chatui.fragment.CustomFragment.2
                @Override // com.chad.library.adapter.base.BaseQuickAdapter.OnItemChildClickListener
                public void onItemChildClick(BaseQuickAdapter baseQuickAdapter, View view2, int i) {
                    SDKLog.d(CustomFragment.TAG, "setOnItemChildClickListener view:" + view2 + ", id:" + view2.getId() + ", position:" + i);
                    if (R.id.ecg_chatui_fragment_messages_item_delete == view2.getId()) {
                        CustomFragment.this.onItemDeleteClick(i);
                    } else {
                        if (SwipeLayout.getViewCache() != null) {
                            return;
                        }
                        CustomFragment.this.onItemContentClick(i);
                    }
                }
            });
        } else {
            this.mAdapter.setOnItemClickListener(new BaseQuickAdapter.OnItemClickListener() { // from class: com.elex.ecg.chatui.fragment.CustomFragment.3
                @Override // com.chad.library.adapter.base.BaseQuickAdapter.OnItemClickListener
                public void onItemClick(BaseQuickAdapter baseQuickAdapter, View view2, int i) {
                    SDKLog.d(CustomFragment.TAG, "onItemClick");
                    CustomFragment.this.onItemContentClick(i);
                }
            });
        }
        this.mRecyclerView.setItemAnimator(new DefaultItemAnimator());
        this.mRecyclerView.addItemDecoration(new CustomDividerItemDecoration(getContext(), 1));
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onItemContentClick(int i) {
        String str = TAG;
        SDKLog.d(str, "onItemContentClick position:" + i);
        IConversationView item = this.mAdapter.getItem(i);
        if (item == null) {
            return;
        }
        if (item.getConversation() == null) {
            if (item instanceof CustomListItem.FriendItem) {
                ChatFriendActivity.showActivity(getActivity());
                return;
            }
            if (item instanceof CustomListItem.ShieldItem) {
                ShieldFriendActivity.showActivity(getActivity());
                return;
            }
            if (item instanceof ModConversationItem) {
                ModConversationActivity.showActivity(getActivity());
                return;
            } else {
                if (item instanceof CustomListItem.TimeLineItem) {
                    return;
                }
                if (item instanceof BlockConversationItem) {
                    BlockConversationActivity.showActivity(getActivity());
                    return;
                } else {
                    SDKLog.e(str, "onItemClick itemView or conversation is null!");
                    return;
                }
            }
        }
        ChatActivity.showActivity(getActivity(), item.getConversation());
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onItemDeleteClick(int i) {
        String str = TAG;
        SDKLog.d(str, "onItemDeleteClick position:" + i);
        IConversationView item = this.mAdapter.getItem(i);
        if (item == null || item.getConversation() == null) {
            SDKLog.e(str, "onItemDeleteClick itemView or conversation is null!");
        } else if (item.deleteEnable()) {
            item.delete();
        } else {
            SDKLog.e(str, "onItemDeleteClick itemView is not enable delete!");
        }
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    protected void onQueryData() {
        SDKLog.d(TAG, "onQueryData");
        ConversationManager.getInstance().querySingleCustomConversationList().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new SingleObserver<IConversationListView>() { // from class: com.elex.ecg.chatui.fragment.CustomFragment.4
            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
            }

            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                CustomFragment.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(IConversationListView iConversationListView) {
                CustomFragment.this.updateConversationList(iConversationListView);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateConversationList(IConversationListView iConversationListView) {
        UserInfo userInfo;
        SDKLog.d(TAG, "updateConversationList:" + iConversationListView.getConversions().size());
        if (iConversationListView == this.mConversationList) {
            return;
        }
        this.mConversationList = iConversationListView;
        ArrayList arrayList = new ArrayList();
        for (IConversationView iConversationView : iConversationListView.getConversions()) {
            IConversation conversation = iConversationView.getConversation();
            if (conversation != null && (conversation.getConversation() instanceof ChatChannel) && (userInfo = ((ChatChannel) conversation.getConversation()).channelShowUserInfo) != null && userInfo.isAccountDestroy()) {
                SDKLog.d(TAG, "user account destroyed");
            } else {
                arrayList.add(iConversationView);
            }
        }
        this.mAdapter.replaceData(arrayList);
    }

    public static CustomFragment newInstance() {
        return new CustomFragment();
    }
}
