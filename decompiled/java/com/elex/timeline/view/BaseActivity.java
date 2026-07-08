package com.elex.timeline.view;

import android.graphics.drawable.Drawable;
import android.os.Bundle;
import android.view.Window;
import android.view.WindowManager;
import androidx.appcompat.app.AppCompatActivity;
import com.elex.timeline.utils.SystemBarUtil;
import pub.devrel.easypermissions.EasyPermissions;

/* JADX INFO: loaded from: classes3.dex */
public class BaseActivity extends AppCompatActivity {
    protected boolean isApplyColorPrimary() {
        return true;
    }

    protected boolean isApplyKitKatTranslucency() {
        return true;
    }

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
    }

    private void setSystemBarTintDrawable(Drawable drawable) {
        SystemBarUtil systemBarUtil = new SystemBarUtil(this);
        if (drawable != null) {
            systemBarUtil.setStatusBarTintEnabled(true);
            systemBarUtil.setTintDrawable(drawable);
        } else {
            systemBarUtil.setStatusBarTintEnabled(false);
            systemBarUtil.setTintDrawable(null);
        }
    }

    protected void setTranslucentStatus(boolean z) {
        Window window = getWindow();
        WindowManager.LayoutParams attributes = window.getAttributes();
        if (z) {
            attributes.flags |= 67108864;
        } else {
            attributes.flags &= -67108865;
        }
        window.setAttributes(attributes);
    }

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    public void onRequestPermissionsResult(int i, String[] strArr, int[] iArr) {
        super.onRequestPermissionsResult(i, strArr, iArr);
        EasyPermissions.onRequestPermissionsResult(i, strArr, iArr, this);
    }
}
