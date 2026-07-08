package com.elex.ecg.chatui.activity;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.DialogInterface;
import android.content.Intent;
import android.os.Bundle;
import android.text.TextUtils;
import android.util.Log;
import android.view.View;
import android.widget.EditText;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;
import androidx.recyclerview.widget.DefaultItemAnimator;
import androidx.recyclerview.widget.GridLayoutManager;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import com.chad.library.adapter.base.BaseQuickAdapter;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.ecg.chatui.adapter.ChatSettingAdapter;
import com.elex.ecg.chatui.adapter.GroupMemberAdapter;
import com.elex.ecg.chatui.helper.ChatUIHelper;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.manager.GroupManager;
import com.elex.ecg.chatui.viewmodel.IFriendView;
import com.elex.ecg.chatui.viewmodel.IGroupView;
import com.elex.ecg.chatui.viewmodel.impl.friend.BaseFriendItem;
import com.elex.ecg.chatui.viewmodel.impl.friend.FriendItem;
import com.elex.ecg.chatui.widget.AvatarView;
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
public class GroupChatInfoActivity extends BaseActivity {
    private static final String ID = "conversation_id";
    private static final int MAX_MEMBER = 16;
    private static final int REQUEST_CODE_CHOICE_MEMBER = 10000;
    private static final String TAG = "GroupChatInfoActivity";
    private static final String TYPE = "conversation_type";
    private boolean isKickShow = false;
    private TextView mAllMemberView;
    private AvatarView mAvatarView;
    private String mConversationId;
    private int mConversationType;
    private ImageView mEditNameButton;
    private LinearLayout mEditNameContainer;
    private TextView mEditNameTitleView;
    private TextView mEditNameView;
    private IGroupView mGroupView;
    private GroupMemberAdapter mMemberAdapter;
    private LinearLayout mMemberContainer;
    private GridLayoutManager mMemberManager;
    private RecyclerView mMemberView;
    private TextView mNameView;
    private LinearLayout mQuitContainer;
    private TextView mQuitView;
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
        setContentView(R.layout.ecg_chatui_activity_group_chat_info);
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initActionbarView() {
        super.initActionbarView();
        this.mActionbar.setTitle(LanguageManager.getLangKey(LanguageKey.KEY_CHAT_INFO));
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initView() {
        initAvatarAndNameView();
        initMemberRecyclerView();
        initEditNameView();
        initSettingRecyclerView();
        initQuitView();
    }

    @Override // com.elex.ecg.chatui.activity.BaseActivity
    protected void initData() {
        Log.d(TAG, "initData");
        this.mDisposable.add(GroupManager.getInstance().getGroupSubject().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new Consumer<Map<String, String>>() { // from class: com.elex.ecg.chatui.activity.GroupChatInfoActivity.1
            @Override // io.reactivex.functions.Consumer
            public void accept(Map<String, String> map) {
                GroupChatInfoActivity.this.onHandleGroupAction(map);
            }
        }));
        queryData();
    }

    private void queryData() {
        Log.d(TAG, "queryData");
        GroupManager.getInstance().querySingleGroup(this.mConversationId, this.mConversationType).subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new SingleObserver<IGroupView>() { // from class: com.elex.ecg.chatui.activity.GroupChatInfoActivity.2
            @Override // io.reactivex.SingleObserver
            public void onError(Throwable th) {
            }

            @Override // io.reactivex.SingleObserver
            public void onSubscribe(Disposable disposable) {
                Log.d(GroupChatInfoActivity.TAG, "onSubscribe");
                GroupChatInfoActivity.this.mDisposable.add(disposable);
            }

            @Override // io.reactivex.SingleObserver
            public void onSuccess(IGroupView iGroupView) {
                GroupChatInfoActivity.this.updateGroup(iGroupView);
            }
        });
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

    private void initAvatarAndNameView() {
        this.mAvatarView = (AvatarView) findViewById(R.id.ecg_chatui_avater_container);
        this.mNameView = (TextView) findViewById(R.id.ecg_chatui_chat_group_name);
    }

