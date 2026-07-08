package com.elex.ecg.chatui.activity;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.text.TextUtils;
import android.util.Log;
import android.view.View;
import androidx.recyclerview.widget.DefaultItemAnimator;
import androidx.recyclerview.widget.GridLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.elex.ecg.chatui.adapter.GroupMemberAdapter;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.manager.GroupManager;
import com.elex.ecg.chatui.viewmodel.IFriendView;
import com.elex.ecg.chatui.viewmodel.IGroupView;
import io.reactivex.SingleObserver;
import io.reactivex.android.schedulers.AndroidSchedulers;
import io.reactivex.disposables.Disposable;
import io.reactivex.schedulers.Schedulers;
import java.util.List;
import skin.support.annotation.Skinable;

/* JADX INFO: loaded from: classes3.dex */
@Skinable
public class GroupMemberActivity extends BaseActivity {
    private static final String ID = "conversation_id";
    private static final String TAG = "GroupMemberActivity";
    private static final String TYPE = "conversation_type";
    private String mConversationId;
    private int mConversationType;
    private GroupMemberAdapter mMemberAdapter;
    private GridLayoutManager mMemberManager;
    private RecyclerView mMemberView;

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initData(Bundle bundle) {
        if (bundle == null) {
            this.mConversationId = getIntent().getStringExtra("conversation_id");
            this.mConversationType = getIntent().getIntExtra("conversation_type", 0);
        } else {
            this.mConversationId = bundle.getString("conversation_id");
            this.mConversationType = bundle.getInt("conversation_type");
        }
        if (TextUtils.isEmpty(this.mConversationId)) {
            finish();
        }
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void createView() {
        setContentView(R.layout.ecg_chatui_activity_group_members);
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initActionbarView() {
        super.initActionbarView();
        this.mActionbar.setTitle(LanguageManager.getLangKey("132515"));
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initView() {
        initMemberRecyclerView();
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initData() {
        GroupManager.getInstance().querySingleGroup(this.mConversationId, this.mConversationType).subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new SingleObserver<IGroupView>() { // from class: com.elex.ecg.chatui.activity.GroupMemberActivity.1
            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
            }

            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                Log.d(GroupMemberActivity.TAG, "onSubscribe");
                GroupMemberActivity.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(IGroupView iGroupView) {
                GroupMemberActivity.this.updateGroup(iGroupView);
            }
        });
    }

    @Override // android.app.Activity
    protected void onSaveInstanceState(Bundle bundle) {
        super.onSaveInstanceState(bundle);
        bundle.putString("conversation_id", this.mConversationId);
        bundle.putInt("conversation_type", this.mConversationType);
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity, android.app.Activity
    protected void onResume() {
        super.onResume();
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity, android.app.Activity
    protected void onPause() {
        super.onPause();
    }

    private void initMemberRecyclerView() {
        this.mMemberView = (RecyclerView) findViewById(R.id.ecg_chatui_group_members_list);
        GridLayoutManager gridLayoutManager = new GridLayoutManager(this, 4);
        this.mMemberManager = gridLayoutManager;
        this.mMemberView.setLayoutManager(gridLayoutManager);
        GroupMemberAdapter groupMemberAdapter = new GroupMemberAdapter();
        this.mMemberAdapter = groupMemberAdapter;
        this.mMemberView.setAdapter(groupMemberAdapter);
        this.mMemberView.setItemAnimator(new DefaultItemAnimator());
        this.mMemberAdapter.setOnItemClickListener(new BaseQuickAdapter.OnItemClickListener() { // from class: com.elex.ecg.chatui.activity.GroupMemberActivity.2
            @Override // com.chad.library.adapter.base.BaseQuickAdapter.OnItemClickListener
            public void onItemClick(BaseQuickAdapter baseQuickAdapter, View view, int i) {
                Log.d(GroupMemberActivity.TAG, "onItemClick position:" + i);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateGroup(IGroupView iGroupView) {
        if (iGroupView == null || iGroupView.getGroup() == null) {
            return;
        }
        updateMemberView(iGroupView);
    }

    private void updateMemberView(IGroupView iGroupView) {
        List<IFriendView> members = iGroupView.getMembers();
        String langKey = LanguageManager.getLangKey(LanguageKey.KEY_ALL_MEMBER);
        if (members != null && !members.isEmpty()) {
            langKey = langKey + "(" + members.size() + ")";
        }
        this.mActionbar.setTitle(langKey);
        this.mMemberAdapter.setNewData(iGroupView.getMembers());
    }

    public static void showActivity(Activity activity, String str, int i) {
        if (activity != null) {
            try {
                if (activity.isFinishing()) {
                    return;
                }
                Intent intent = new Intent(activity, (Class<?>) GroupMemberActivity.class);
                intent.putExtra("conversation_id", str);
                intent.putExtra("conversation_type", i);
                activity.startActivity(intent);
                activity.overridePendingTransition(com.elex.chatservice.R.anim.in_from_right, com.elex.chatservice.R.anim.out_to_left);
            } catch (Exception e) {
                Log.e(TAG, "showActivity", e);
            }
        }
    }
}
