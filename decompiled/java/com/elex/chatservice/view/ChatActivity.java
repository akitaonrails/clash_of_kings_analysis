package com.elex.chatservice.view;

import android.os.Bundle;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.host.DummyHost;
import com.elex.chatservice.host.ITimeLine;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;

/* JADX INFO: loaded from: classes3.dex */
public final class ChatActivity extends MyActionBarActivity {
    public int channelType;

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    public void onCreate(Bundle bundle) {
        Bundle extras = getIntent().getExtras();
        if (extras != null) {
            this.bundle = new Bundle(extras);
            if (extras.getInt("channelType") >= 0) {
                int i = extras.getInt("channelType");
                this.channelType = i;
                ChatServiceController.setCurrentChannelType(i);
            }
        }
        this.fragmentClass = ChatFragmentNew.class;
        ChatServiceController.toggleFullScreen(false, true, this);
        super.onCreate(bundle);
        if (ECGUtils.timeLineEnable() && !ECGUtils.timeLineCommentOptEnable()) {
            if (UserManager.getInstance().getCurrentUserId() == null || UserManager.getInstance().getCurrentUser() == null || UserManager.getInstance().getCurrentUser().userName == null) {
                return;
            }
            ITimeLine.Factory.instance().createUser(getApplicationContext(), UserManager.getInstance().getCurrentUserId(), UserManager.getInstance().getCurrentUser().serverId + "", UserManager.getInstance().getCurrentUser().userName);
        }
        int i2 = this.channelType;
        if (i2 == 0 || i2 == 10 || i2 == 1 || i2 == 8 || i2 == 6) {
            MaskWordManager.showDialog(this);
        }
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity
    protected void showBackground() {
        this.fragmentLayout.setBackgroundResource(R.drawable.ui_paper_3c);
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    public void onResume() {
        super.onResume();
        ChatServiceController.setCurrentChannelType(ChatServiceController.getCurrentChannelType());
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity
    public void onBackButtonClick() {
        if (ChatServiceController.getChatFragment() != null && ChatServiceController.getChatFragment().isSettingCustomChannel && ChatServiceController.getCurrentChannelType() == 6) {
            ChatServiceController.getChatFragment().hideCustomChannelSetting(true);
        } else {
            super.onBackButtonClick();
        }
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.activity.ComponentActivity, android.app.Activity
    public void onBackPressed() {
        if (ChatServiceController.getChatFragment() != null && ChatServiceController.getChatFragment().isSettingCustomChannel && ChatServiceController.getCurrentChannelType() == 6) {
            ChatServiceController.getChatFragment().hideCustomChannelSetting(true);
        } else {
            super.onBackPressed();
        }
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onPause() {
        super.onPause();
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity
    public void exitActivity() {
        if (ChatServiceController.getInstance().isInDummyHost() && ((DummyHost) ChatServiceController.getInstance().host).actionAfterResume != null) {
            ((DummyHost) ChatServiceController.getInstance().host).actionAfterResume = null;
        } else {
            super.exitActivity();
        }
    }

    @Override // android.app.Activity, android.view.Window.Callback
    public void onWindowFocusChanged(boolean z) {
        super.onWindowFocusChanged(z);
    }
}
