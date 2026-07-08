package com.elex.chatservice.view;

import android.os.Bundle;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;

/* JADX INFO: loaded from: classes3.dex */
public class ChannelListActivity extends MyActionBarActivity {
    public int channelType;

    public ChannelListFragment getFragment() {
        return (ChannelListFragment) this.fragment;
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    public void onCreate(Bundle bundle) {
        boolean z;
        boolean z2;
        Bundle extras = getIntent().getExtras();
        String string = "";
        if (extras != null) {
            this.bundle = new Bundle(extras);
            if (extras.containsKey("channelType")) {
                int i = extras.getInt("channelType");
                this.channelType = i;
                ChatServiceController.setCurrentChannelType(i);
            }
            z = extras.containsKey("isSecondLvList") ? extras.getBoolean("isSecondLvList") : false;
            z2 = extras.containsKey("isGoBack") ? extras.getBoolean("isGoBack") : false;
            if (extras.containsKey("channelId")) {
                string = extras.getString("channelId");
            }
        } else {
            z = false;
            z2 = false;
        }
        if (!z) {
            if (ChannelManager.isMainMsgChannel(string)) {
                if (!z2) {
                    LogUtil.trackPageView("ShowChannelList-" + string);
                }
                this.fragmentClass = MsgMailListFragment.class;
            } else {
                if (!z2 && !MainListFragment.canJumpToSecondaryList()) {
                    LogUtil.trackPageView("ShowChannelList");
                }
                this.fragmentClass = MainListFragment.class;
            }
        } else {
            if (!z2) {
                LogUtil.trackPageView("ShowChannelList-" + string);
            }
            this.fragmentClass = SysMailListFragment.class;
        }
        ChatServiceController.toggleFullScreen(false, true, this);
        super.onCreate(bundle);
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity
    protected void showBackground() {
        ImageUtil.setYRepeatingBG(this, this.fragmentLayout, R.drawable.mail_list_bg);
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    public void onResume() {
        super.onResume();
        ChatServiceController.setCurrentChannelType(this.channelType);
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    public void onDestroy() {
        if (ChatServiceController.isReturningToGame && !ChannelListFragment.preventSecondChannelId) {
            ChannelListFragment.rememberSecondChannelId = true;
        } else {
            ChannelListFragment.rememberSecondChannelId = false;
        }
        super.onDestroy();
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity
    public void onBackButtonClick() {
        if (this.fragment != null && (this.fragment instanceof ChannelListFragment) && ((ChannelListFragment) this.fragment).handleBackPressed()) {
            return;
        }
        super.onBackButtonClick();
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.activity.ComponentActivity, android.app.Activity
    public void onBackPressed() {
        if (this.fragment != null && (this.fragment instanceof ChannelListFragment) && ((ChannelListFragment) this.fragment).handleBackPressed()) {
            return;
        }
        super.onBackPressed();
    }

    @Override // android.app.Activity, android.view.Window.Callback
    public void onWindowFocusChanged(boolean z) {
        super.onWindowFocusChanged(z);
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity
    public void hideProgressBar() {
        if (getFragment() == null || getFragment().adapter == null || !getFragment().adapter.isLoadingMore) {
            super.hideProgressBar();
        }
    }
}
