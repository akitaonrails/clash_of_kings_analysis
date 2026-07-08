package com.elex.ecg.chatui.activity;

import android.os.Bundle;
import androidx.fragment.app.FragmentActivity;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.ecg.chatui.helper.GameAction;
import com.elex.ecg.chatui.manager.PermissionManager;
import com.elex.ecg.chatui.skin.SkinManager;
import pub.devrel.easypermissions.EasyPermissions;
import skin.support.annotation.Skinable;

/* JADX INFO: loaded from: classes3.dex */
@Skinable
public class BaseFragmentActivity extends FragmentActivity {
    private static final String TAG = "BaseFragmentActivity";

    protected void onChoice(boolean z) {
    }

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        SDKLog.d(TAG, "onCreate");
        SkinManager.checkInit(getApplicationContext());
        super.onCreate(bundle);
        getWindow().getDecorView().setLayoutDirection(0);
    }

    @Override // androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onResume() {
        try {
            super.onResume();
            ChatServiceController.setCurrentActivity(this);
            ServiceInterface.pushActivity(this);
        } catch (Exception e) {
            SDKLog.e(TAG, "onResume err:", e);
        }
    }

    @Override // android.app.Activity
    public void finish() {
        exitActivity();
        super.finish();
        overridePendingTransition(R.anim.in_from_left, R.anim.out_to_right);
    }

    @Override // androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onDestroy() {
        exitActivity();
        super.onDestroy();
    }

    private void exitActivity() {
        if (SwitchManager.isDisable(Constant.CHAT_ACTIVITY_EXIT_OPT)) {
            return;
        }
        ServiceInterface.popActivity(this);
        if (ServiceInterface.getNativeActivityCount() == 0) {
            ChatServiceController.isReturningToGame = true;
        } else {
            ChatServiceController.isNativeOpenning = true;
        }
    }

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    public void onRequestPermissionsResult(int i, String[] strArr, int[] iArr) {
        super.onRequestPermissionsResult(i, strArr, iArr);
        EasyPermissions.onRequestPermissionsResult(i, strArr, iArr, PermissionManager.getInstance());
    }

    protected void onBack() {
        finish();
    }

    protected void onClose() {
        GameAction.showGameActivity(this, false);
    }
}
