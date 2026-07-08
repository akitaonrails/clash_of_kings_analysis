package com.elex.chatservice.view;

import android.content.Intent;
import android.os.Bundle;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;

/* JADX INFO: loaded from: classes3.dex */
public class WriteMailActivity extends MyActionBarActivity {
    public String memberNames;
    public String memberUids;
    public String roomName;

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    public void onCreate(Bundle bundle) {
        this.fragmentClass = WriteMailFragment.class;
        ChatServiceController.toggleFullScreen(true, true, this);
        super.onCreate(bundle);
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity
    protected void showBackground() {
        ImageUtil.setYRepeatingBG(this, this.fragmentLayout, R.drawable.mail_list_bg);
    }

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    protected void onActivityResult(int i, int i2, Intent intent) {
        super.onActivityResult(i, i2, intent);
        if (i2 == -1) {
            this.roomName = intent.getStringExtra("roomName");
            this.memberUids = intent.getStringExtra("uidStr");
            this.memberNames = intent.getStringExtra("nameStr");
        }
    }
}
