package com.elex.ecg.chatui.activity;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.util.Log;
import android.view.View;
import androidx.recyclerview.widget.DefaultItemAnimator;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.elex.ecg.chatui.adapter.GroupListAdapter;
import com.elex.ecg.chatui.data.model.IGroup;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.manager.GroupManager;
import com.elex.ecg.chatui.viewmodel.IGroupListView;
import com.elex.ecg.chatui.viewmodel.IGroupView;
import com.elex.ecg.chatui.widget.CustomDividerItemDecoration;
import io.reactivex.SingleObserver;
import io.reactivex.android.schedulers.AndroidSchedulers;
import io.reactivex.disposables.Disposable;
import io.reactivex.schedulers.Schedulers;
import skin.support.annotation.Skinable;

/* JADX INFO: loaded from: classes3.dex */
@Skinable
public class GroupListActivity extends BaseActivity {
    private static final String TAG = "GroupListActivity";
    private GroupListAdapter mAdapter;
    private IGroupListView mGroupList;
    private RecyclerView mRecyclerView;

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initData(Bundle bundle) {
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void createView() {
        setContentView(R.layout.ecg_chatui_activity_new_friend);
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initActionbarView() {
        super.initActionbarView();
        this.mActionbar.setTitle(LanguageManager.getLangKey("132515"));
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void onBack() {
        ChatFriendActivity.showActivity(this);
        super.onBack();
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initView() {
        RecyclerView recyclerView = (RecyclerView) findViewById(R.id.ecg_chatui_new_friend_list);
        this.mRecyclerView = recyclerView;
        recyclerView.setLayoutManager(new LinearLayoutManager(this));
        GroupListAdapter groupListAdapter = new GroupListAdapter();
        this.mAdapter = groupListAdapter;
        this.mRecyclerView.setAdapter(groupListAdapter);
        this.mAdapter.setOnItemClickListener(new BaseQuickAdapter.OnItemClickListener() { // from class: com.elex.ecg.chatui.activity.GroupListActivity.1
            @Override // com.chad.library.adapter.base.BaseQuickAdapter.OnItemClickListener
            public void onItemClick(BaseQuickAdapter baseQuickAdapter, View view, int i) {
                Log.d(GroupListActivity.TAG, "onItemClick");
                IGroupView item = GroupListActivity.this.mAdapter.getItem(i);
                if (item == null || item.getGroup() == null) {
                    return;
                }
                IGroup group = item.getGroup();
                GroupListActivity.this.showChatActivity(group.getGroupId(), group.getType());
            }
        });
        this.mRecyclerView.setItemAnimator(new DefaultItemAnimator());
        this.mRecyclerView.addItemDecoration(new CustomDividerItemDecoration(this, 1));
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    public void initData() {
        Log.d(TAG, "initData");
        GroupManager.getInstance().querySingleGroupList().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribeWith(new SingleObserver<IGroupListView>() { // from class: com.elex.ecg.chatui.activity.GroupListActivity.2
            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
            }

            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                GroupListActivity.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(IGroupListView iGroupListView) {
                GroupListActivity.this.updateGroupList(iGroupListView);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateGroupList(IGroupListView iGroupListView) {
        Log.d(TAG, "updateGroupList:" + iGroupListView.getGroupList().size());
        if (iGroupListView == this.mGroupList) {
            return;
        }
        this.mGroupList = iGroupListView;
        this.mAdapter.replaceData(iGroupListView.getGroupList());
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showChatActivity(String str, int i) {
        ChatActivity.showActivity(this, str, i != 1 ? i == 2 ? 6 : i == 5 ? 7 : 4 : 5);
    }

    public static void showActivity(Activity activity) {
        if (activity != null) {
            try {
                if (activity.isFinishing()) {
                    return;
                }
                Intent intent = new Intent(activity, (Class<?>) GroupListActivity.class);
                intent.addFlags(131072);
                activity.startActivity(intent);
                activity.overridePendingTransition(com.elex.chatservice.R.anim.in_from_right, com.elex.chatservice.R.anim.out_to_left);
            } catch (Exception e) {
                Log.e(TAG, "showActivity", e);
            }
        }
    }
}
