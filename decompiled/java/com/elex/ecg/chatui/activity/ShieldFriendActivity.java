package com.elex.ecg.chatui.activity;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.util.Log;
import android.view.View;
import android.widget.TextView;
import androidx.recyclerview.widget.DefaultItemAnimator;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.ecg.chatui.adapter.FriendAdapter;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.manager.FriendManager;
import com.elex.ecg.chatui.viewmodel.IFriendListView;
import com.elex.ecg.chatui.widget.CustomDividerItemDecoration;
import io.reactivex.SingleObserver;
import io.reactivex.android.schedulers.AndroidSchedulers;
import io.reactivex.disposables.Disposable;
import io.reactivex.functions.Consumer;
import io.reactivex.schedulers.Schedulers;
import skin.support.annotation.Skinable;

/* JADX INFO: loaded from: classes3.dex */
@Skinable
public class ShieldFriendActivity extends BaseActivity {
    private static final String TAG = "ShieldFriendActivity";
    private FriendAdapter mAdapter;
    private TextView mEmptyTip;
    private RecyclerView mRecyclerView;

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initData(Bundle bundle) {
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void createView() {
        setContentView(R.layout.ecg_chatui_activity_shield_friend);
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initActionbarView() {
        super.initActionbarView();
        this.mActionbar.setTitle(LanguageManager.getLangKey(LanguageKey.KEY_SHIELD_LIST));
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initView() {
        RecyclerView recyclerView = (RecyclerView) findViewById(R.id.ecg_chatui_shield_friend_list);
        this.mRecyclerView = recyclerView;
        recyclerView.setLayoutManager(new LinearLayoutManager(this));
        FriendAdapter friendAdapter = new FriendAdapter();
        this.mAdapter = friendAdapter;
        this.mRecyclerView.setAdapter(friendAdapter);
        this.mAdapter.setOnItemClickListener(new BaseQuickAdapter.OnItemClickListener() { // from class: com.elex.ecg.chatui.activity.ShieldFriendActivity.1
            @Override // com.chad.library.adapter.base.BaseQuickAdapter.OnItemClickListener
            public void onItemClick(BaseQuickAdapter baseQuickAdapter, View view, int i) {
                Log.d(ShieldFriendActivity.TAG, "onItemClick");
            }
        });
        this.mRecyclerView.setItemAnimator(new DefaultItemAnimator());
        this.mRecyclerView.addItemDecoration(new CustomDividerItemDecoration(this, 1));
        TextView textView = (TextView) findViewById(R.id.tip_no_shield_user);
        this.mEmptyTip = textView;
        textView.setText(LanguageManager.getLangKey(LanguageKeys.SHIELD_LIST_EMPTY));
        this.mEmptyTip.setVisibility(8);
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    public void initData() {
        Log.d(TAG, "initData");
        this.mDisposable.add(FriendManager.getInstance().getFriendSubject().subscribe(new Consumer<String>() { // from class: com.elex.ecg.chatui.activity.ShieldFriendActivity.2
            @Override // io.reactivex.functions.Consumer
            public void accept(String str) {
                Log.d(ShieldFriendActivity.TAG, "accept");
                ShieldFriendActivity.this.queryData();
            }
        }));
        queryData();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void queryData() {
        Log.d(TAG, "initData");
        FriendManager.getInstance().querySingleShieldFriendList().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribeWith(new SingleObserver<IFriendListView>() { // from class: com.elex.ecg.chatui.activity.ShieldFriendActivity.3
            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
            }

            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                ShieldFriendActivity.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(IFriendListView iFriendListView) {
                ShieldFriendActivity.this.updateRecyclerView(iFriendListView);
                ShieldFriendActivity.this.updateEmptyTip(iFriendListView);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateEmptyTip(IFriendListView iFriendListView) {
        if (iFriendListView == null || iFriendListView.getFriendList().size() == 0) {
            this.mEmptyTip.setVisibility(0);
            this.mRecyclerView.setVisibility(8);
        } else {
            this.mEmptyTip.setVisibility(8);
            this.mRecyclerView.setVisibility(0);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateRecyclerView(IFriendListView iFriendListView) {
        if (iFriendListView == null) {
            return;
        }
        this.mAdapter.setNewData(iFriendListView.getFriendList());
    }

    public static void showActivity(Activity activity) {
        if (activity != null) {
            try {
                if (activity.isFinishing()) {
                    return;
                }
                activity.startActivity(new Intent(activity, (Class<?>) ShieldFriendActivity.class));
                activity.overridePendingTransition(com.elex.chatservice.R.anim.in_from_right, com.elex.chatservice.R.anim.out_to_left);
            } catch (Exception e) {
                Log.e(TAG, "showActivity", e);
            }
        }
    }
}
