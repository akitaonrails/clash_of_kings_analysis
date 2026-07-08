package com.elex.ecg.chatui.activity;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.util.Log;
import android.view.View;
import com.elex.ecg.chatui.fragment.FriendFragment;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.widget.Actionbar;
import skin.support.annotation.Skinable;

/* JADX INFO: loaded from: classes3.dex */
@Skinable
public class ChatFriendActivity extends BaseFragmentActivity implements View.OnClickListener {
    private static final String TAG = "ChatFriendActivity";
    private Actionbar mActionbar;

    @Override // com.elex.ecg.chatui.activity.BaseFragmentActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        setContentView(R.layout.ecg_chatui_activity_friends);
        initFragment(bundle);
        initView();
    }

    @Override // androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onSaveInstanceState(Bundle bundle) {
        super.onSaveInstanceState(bundle);
    }

    @Override // com.elex.ecg.chatui.activity.BaseFragmentActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onResume() {
        super.onResume();
    }

    @Override // androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onPause() {
        super.onPause();
    }

    private void initFragment(Bundle bundle) {
        if (bundle == null) {
            getSupportFragmentManager().beginTransaction().add(R.id.ecg_chatui_fragment_container, FriendFragment.newInstance(), FriendFragment.class.getName()).commit();
        } else {
            getSupportFragmentManager().findFragmentByTag(FriendFragment.class.getName());
        }
    }

    private void initView() {
        Actionbar actionbar = (Actionbar) findViewById(R.id.ecg_chatui_actionbar);
        this.mActionbar = actionbar;
        actionbar.setTitle(LanguageManager.getLangKey(LanguageKey.KEY_FRIEND));
        this.mActionbar.setAddEnable(false);
        this.mActionbar.setOnClickListener(this);
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        if (view.getId() == R.id.ecg_chatui_actionbar_back) {
            onBack();
        } else if (view.getId() == R.id.ecg_chatui_actionbar_close) {
            onClose();
        }
    }

    @Override // com.elex.ecg.chatui.activity.BaseFragmentActivity
    protected void onBack() {
        ChatMainActivity.showActivity(this, 999);
        super.onBack();
    }

    public static void showActivity(Activity activity) {
        if (activity != null) {
            try {
                if (activity.isFinishing()) {
                    return;
                }
                Intent intent = new Intent(activity, (Class<?>) ChatFriendActivity.class);
                intent.addFlags(131072);
                activity.startActivity(intent);
                activity.overridePendingTransition(com.elex.chatservice.R.anim.in_from_right, com.elex.chatservice.R.anim.out_to_left);
            } catch (Exception e) {
                Log.e(TAG, "showActivity", e);
            }
        }
    }
}
