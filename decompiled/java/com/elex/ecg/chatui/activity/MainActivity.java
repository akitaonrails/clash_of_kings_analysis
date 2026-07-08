package com.elex.ecg.chatui.activity;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.text.TextUtils;
import android.util.Log;
import android.view.View;
import androidx.fragment.app.Fragment;
import androidx.fragment.app.FragmentTransaction;
import com.elex.chatservice.chatui.ChatUIManager;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.ecg.chatui.developer.DeveloperClick;
import com.elex.ecg.chatui.fragment.ConversationFragment;
import com.elex.ecg.chatui.fragment.FriendFragment;
import com.elex.ecg.chatui.fragment.ProfileFragment;
import com.elex.ecg.chatui.fragment.TimeLineFragment;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.manager.GroupManager;
import com.elex.ecg.chatui.widget.Actionbar;
import com.elex.ecg.chatui.widget.BottomNavigation;
import io.reactivex.android.schedulers.AndroidSchedulers;
import io.reactivex.disposables.CompositeDisposable;
import io.reactivex.functions.Consumer;
import io.reactivex.schedulers.Schedulers;
import java.util.List;
import java.util.Map;
import skin.support.annotation.Skinable;

/* JADX INFO: loaded from: classes3.dex */
@Skinable
public class MainActivity extends BaseFragmentActivity implements View.OnClickListener {
    private static final String CURRENT_TAG = "current_tab";
    private static final int REQUEST_CODE_CHOICE_MEMBER = 10000;
    private static final int TAB_CONVERSATION = 0;
    private static final int TAB_FRIEND = 1;
    private static final int TAB_PROFILE = 3;
    private static final int TAB_TIMELINE = 2;
    private static final String TAG = "MainActivity";
    private Actionbar mActionbar;
    private int mCurrentTab = 0;
    protected CompositeDisposable mDisposable;
    private Fragment[] mFragments;
    private BottomNavigation mNavigationView;

