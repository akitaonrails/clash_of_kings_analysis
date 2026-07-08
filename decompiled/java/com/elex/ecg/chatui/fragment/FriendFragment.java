package com.elex.ecg.chatui.fragment;

import android.os.Bundle;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;
import androidx.recyclerview.widget.DefaultItemAnimator;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.elex.chatservice.chatui.ChatUIManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.ecg.chatui.activity.ChatActivity;
import com.elex.ecg.chatui.activity.GroupListActivity;
import com.elex.ecg.chatui.activity.NewFriendActivity;
import com.elex.ecg.chatui.activity.ShieldFriendActivity;
import com.elex.ecg.chatui.adapter.FriendAdapter;
import com.elex.ecg.chatui.data.utils.WrapUtils;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.manager.FriendManager;
import com.elex.ecg.chatui.viewmodel.IFriendListView;
import com.elex.ecg.chatui.viewmodel.IFriendView;
import com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem;
import com.elex.ecg.chatui.widget.CustomDividerItemDecoration;
import io.reactivex.SingleObserver;
import io.reactivex.android.schedulers.AndroidSchedulers;
import io.reactivex.disposables.CompositeDisposable;
import io.reactivex.disposables.Disposable;
import io.reactivex.schedulers.Schedulers;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class FriendFragment extends BaseFragment {
    private static final String TAG = "FriendFragment";
    private FriendAdapter mAdapter;
    private CompositeDisposable mDisposable = new CompositeDisposable();
    private TextView mEmptyTip;
    private IFriendListView mFriendList;
    private RecyclerView mRecyclerView;

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    protected void onFragmentCreate(Bundle bundle) {
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    protected void onInitData() {
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        super.onCreateView(layoutInflater, viewGroup, bundle);
        View viewInflate = layoutInflater.inflate(R.layout.ecg_chatui_fragment_friend, viewGroup, false);
        initRecyclerView(viewInflate);
        TextView textView = (TextView) viewInflate.findViewById(R.id.tip_no_friend);
        this.mEmptyTip = textView;
        textView.setText(LanguageManager.getLangKey(LanguageKeys.FRIEND_LIST_EMPTY));
        this.mEmptyTip.setVisibility(8);
        return viewInflate;
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment, androidx.fragment.app.Fragment
    public void onDestroy() {
        super.onDestroy();
        this.mDisposable.dispose();
    }

    private void initRecyclerView(View view) {
        RecyclerView recyclerView = (RecyclerView) view.findViewById(R.id.ecg_chatui_friend_list);
        this.mRecyclerView = recyclerView;
        recyclerView.setLayoutManager(new LinearLayoutManager(getActivity()));
        FriendAdapter friendAdapter = new FriendAdapter();
        this.mAdapter = friendAdapter;
        this.mRecyclerView.setAdapter(friendAdapter);
        this.mAdapter.setOnItemClickListener(new BaseQuickAdapter.OnItemClickListener() { // from class: com.elex.ecg.chatui.fragment.FriendFragment.1
            @Override // com.chad.library.adapter.base.BaseQuickAdapter.OnItemClickListener
            public void onItemClick(BaseQuickAdapter baseQuickAdapter, View view2, int i) {
                Log.d(FriendFragment.TAG, "onItemClick position:" + i);
                IFriendView item = FriendFragment.this.mAdapter.getItem(i);
                if (item.isNewFriend()) {
                    NewFriendActivity.showActivity(FriendFragment.this.getActivity());
                    return;
                }
                if (item.isGroupChat()) {
                    GroupListActivity.showActivity(FriendFragment.this.getActivity());
                } else if (item.isShieldFriend()) {
                    ShieldFriendActivity.showActivity(FriendFragment.this.getActivity());
                } else {
                    ChatActivity.showActivity(FriendFragment.this.getContext(), WrapUtils.wrapConversationId(item.getFriend().getFriendId()), 3);
                }
            }
        });
        this.mRecyclerView.setItemAnimator(new DefaultItemAnimator());
        this.mRecyclerView.addItemDecoration(new CustomDividerItemDecoration(getContext(), 1));
    }

    @Override // com.elex.ecg.chatui.fragment.BaseFragment
    public void onQueryData() {
        Log.d(TAG, "onQueryData");
        FriendManager.getInstance().querySingleFriendList().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new SingleObserver<IFriendListView>() { // from class: com.elex.ecg.chatui.fragment.FriendFragment.2
            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
            }

            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                FriendFragment.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(IFriendListView iFriendListView) {
                FriendFragment.this.updateEmptyTip(iFriendListView);
                FriendFragment.this.updateFriendList(iFriendListView);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateEmptyTip(IFriendListView iFriendListView) {
        if (iFriendListView == null || iFriendListView.getFriendList().size() == 0) {
            this.mEmptyTip.setVisibility(0);
        } else {
            this.mEmptyTip.setVisibility(8);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateFriendList(IFriendListView iFriendListView) {
        Log.d(TAG, "updateFriendList:" + iFriendListView);
        if (iFriendListView == this.mFriendList) {
            return;
        }
        this.mFriendList = iFriendListView;
        ArrayList arrayList = new ArrayList();
        for (IFriendView iFriendView : iFriendListView.getFriendList()) {
            UserInfo user = UserManager.getInstance().getUser(iFriendView.getFriend().getFriendId());
            if (user == null || !user.isAccountDestroy()) {
                arrayList.add(iFriendView);
            }
        }
        this.mAdapter.replaceData(wrap(arrayList));
    }

    private List<IFriendView> wrap(List<IFriendView> list) {
        ArrayList arrayList = new ArrayList((list == null ? 0 : list.size()) + 3);
        arrayList.add(new BaseFriendItem.GroupSpecialItem());
        if (!ChatUIManager.enableChatUIV2()) {
            arrayList.add(new BaseFriendItem.ShieldFriendSpecialItem());
        }
        arrayList.addAll(list);
        return arrayList;
    }

    public static FriendFragment newInstance() {
        return new FriendFragment();
    }
}
