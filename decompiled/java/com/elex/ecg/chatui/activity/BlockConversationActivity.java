package com.elex.ecg.chatui.activity;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.util.Log;
import android.view.View;
import androidx.fragment.app.Fragment;
import com.elex.ecg.chatui.fragment.ConversationFragment;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.widget.Actionbar;
import skin.support.annotation.Skinable;

/* JADX INFO: loaded from: classes3.dex */
@Skinable
public class BlockConversationActivity extends BaseFragmentActivity implements View.OnClickListener {
    private static final String TAG = "BlockActivity";
    private Actionbar mActionbar;

    @Override // com.elex.ecg.chatui.activity.BaseFragmentActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        setContentView(R.layout.ecg_chatui_activity_block_conversation);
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
        Fragment fragmentFindFragmentByTag;
        if (bundle == null) {
            fragmentFindFragmentByTag = ConversationFragment.newInstance();
            getSupportFragmentManager().beginTransaction().add(R.id.ecg_chatui_fragment_container, fragmentFindFragmentByTag, ConversationFragment.class.getName()).commit();
        } else {
            fragmentFindFragmentByTag = getSupportFragmentManager().findFragmentByTag(ConversationFragment.class.getName());
        }
        fragmentFindFragmentByTag.setArguments(ConversationFragment.getBlockArgs());
    }

    private void initView() {
        Actionbar actionbar = (Actionbar) findViewById(R.id.ecg_chatui_actionbar);
        this.mActionbar = actionbar;
        actionbar.setTitle(LanguageManager.getLangKey("101744"));
        this.mActionbar.setOnClickListener(this);
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        if (view.getId() == R.id.ecg_chatui_actionbar_add) {
            return;
        }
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
                Intent intent = new Intent(activity, (Class<?>) BlockConversationActivity.class);
                intent.addFlags(131072);
                activity.startActivity(intent);
                activity.overridePendingTransition(com.elex.chatservice.R.anim.in_from_right, com.elex.chatservice.R.anim.out_to_left);
            } catch (Exception e) {
                Log.e(TAG, "showActivity", e);
            }
        }
    }
}