    @Override // com.elex.ecg.chatui.activity.BaseFragmentActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        setContentView(R.layout.ecg_chatui_activity_main);
        initFragment(bundle);
        initView();
        onNavigationSelect(this.mCurrentTab);
        MaskWordManager.showDialog(this);
    }

    @Override // androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onSaveInstanceState(Bundle bundle) {
        super.onSaveInstanceState(bundle);
        bundle.putInt(CURRENT_TAG, this.mCurrentTab);
    }

    @Override // com.elex.ecg.chatui.activity.BaseFragmentActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onResume() {
        super.onResume();
        initDisposable();
    }

    @Override // androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onPause() {
        super.onPause();
        clearDisposable();
    }

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    public void onActivityResult(int i, int i2, Intent intent) {
        super.onActivityResult(i, i2, intent);
        if (i == 10000 && i2 == -1) {
            onMemberChoiceResult(intent.getStringArrayListExtra(FriedChoiceActivity.EXTRA_RESULT));
        }
    }

    private void initDisposable() {
        clearDisposable();
        CompositeDisposable compositeDisposable = new CompositeDisposable();
        this.mDisposable = compositeDisposable;
        compositeDisposable.add(GroupManager.getInstance().getGroupSubject().subscribeOn(Schedulers.io()).observeOn(AndroidSchedulers.mainThread()).subscribe(new Consumer<Map<String, String>>() { // from class: com.elex.ecg.chatui.activity.MainActivity.1
            @Override // io.reactivex.functions.Consumer
            public void accept(Map<String, String> map) {
                MainActivity.this.onHandleGroupAction(map);
            }
        }));
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onHandleGroupAction(Map<String, String> map) {
        try {
            if (this.mCurrentTab == 0 && map != null && !map.isEmpty()) {
                String str = map.get(GroupManager.GROUP_ARG_ID);
                String str2 = map.get(GroupManager.ACTION_NAME);
                if (!TextUtils.isEmpty(str) && GroupManager.ACTION_GROUP_CREATE.equals(str2)) {
                    if (GroupManager.getInstance().isCurrentCreator(map.get(GroupManager.GROUP_ARG_CREATOR))) {
                        Log.d(TAG, "onHandleGroupAction groupId:" + str + ", action:" + str2);
                        ChatActivity.showActivity(this, str, Integer.parseInt(map.get(GroupManager.GROUP_ARG_TYPE)));
                    }
                }
            }
        } catch (Exception e) {
            Log.e(TAG, "onHandleGroupAction", e);
        }
    }

    private void clearDisposable() {
        CompositeDisposable compositeDisposable = this.mDisposable;
        if (compositeDisposable == null || compositeDisposable.isDisposed()) {
            return;
        }
        this.mDisposable.dispose();
    }

    private void initFragment(Bundle bundle) {
        if (bundle == null) {
            ConversationFragment conversationFragmentNewInstance = ConversationFragment.newInstance();
            FriendFragment friendFragmentNewInstance = FriendFragment.newInstance();
            TimeLineFragment timeLineFragmentNewInstance = TimeLineFragment.newInstance();
            ProfileFragment profileFragmentNewInstance = ProfileFragment.newInstance();
            getSupportFragmentManager().beginTransaction().add(R.id.ecg_chatui_fragment_container, conversationFragmentNewInstance, ConversationFragment.class.getName()).add(R.id.ecg_chatui_fragment_container, friendFragmentNewInstance, FriendFragment.class.getName()).add(R.id.ecg_chatui_fragment_container, timeLineFragmentNewInstance, TimeLineFragment.class.getName()).add(R.id.ecg_chatui_fragment_container, profileFragmentNewInstance, ProfileFragment.class.getName()).hide(conversationFragmentNewInstance).hide(friendFragmentNewInstance).hide(timeLineFragmentNewInstance).hide(profileFragmentNewInstance).commit();
            this.mFragments = new Fragment[]{conversationFragmentNewInstance, friendFragmentNewInstance, timeLineFragmentNewInstance, profileFragmentNewInstance};
            this.mCurrentTab = 0;
            return;
        }
        this.mFragments = new Fragment[]{getSupportFragmentManager().findFragmentByTag(ConversationFragment.class.getName()), getSupportFragmentManager().findFragmentByTag(FriendFragment.class.getName()), getSupportFragmentManager().findFragmentByTag(TimeLineFragment.class.getName()), getSupportFragmentManager().findFragmentByTag(ProfileFragment.class.getName())};
        this.mCurrentTab = bundle.getInt(CURRENT_TAG, 0);
    }

    private void initView() {
        Actionbar actionbar = (Actionbar) findViewById(R.id.ecg_chatui_actionbar);
        this.mActionbar = actionbar;
        actionbar.setOnClickListener(this);
        BottomNavigation bottomNavigation = (BottomNavigation) findViewById(R.id.ecg_chatui_bottombar);
        this.mNavigationView = bottomNavigation;
        bottomNavigation.setEnable(ChatUIManager.isMessageEnable(), ChatUIManager.isFriendEnable(), ChatUIManager.isTimeLineEnable(), ChatUIManager.isProfileEnable());
        this.mNavigationView.setNavigationListener(new BottomNavigation.NavigationListener() { // from class: com.elex.ecg.chatui.activity.MainActivity.2
            @Override // com.elex.ecg.chatui.widget.BottomNavigation.NavigationListener
            public void onNavigationSelect(int i) {
                MainActivity.this.onNavigationSelect(i);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onNavigationSelect(int i) {
        Log.d(TAG, "onNavigationSelect navigation: " + i);
        this.mCurrentTab = i;
        FragmentTransaction fragmentTransactionBeginTransaction = getSupportFragmentManager().beginTransaction();
        int i2 = 0;
        while (true) {
            Fragment[] fragmentArr = this.mFragments;
            if (i2 < fragmentArr.length) {
                if (i2 == this.mCurrentTab) {
                    fragmentTransactionBeginTransaction.show(fragmentArr[i2]);
                } else {
                    fragmentTransactionBeginTransaction.hide(fragmentArr[i2]);
                }
                i2++;
            } else {
                fragmentTransactionBeginTransaction.commit();
                setActionbar();
                return;
            }
        }
    }

    private void setActionbar() {
        int i = this.mCurrentTab;
        if (i == 0) {
            if (ChatUIManager.enableChatTitleDialog()) {
                this.mActionbar.setTitle(LanguageManager.getLangKey("164322"));
            } else {
                this.mActionbar.setTitle(LanguageManager.getLangKey(LanguageKey.KEY_MESSAGE));
            }
            this.mActionbar.setAddEnable(ChatUIManager.isGroupEnable());
            this.mActionbar.setOnDeveloperClick(new DeveloperClick());
            return;
        }
        if (i == 1) {
            this.mActionbar.setTitle(LanguageManager.getLangKey(LanguageKey.KEY_FRIEND));
            this.mActionbar.setAddEnable(false);
        } else if (i == 2) {
            this.mActionbar.setTitle(LanguageManager.getLangKey(LanguageKey.KEY_TIMELINE));
            this.mActionbar.setAddEnable(false);
        } else if (i == 3) {
            this.mActionbar.setTitle(LanguageManager.getLangKey(LanguageKey.KEY_PROFILE));
            this.mActionbar.setAddEnable(false);
        }
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        if (view.getId() == R.id.ecg_chatui_actionbar_add) {
            onAddClick();
        } else if (view.getId() == R.id.ecg_chatui_actionbar_back) {
            onBack();
        } else if (view.getId() == R.id.ecg_chatui_actionbar_close) {
            onClose();
        }
    }

    private void onAddClick() {
        if (this.mCurrentTab == 0) {
            startGroupMemberChoice();
        }
    }

    public void updateUnreadCount(int i) {
        this.mNavigationView.setUnreadCount(i);
    }

    public void startGroupMemberChoice() {
        FriedChoiceActivity.showActivityForResult(this, 10000);
    }

    private void onMemberChoiceResult(List<String> list) {
        Log.d(TAG, "onMemberChoiceResult members:" + list.size());
        GroupManager.getInstance().createGroup(list, 1);
    }

    public static void showActivity(Activity activity) {
        if (activity != null) {
            try {
                if (activity.isFinishing()) {
                    return;
                }
                Intent intent = new Intent(activity, (Class<?>) MainActivity.class);
                intent.addFlags(603979776);
                activity.startActivity(intent);
                activity.overridePendingTransition(com.elex.chatservice.R.anim.in_from_right, com.elex.chatservice.R.anim.out_to_left);
            } catch (Exception e) {
                Log.e(TAG, "showActivity", e);
            }
        }
    }
}
