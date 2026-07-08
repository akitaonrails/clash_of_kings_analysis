package com.elex.ecg.chatui.activity;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.text.TextUtils;
import android.util.Log;
import android.view.View;
import android.widget.LinearLayout;
import androidx.recyclerview.widget.DefaultItemAnimator;
import androidx.recyclerview.widget.GridLayoutManager;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.elex.ecg.chatui.adapter.ChatSettingAdapter;
import com.elex.ecg.chatui.adapter.GroupMemberAdapter;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.manager.FriendManager;
import com.elex.ecg.chatui.manager.GroupManager;
import com.elex.ecg.chatui.viewmodel.IFriendView;
import com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem;
import io.reactivex.SingleObserver;
import io.reactivex.android.schedulers.AndroidSchedulers;
import io.reactivex.disposables.Disposable;
import io.reactivex.schedulers.Schedulers;
import java.util.ArrayList;
import java.util.List;
import skin.support.annotation.Skinable;

/* JADX INFO: loaded from: classes3.dex */
@Skinable
public class ChatInfoActivity extends BaseActivity {
    private static final String ID = "conversation_id";
    private static final int REQUEST_CODE_CHOICE_MEMBER = 10000;
    private static final String TAG = "ChatInfoActivity";
    private static final String TYPE = "conversation_type";
    private String mConversationId;
    private int mConversationType;
    private IFriendView mFriendView;
    private GroupMemberAdapter mMemberAdapter;
    private LinearLayout mMemberContainer;
    private GridLayoutManager mMemberManager;
    private RecyclerView mMemberView;
    private ChatSettingAdapter mSettingAdapter;
    private LinearLayout mSettingContainer;
    private LinearLayoutManager mSettingManager;
    private RecyclerView mSettingView;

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
        setContentView(R.layout.ecg_chatui_activity_friend_chat_info);
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initView() {
        initMemberRecyclerView();
        initSettingRecyclerView();
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initActionbarView() {
        super.initActionbarView();
        this.mActionbar.setTitle(LanguageManager.getLangKey(LanguageKey.KEY_CHAT_INFO));
    }

    @Override // android.app.Activity
    protected void onSaveInstanceState(Bundle bundle) {
        super.onSaveInstanceState(bundle);
        bundle.putString("conversation_id", this.mConversationId);
        bundle.putInt("conversation_type", this.mConversationType);
    }

    @Override // android.app.Activity
    protected void onActivityResult(int i, int i2, Intent intent) {
        super.onActivityResult(i, i2, intent);
        if (i == 10000 && i2 == -1) {
            onMemberChoiceResult(intent.getStringArrayListExtra(FriedChoiceActivity.EXTRA_RESULT));
        }
    }

    private void initMemberRecyclerView() {
        this.mMemberContainer = (LinearLayout) findViewById(R.id.ecg_chatui_chat_info_member_container);
        this.mMemberView = (RecyclerView) findViewById(R.id.ecg_chatui_chat_info_member_list);
        GridLayoutManager gridLayoutManager = new GridLayoutManager(this, 4);
        this.mMemberManager = gridLayoutManager;
        this.mMemberView.setLayoutManager(gridLayoutManager);
        GroupMemberAdapter groupMemberAdapter = new GroupMemberAdapter();
        this.mMemberAdapter = groupMemberAdapter;
        this.mMemberView.setAdapter(groupMemberAdapter);
        this.mMemberView.setItemAnimator(new DefaultItemAnimator());
        this.mMemberAdapter.setOnItemClickListener(new BaseQuickAdapter.OnItemClickListener() { // from class: com.elex.ecg.chatui.activity.ChatInfoActivity.1
            @Override // com.chad.library.adapter.base.BaseQuickAdapter.OnItemClickListener
            public void onItemClick(BaseQuickAdapter baseQuickAdapter, View view, int i) {
                Log.d(ChatInfoActivity.TAG, "onItemClick position:" + i);
                IFriendView iFriendView = (IFriendView) baseQuickAdapter.getItem(i);
                if (iFriendView != null && (iFriendView instanceof BaseFriendItem.AddMemberItem)) {
                    ChatInfoActivity.this.showMemberChoiceActivity();
                } else {
                    Log.e(ChatInfoActivity.TAG, "onItemClick itemView or conversation is null!");
                }
            }
        });
    }

    private void initSettingRecyclerView() {
        this.mSettingContainer = (LinearLayout) findViewById(R.id.ecg_chatui_chat_info_setting_container);
        this.mSettingView = (RecyclerView) findViewById(R.id.ecg_chatui_chat_info_setting_list);
        LinearLayoutManager linearLayoutManager = new LinearLayoutManager(this);
        this.mSettingManager = linearLayoutManager;
        this.mSettingView.setLayoutManager(linearLayoutManager);
        ChatSettingAdapter chatSettingAdapter = new ChatSettingAdapter();
        this.mSettingAdapter = chatSettingAdapter;
        this.mSettingView.setAdapter(chatSettingAdapter);
        this.mSettingView.setItemAnimator(new DefaultItemAnimator());
        this.mSettingAdapter.setOnItemClickListener(new BaseQuickAdapter.OnItemClickListener() { // from class: com.elex.ecg.chatui.activity.ChatInfoActivity.2
            @Override // com.chad.library.adapter.base.BaseQuickAdapter.OnItemClickListener
            public void onItemClick(BaseQuickAdapter baseQuickAdapter, View view, int i) {
                Log.d(ChatInfoActivity.TAG, "onItemClick position:" + i);
            }
        });
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    public void initData() {
        Log.d(TAG, "initData");
        FriendManager.getInstance().querySingleFriend(this.mConversationId, this.mConversationType).subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new SingleObserver<IFriendView>() { // from class: com.elex.ecg.chatui.activity.ChatInfoActivity.3
            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
            }

            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                Log.d(ChatInfoActivity.TAG, "onSubscribe");
                ChatInfoActivity.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(IFriendView iFriendView) {
                ChatInfoActivity.this.updateFriend(iFriendView);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateFriend(IFriendView iFriendView) {
        if (iFriendView == null) {
            return;
        }
        this.mFriendView = iFriendView;
        updateMemberView(iFriendView);
        updateSettingView(iFriendView);
    }

    private void updateMemberView(IFriendView iFriendView) {
        this.mMemberContainer.setVisibility(0);
        ArrayList arrayList = new ArrayList(2);
        arrayList.add(iFriendView);
        arrayList.add(new BaseFriendItem.AddMemberItem());
        this.mMemberAdapter.setNewData(arrayList);
    }

    private void updateSettingView(IFriendView iFriendView) {
        if (iFriendView.hasSetting()) {
            this.mSettingContainer.setVisibility(0);
            this.mSettingAdapter.setNewData(iFriendView.getSettings());
        } else {
            this.mSettingContainer.setVisibility(8);
        }
    }

    private void onMemberChoiceResult(List<String> list) {
        Log.d(TAG, "onMemberChoiceResult members");
        if (list == null || list.isEmpty()) {
            return;
        }
        IFriendView iFriendView = this.mFriendView;
        if (iFriendView != null && iFriendView.getFriend() != null) {
            String friendId = this.mFriendView.getFriend().getFriendId();
            if (!TextUtils.isEmpty(friendId)) {
                list.add(friendId);
            }
        }
        Log.d(TAG, "onMemberChoiceResult members:" + list.size());
        GroupManager.getInstance().createGroup(list, 2);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showMemberChoiceActivity() {
        ArrayList arrayList = new ArrayList();
        IFriendView iFriendView = this.mFriendView;
        if (iFriendView != null && iFriendView.getFriend() != null) {
            String friendId = this.mFriendView.getFriend().getFriendId();
            if (!TextUtils.isEmpty(friendId)) {
                arrayList.add(friendId);
            }
        }
        FriedChoiceActivity.showActivityForResult(this, 10000, arrayList);
    }

    public static void showActivity(Activity activity, String str, int i) {
        if (activity != null) {
            try {
                if (activity.isFinishing()) {
                    return;
                }
                Intent intent = new Intent(activity, (Class<?>) ChatInfoActivity.class);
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
