package org.hcg.stac.empire.common.activity;

import android.content.Intent;
import android.os.Bundle;
import android.util.Log;
import com.hcg.cok.StorageAdapter;
import java.util.Arrays;
import java.util.List;
import java.util.Locale;
import org.cocos2dx.ext.Native;
import org.hcg.IF.IF;
import org.hcg.IF.permission.PermissionRequestListener;
import org.hcg.IF.permission.PermissionSupervisor;
import org.hcg.stac.empire.publish.IPublishChannel;
import org.hcg.util.GameContext;

/* JADX INFO: loaded from: classes7.dex */
public abstract class CommonActivity extends IF {
    public static final int REQUEST_PERMISSION_MANUALLY = 95279527;
    private static final List<String> _needRpsChannelsList = Arrays.asList(IPublishChannel.PUBLISH_CN1, IPublishChannel.PUBLISH_MIHY, "cn_kupai", "cn_k57", "cn_samsung", IPublishChannel.PUBLISH_GLOBAL_SAMSUNG);
    public static boolean isInitializedRequestPermission = false;

    @Override // org.hcg.IF.IF
    public IPublishChannel getPublishImpl() {
        return null;
    }

    @Override // org.hcg.IF.IF, org.cocos2dx.lib.Cocos2dxActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        Native.nativeSetFromCountry(Locale.getDefault().getCountry());
        checkPermissionStatus();
    }

    @Override // org.hcg.IF.IF, org.cocos2dx.lib.Cocos2dxActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    public void onResume() {
        super.onResume();
    }

    @Override // org.hcg.IF.IF, org.cocos2dx.lib.Cocos2dxActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onPause() {
        super.onPause();
    }

    @Override // org.hcg.IF.IF, androidx.appcompat.app.AppCompatActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onStop() {
        super.onStop();
        isInitializedRequestPermission = false;
    }

    @Override // org.hcg.IF.IF, org.cocos2dx.lib.Cocos2dxActivity, androidx.appcompat.app.AppCompatActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
    }

    @Override // androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onSaveInstanceState(Bundle bundle) {
        super.onSaveInstanceState(bundle);
    }

    @Override // org.hcg.IF.IF, org.cocos2dx.lib.Cocos2dxActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    protected void onActivityResult(int i, int i2, Intent intent) {
        super.onActivityResult(i, i2, intent);
        if (95279527 == i) {
            checkPermissionStatus();
        }
    }

    protected void checkPermissionStatus() {
        boolean zCheckReadWriteStoragePermissions;
        if (isInitializedRequestPermission) {
            return;
        }
        isInitializedRequestPermission = true;
        String publishChannel = GameContext.getGamePublisher().getPublishChannel();
        if (publishChannel.equals(IPublishChannel.PUBLISH_TENCENT) || publishChannel.equals("cn_vivo") || publishChannel.equals("cn_huawei") || publishChannel.equals("cn_nearme")) {
            Native.nativeSetIsRequestPermissionsReady(true);
            return;
        }
        if (publishChannel.equals(IPublishChannel.PUBLISH_MI)) {
            return;
        }
        if (_needRpsChannelsList.contains(publishChannel)) {
            zCheckReadWriteStoragePermissions = PermissionSupervisor.getInstance().checkReadPhoneStatePermissions(this, new PermissionRequestListener() { // from class: org.hcg.stac.empire.common.activity.CommonActivity.1
                @Override // org.hcg.IF.permission.PermissionRequestListener
                public void onRequestDenied() {
                }

                @Override // org.hcg.IF.permission.PermissionRequestListener
                public void onRequestSucess() {
                    IF.getInstance().getPublishImpl().extraProcess();
                    StorageAdapter.arrangeOldFiles();
                    Native.nativeSetIsRequestPermissionsReady(true);
                    Log.d("COK_IF", "checkPermissionStatus(): rps is permitted!");
                }

                @Override // org.hcg.IF.permission.PermissionRequestListener
                public void onRequestDeniedAndNeverAskAgain() {
                    CommonActivity.this.finishGame();
                }
            });
        } else {
            zCheckReadWriteStoragePermissions = PermissionSupervisor.getInstance().checkReadWriteStoragePermissions(this, new PermissionRequestListener() { // from class: org.hcg.stac.empire.common.activity.CommonActivity.2
                @Override // org.hcg.IF.permission.PermissionRequestListener
                public void onRequestDenied() {
                }

                @Override // org.hcg.IF.permission.PermissionRequestListener
                public void onRequestSucess() {
                    StorageAdapter.arrangeOldFiles();
                    Native.nativeSetIsRequestPermissionsReady(true);
                    Log.d("COK_IF", "checkPermissionStatus(): rw is permitted!");
                }

                @Override // org.hcg.IF.permission.PermissionRequestListener
                public void onRequestDeniedAndNeverAskAgain() {
                    CommonActivity.this.finishGame();
                }
            });
        }
        StorageAdapter.arrangeOldFiles();
        Log.d("COK_IF", "checkPermissionStatus(): ret=" + zCheckReadWriteStoragePermissions);
        Native.nativeSetIsRequestPermissionsReady(zCheckReadWriteStoragePermissions);
    }
}