    private void initMemberRecyclerView() {
        this.mMemberContainer = (LinearLayout) findViewById(R.id.ecg_chatui_chat_group_member_container);
        this.mMemberView = (RecyclerView) findViewById(R.id.ecg_chatui_chat_group_member_list);
        GridLayoutManager gridLayoutManager = new GridLayoutManager(this, 4);
        this.mMemberManager = gridLayoutManager;
        this.mMemberView.setLayoutManager(gridLayoutManager);
        GroupMemberAdapter groupMemberAdapter = new GroupMemberAdapter();
        this.mMemberAdapter = groupMemberAdapter;
        this.mMemberView.setAdapter(groupMemberAdapter);
        this.mMemberView.setItemAnimator(new DefaultItemAnimator());
        this.mMemberAdapter.setOnKickClickListener(new GroupMemberAdapter.OnKickClickListener() { // from class: com.elex.ecg.chatui.activity.GroupChatInfoActivity.3
            @Override // com.elex.ecg.chatui.adapter.GroupMemberAdapter.OnKickClickListener
            public void onKickClick(String str) {
                if (GroupChatInfoActivity.this.mGroupView == null || TextUtils.isEmpty(str)) {
                    return;
                }
                ArrayList arrayList = new ArrayList();
                arrayList.add(str);
                GroupChatInfoActivity.this.mGroupView.kickMembers(arrayList);
            }
        });
        this.mMemberAdapter.setOnItemClickListener(new BaseQuickAdapter.OnItemClickListener() { // from class: com.elex.ecg.chatui.activity.GroupChatInfoActivity.4
            @Override // com.chad.library.adapter.base.BaseQuickAdapter.OnItemClickListener
            public void onItemClick(BaseQuickAdapter baseQuickAdapter, View view, int i) {
                Log.d(GroupChatInfoActivity.TAG, "onItemClick position:" + i);
                IFriendView iFriendView = (IFriendView) baseQuickAdapter.getItem(i);
                if (iFriendView != null && (iFriendView instanceof BaseFriendItem.AddMemberItem)) {
                    GroupChatInfoActivity.this.showMemberChoiceActivity();
                    return;
                }
                if (iFriendView != null && (iFriendView instanceof BaseFriendItem.KickMemberItem)) {
                    BaseFriendItem.KickMemberItem kickMemberItem = (BaseFriendItem.KickMemberItem) iFriendView;
                    kickMemberItem.updateKickState();
                    GroupChatInfoActivity.this.isKickShow = kickMemberItem.isKickState();
                    GroupChatInfoActivity groupChatInfoActivity = GroupChatInfoActivity.this;
                    groupChatInfoActivity.updateRvKickState(groupChatInfoActivity.isKickShow);
                    return;
                }
                Log.e(GroupChatInfoActivity.TAG, "onItemClick itemView or conversation is null!");
            }
        });
        TextView textView = (TextView) findViewById(R.id.ecg_chatui_chat_group_member_expand);
        this.mAllMemberView = textView;
        textView.setText(LanguageManager.getLangKey(LanguageKey.KEY_ALL_MEMBER));
        this.mAllMemberView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.activity.GroupChatInfoActivity.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                Log.d(GroupChatInfoActivity.TAG, "onClick");
                GroupChatInfoActivity groupChatInfoActivity = GroupChatInfoActivity.this;
                GroupMemberActivity.showActivity(groupChatInfoActivity, groupChatInfoActivity.mConversationId, GroupChatInfoActivity.this.mConversationType);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateRvKickState(boolean z) {
        GroupMemberAdapter groupMemberAdapter = this.mMemberAdapter;
        if (groupMemberAdapter != null) {
            for (IFriendView iFriendView : groupMemberAdapter.getData()) {
                if (iFriendView instanceof BaseFriendItem.AddMemberItem) {
                    ((BaseFriendItem.AddMemberItem) iFriendView).kickState = 0;
                } else if (iFriendView instanceof FriendItem) {
                    ((FriendItem) iFriendView).kickState = z ? 1 : 0;
                } else if (iFriendView instanceof BaseFriendItem.KickMemberItem) {
                    ((BaseFriendItem.KickMemberItem) iFriendView).kickState = z ? 1 : 0;
                }
            }
            this.mMemberAdapter.notifyDataSetChanged();
        }
    }

    private void initSettingRecyclerView() {
        this.mSettingContainer = (LinearLayout) findViewById(R.id.ecg_chatui_chat_group_setting_container);
        this.mSettingView = (RecyclerView) findViewById(R.id.ecg_chatui_chat_group_setting_list);
        LinearLayoutManager linearLayoutManager = new LinearLayoutManager(this);
        this.mSettingManager = linearLayoutManager;
        this.mSettingView.setLayoutManager(linearLayoutManager);
        ChatSettingAdapter chatSettingAdapter = new ChatSettingAdapter();
        this.mSettingAdapter = chatSettingAdapter;
        this.mSettingView.setAdapter(chatSettingAdapter);
        this.mSettingView.setItemAnimator(new DefaultItemAnimator());
        this.mSettingAdapter.setOnItemClickListener(new BaseQuickAdapter.OnItemClickListener() { // from class: com.elex.ecg.chatui.activity.GroupChatInfoActivity.6
            @Override // com.chad.library.adapter.base.BaseQuickAdapter.OnItemClickListener
            public void onItemClick(BaseQuickAdapter baseQuickAdapter, View view, int i) {
                Log.d(GroupChatInfoActivity.TAG, "onItemClick position:" + i);
            }
        });
    }

    private void initEditNameView() {
        this.mEditNameContainer = (LinearLayout) findViewById(R.id.ecg_chatui_chat_group_name_container);
        this.mEditNameTitleView = (TextView) findViewById(R.id.ecg_chatui_chat_eidt_name_title);
        this.mEditNameView = (TextView) findViewById(R.id.ecg_chatui_chat_eidt_name_content);
        this.mEditNameButton = (ImageView) findViewById(R.id.ecg_chatui_chat_eidt_name_button);
        this.mEditNameTitleView.setText(LanguageManager.getLangKey(LanguageKey.KEY_NAME));
        this.mEditNameView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.activity.GroupChatInfoActivity.7
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                GroupChatInfoActivity.this.showRenameGroupDialog();
            }
        });
        this.mEditNameButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.activity.GroupChatInfoActivity.8
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                GroupChatInfoActivity.this.showRenameGroupDialog();
            }
        });
    }

    private void initQuitView() {
        this.mQuitContainer = (LinearLayout) findViewById(R.id.ecg_chatuichat_group_quit_button_container);
        TextView textView = (TextView) findViewById(R.id.ecg_chatuichat_group_quit_button);
        this.mQuitView = textView;
        textView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.activity.GroupChatInfoActivity.9
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                GroupChatInfoActivity.this.showQuitGroupDialog();
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateGroup(IGroupView iGroupView) {
        if (iGroupView == null || iGroupView.getGroup() == null) {
            return;
        }
        this.mGroupView = iGroupView;
        updateTitleView(iGroupView);
        updateMemberView(iGroupView);
        updateRenameGroupView(iGroupView);
        updateSettingView(iGroupView);
        updateQuitView(iGroupView);
    }

    private void updateTitleView(IGroupView iGroupView) {
        this.mNameView.setText(iGroupView.getTitle());
        iGroupView.setAvatar(this.mAvatarView);
    }

    private void updateMemberView(IGroupView iGroupView) {
        if (iGroupView.hasMember()) {
            this.mMemberContainer.setVisibility(0);
            List<IFriendView> members = iGroupView.getMembers();
            int i = iGroupView.addMemberEnable() ? 15 : 16;
            boolean z = members.size() > i;
            ArrayList<IFriendView> arrayList = new ArrayList(16);
            arrayList.addAll(members.subList(0, Math.min(members.size(), i)));
            if (iGroupView.addMemberEnable()) {
                arrayList.add(new BaseFriendItem.AddMemberItem());
            }
            if (SwitchManager.isDisable(Constant.ECG_CHAT_GROUP_MANAGER_KICK_DISABLE) && iGroupView.getGroup().kickEnable()) {
                BaseFriendItem.KickMemberItem kickMemberItem = new BaseFriendItem.KickMemberItem();
                kickMemberItem.kickState = this.isKickShow ? 1 : 0;
                arrayList.add(kickMemberItem);
            }
            ArrayList arrayList2 = new ArrayList();
            for (IFriendView iFriendView : arrayList) {
                if (iFriendView != null && iFriendView.getFriend() != null) {
                    if (SwitchManager.isDisable(Constant.ECG_CHAT_GROUP_MANAGER_KICK_DISABLE)) {
                        if (iFriendView instanceof BaseFriendItem.AddMemberItem) {
                            ((BaseFriendItem.AddMemberItem) iFriendView).kickState = 0;
                        } else if (iFriendView instanceof FriendItem) {
                            ((FriendItem) iFriendView).kickState = this.isKickShow ? 1 : 0;
                        } else if (iFriendView instanceof BaseFriendItem.KickMemberItem) {
                            ((BaseFriendItem.KickMemberItem) iFriendView).kickState = this.isKickShow ? 1 : 0;
                        }
                    }
                    UserInfo user = UserManager.getInstance().getUser(iFriendView.getFriend().getFriendId());
                    if (user == null || !user.isAccountDestroy()) {
                    }
                }
                arrayList2.add(iFriendView);
            }
            this.mMemberAdapter.setNewData(arrayList2);
            this.mAllMemberView.setVisibility(z ? 0 : 8);
            return;
        }
        this.mMemberContainer.setVisibility(8);
    }

    private void updateRenameGroupView(IGroupView iGroupView) {
        if (iGroupView.renameEnable()) {
            this.mEditNameContainer.setVisibility(0);
            this.mEditNameView.setText(iGroupView.getTitle());
        } else {
            this.mEditNameContainer.setVisibility(8);
        }
    }

    private void updateRenameGroupView(String str) {
        this.mNameView.setText(str);
        this.mEditNameContainer.setVisibility(0);
        this.mEditNameView.setText(str);
    }

    private void updateSettingView(IGroupView iGroupView) {
        if (iGroupView.hasSetting()) {
            this.mSettingContainer.setVisibility(0);
            this.mSettingAdapter.setNewData(iGroupView.getSettings());
        } else {
            this.mSettingContainer.setVisibility(8);
        }
    }

    private void updateQuitView(IGroupView iGroupView) {
        if (iGroupView.quiteEnable()) {
            this.mQuitContainer.setVisibility(0);
            this.mQuitView.setText(LanguageManager.getLangKey("105344"));
        } else {
            this.mQuitView.setVisibility(8);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showRenameGroupDialog() {
        Log.d(TAG, "showRenameGroupDialog");
        AlertDialog.Builder builder = new AlertDialog.Builder(this);
        builder.setTitle(LanguageManager.getLangKey(LanguageKey.KEY_RENAME));
        final EditText editText = new EditText(this);
        editText.setInputType(1);
        builder.setView(editText);
        builder.setPositiveButton(LanguageManager.getLangKey("confirm"), new DialogInterface.OnClickListener() { // from class: com.elex.ecg.chatui.activity.GroupChatInfoActivity.10
            @Override // android.content.DialogInterface.OnClickListener
            public void onClick(DialogInterface dialogInterface, int i) {
                GroupChatInfoActivity.this.renameGroup(editText.getText().toString());
                dialogInterface.dismiss();
            }
        });
        builder.setNegativeButton(LanguageManager.getLangKey("cancel_btn_label"), new DialogInterface.OnClickListener() { // from class: com.elex.ecg.chatui.activity.GroupChatInfoActivity.11
            @Override // android.content.DialogInterface.OnClickListener
            public void onClick(DialogInterface dialogInterface, int i) {
                dialogInterface.cancel();
            }
        });
        builder.show();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void renameGroup(String str) {
        Log.d(TAG, "renameGroup name:" + str);
        IGroupView iGroupView = this.mGroupView;
        if (iGroupView != null) {
            iGroupView.renameGroup(str);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showQuitGroupDialog() {
        Log.d(TAG, "showQuitGroupDialog");
        AlertDialog.Builder builder = new AlertDialog.Builder(this);
        builder.setTitle(LanguageManager.getLangKey("105350"));
        builder.setPositiveButton(LanguageManager.getLangKey("confirm"), new DialogInterface.OnClickListener() { // from class: com.elex.ecg.chatui.activity.GroupChatInfoActivity.12
            @Override // android.content.DialogInterface.OnClickListener
            public void onClick(DialogInterface dialogInterface, int i) {
                GroupChatInfoActivity.this.quitGroup();
                dialogInterface.dismiss();
            }
        });
        builder.setNegativeButton(LanguageManager.getLangKey("cancel_btn_label"), new DialogInterface.OnClickListener() { // from class: com.elex.ecg.chatui.activity.GroupChatInfoActivity.13
            @Override // android.content.DialogInterface.OnClickListener
            public void onClick(DialogInterface dialogInterface, int i) {
                dialogInterface.cancel();
            }
        });
        builder.show();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void quitGroup() {
        Log.d(TAG, "quitGroup");
        IGroupView iGroupView = this.mGroupView;
        if (iGroupView != null) {
            iGroupView.quiteGroup();
        }
    }

    private void onMemberChoiceResult(List<String> list) {
        Log.d(TAG, "onMemberChoiceResult members:" + list.size());
        IGroupView iGroupView = this.mGroupView;
        if (iGroupView != null) {
            iGroupView.addMembers(list);
        }
    }

    private boolean checkGroupMap(Map<String, String> map) {
        if (map == null || map.isEmpty()) {
            return false;
        }
        String str = map.get(GroupManager.GROUP_ARG_ID);
        if (TextUtils.isEmpty(str)) {
            return false;
        }
        return str.equals(this.mConversationId);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onHandleGroupAction(Map<String, String> map) {
        if (checkGroupMap(map)) {
            String str = map.get(GroupManager.GROUP_ARG_ID);
            String str2 = map.get(GroupManager.ACTION_NAME);
            Log.d(TAG, "onHandleGroupAction groupId:" + str + ", action:" + str2);
            if (GroupManager.ACTION_GROUP_RENAME.equals(str2)) {
                updateRenameGroupView(map.get(GroupManager.GROUP_ARG_NAME));
                return;
            }
            if (GroupManager.ACTION_GROUP_INVITE.equals(str2)) {
                queryData();
                return;
            }
            if (GroupManager.ACTION_GROUP_QUIT.equals(str2)) {
                Intent intent = new Intent();
                intent.putExtra(ChatActivity.FLAG_FINISH, true);
                setResult(-1, intent);
                finish();
                return;
            }
            if (GroupManager.ACTION_GROUP_KICK.equals(str2)) {
                if (ChatUIHelper.isCurrentUser(map.get(GroupManager.GROUP_ARG_MEMBERS))) {
                    Intent intent2 = new Intent();
                    intent2.putExtra(ChatActivity.FLAG_FINISH, true);
                    setResult(-1, intent2);
                    finish();
                    return;
                }
                queryData();
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showMemberChoiceActivity() {
        ArrayList arrayList = new ArrayList();
        IGroupView iGroupView = this.mGroupView;
        if (iGroupView != null && iGroupView.getMembers() != null) {
            for (IFriendView iFriendView : this.mGroupView.getMembers()) {
                if (iFriendView != null && iFriendView.getFriend() != null) {
                    String friendId = iFriendView.getFriend().getFriendId();
                    if (!TextUtils.isEmpty(friendId)) {
                        arrayList.add(friendId);
                    }
                }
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
                Intent intent = new Intent(activity, (Class<?>) GroupChatInfoActivity.class);
                intent.addFlags(131072);
                intent.putExtra("conversation_id", str);
                intent.putExtra("conversation_type", i);
                activity.startActivity(intent);
                activity.overridePendingTransition(com.elex.chatservice.R.anim.in_from_right, com.elex.chatservice.R.anim.out_to_left);
            } catch (Exception e) {
                Log.e(TAG, "showActivity", e);
            }
        }
    }

    public static void showActivityForResult(Activity activity, String str, int i, int i2) {
        if (activity != null) {
            try {
                if (activity.isFinishing()) {
                    return;
                }
                Intent intent = new Intent(activity, (Class<?>) GroupChatInfoActivity.class);
                intent.addFlags(131072);
                intent.putExtra("conversation_id", str);
                intent.putExtra("conversation_type", i);
                activity.startActivityForResult(intent, i2);
                activity.overridePendingTransition(com.elex.chatservice.R.anim.in_from_right, com.elex.chatservice.R.anim.out_to_left);
            } catch (Exception e) {
                Log.e(TAG, "showActivity", e);
            }
        }
    }
}
