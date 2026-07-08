package net.aihelp.ui;

import android.content.Intent;
import android.content.res.Configuration;
import android.graphics.Bitmap;
import android.graphics.Color;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.ColorDrawable;
import android.graphics.drawable.Drawable;
import android.os.Build;
import android.os.Bundle;
import android.text.TextUtils;
import android.webkit.JavascriptInterface;
import androidx.fragment.app.Fragment;
import androidx.fragment.app.FragmentManager;
import androidx.fragment.app.FragmentTransaction;
import net.aihelp.common.Const;
import net.aihelp.common.CustomConfig;
import net.aihelp.core.ui.BaseActivity;
import net.aihelp.core.ui.image.Picasso;
import net.aihelp.core.ui.image.Target;
import net.aihelp.core.util.bus.EventBus;
import net.aihelp.core.util.concurrent.ApiExecutorFactory;
import net.aihelp.core.util.crash.LeakChecker;
import net.aihelp.core.util.permission.AIHelpPermissions;
import net.aihelp.data.event.OrientationChangeEvent;
import net.aihelp.utils.ResResolver;
import net.aihelp.utils.Styles;

/* JADX INFO: loaded from: classes6.dex */
public class HostActivity extends BaseActivity {
    FragmentManager fragmentManager;

    @Override // net.aihelp.core.ui.BaseActivity
    public int getLayoutId() {
        return ResResolver.getLayoutId("aihelp_act_host");
    }

    @Override // net.aihelp.core.ui.BaseActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        LeakChecker.INSTANCE.watch(this);
        Picasso.setSingletonInstance(new Picasso.Builder(this).build());
        if (Const.sSessionOpenListener != null) {
            Const.sSessionOpenListener.onAIHelpSessionOpened();
        }
        Const.IS_SDK_SHOWING = true;
        getWindow().setFlags(16777216, 16777216);
        int i = CustomConfig.CommonSetting.screenOrientation;
        if (i == 1) {
            CustomConfig.CommonSetting.isLandscape = true;
            setRequestedOrientation(6);
        } else if (i == 2) {
            CustomConfig.CommonSetting.isLandscape = false;
            setRequestedOrientation(1);
        } else if (i == 3) {
            CustomConfig.CommonSetting.isLandscape = getResources().getConfiguration().orientation == 2;
            setRequestedOrientation(-1);
        }
        super.onCreate(bundle);
        getWindow().clearFlags(67108864);
        getWindow().addFlags(Integer.MIN_VALUE);
        getWindow().setStatusBarColor(Styles.getColorWithAlpha(CustomConfig.CommonSetting.navigationBarBackground, CustomConfig.CommonSetting.navigationBarAlpha));
        if (Build.VERSION.SDK_INT >= 23) {
            getWindow().getDecorView().setSystemUiVisibility(Styles.isLightColor(Color.parseColor(CustomConfig.CommonSetting.textColor)) ? 0 : 8192);
        }
        if (CustomConfig.CommonSetting.isBackgroundRenderedWithImage) {
            updateWindowBackgroundImage();
        } else {
            getWindow().setBackgroundDrawable(new ColorDrawable(Styles.getColor(CustomConfig.CommonSetting.backgroundColorForAll)));
        }
    }

    @Override // net.aihelp.core.ui.BaseActivity, androidx.appcompat.app.AppCompatActivity, androidx.fragment.app.FragmentActivity, android.app.Activity, android.content.ComponentCallbacks
    public void onConfigurationChanged(Configuration configuration) {
        super.onConfigurationChanged(configuration);
        if (CustomConfig.CommonSetting.screenOrientation == 3) {
            CustomConfig.CommonSetting.isLandscape = configuration.orientation == 2;
            EventBus.getDefault().post(new OrientationChangeEvent(Integer.valueOf(configuration.orientation)));
            if (CustomConfig.CommonSetting.isBackgroundRenderedWithImage) {
                updateWindowBackgroundImage();
            }
        }
    }

    private void updateWindowBackgroundImage() {
        String str;
        if (Styles.isLandscape()) {
            str = CustomConfig.CommonSetting.backgroundImageForLandscape;
        } else {
            str = CustomConfig.CommonSetting.backgroundImageForPortrait;
        }
        if (TextUtils.isEmpty(str)) {
            return;
        }
        Picasso.get().load(str).into(new Target() { // from class: net.aihelp.ui.HostActivity.1
            @Override // net.aihelp.core.ui.image.Target
            public void onBitmapFailed(Exception exc, Drawable drawable) {
            }

            @Override // net.aihelp.core.ui.image.Target
            public void onPrepareLoad(Drawable drawable) {
            }

            @Override // net.aihelp.core.ui.image.Target
            public void onBitmapLoaded(Bitmap bitmap, Picasso.LoadedFrom loadedFrom) {
                HostActivity.this.getWindow().setBackgroundDrawable(new BitmapDrawable(HostActivity.this.getResources(), bitmap));
            }
        });
    }

    @Override // net.aihelp.core.ui.BaseActivity
    public void initView() {
        this.fragmentManager = getSupportFragmentManager();
        Bundle extras = getIntent().getExtras();
        if (extras == null) {
            extras = new Bundle();
        }
        FragmentTransaction fragmentTransactionBeginTransaction = this.fragmentManager.beginTransaction();
        fragmentTransactionBeginTransaction.add(ResResolver.getViewId("aihelp_root_container"), SupportFragment.getInstance(extras));
        fragmentTransactionBeginTransaction.commit();
    }

    @JavascriptInterface
    public void finishFormPage() {
        ApiExecutorFactory.getHandlerExecutor().runOnUiThread(new Runnable() { // from class: net.aihelp.ui.HostActivity.2
            @Override // java.lang.Runnable
            public void run() {
                HostActivity.this.onBackPressed();
            }
        });
    }

    @Override // androidx.activity.ComponentActivity, android.app.Activity
    public void onBackPressed() {
        for (Fragment fragment : this.fragmentManager.getFragments()) {
            if (fragment != null && fragment.isVisible() && (fragment instanceof SupportFragment)) {
                if (!((SupportFragment) fragment).onBackPressed()) {
                    return;
                }
                FragmentManager childFragmentManager = fragment.getChildFragmentManager();
                if (childFragmentManager.getBackStackEntryCount() > 0) {
                    childFragmentManager.popBackStack();
                    return;
                }
            }
        }
        super.onBackPressed();
    }

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    protected void onActivityResult(int i, int i2, Intent intent) {
        super.onActivityResult(i, i2, intent);
    }

    @Override // net.aihelp.core.ui.BaseActivity, androidx.appcompat.app.AppCompatActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
        Picasso.get().shutdown();
        Const.IS_SDK_SHOWING = false;
        if (Const.sSessionCloseListener != null) {
            Const.sSessionCloseListener.onAIHelpSessionClosed();
        }
        AIHelpPermissions.getInstance().recycle();
        LeakChecker.INSTANCE.stopWatching();
    }
}
