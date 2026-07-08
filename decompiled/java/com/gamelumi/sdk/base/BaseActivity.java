package com.gamelumi.sdk.base;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.text.TextUtils;
import com.gamelumi.sdk.R;
import com.gamelumi.sdk.config.GameConfig;
import com.gamelumi.sdk.config.GameConst;
import com.gamelumi.sdk.manager.UIManager;
import com.gamelumi.sdk.tools.SpUtil;
import com.gamelumi.sdk.tools.ToastUtils;
import com.gamelumi.sdk.tools.statusbar.StatusBarCompatFactory;

/* JADX INFO: loaded from: classes3.dex */
public abstract class BaseActivity extends Activity {
    protected GameConfig config;
    protected LoadingDialog mLoadingDialog;
    protected String mOrientation;

    protected abstract int getActivityLayoutId();

    protected void getExtraFromBundle(Intent intent) {
    }

    protected void initPresenter() {
    }

    protected abstract void initView();

    @Override // android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        StatusBarCompatFactory.getInstance().setStatusBarNoImmerse(this);
        this.config = SpUtil.obtainConfig();
        configScreenOrientation();
        setContentView(getActivityLayoutId());
        initPresenter();
        getExtrasFromIntent();
        initView();
        UIManager.build().attach(this);
    }

    protected void configScreenOrientation() {
        GameConfig gameConfig = this.config;
        if (gameConfig != null) {
            if (TextUtils.equals(GameConst.LANDSCAPE, gameConfig.orientation)) {
                setRequestedOrientation(0);
                this.mOrientation = GameConst.LANDSCAPE;
                return;
            } else {
                this.mOrientation = GameConst.PORTRAIT;
                setRequestedOrientation(1);
                return;
            }
        }
        this.mOrientation = GameConst.PORTRAIT;
        setRequestedOrientation(1);
    }

    private void getExtrasFromIntent() {
        Intent intent = getIntent();
        if (intent != null) {
            getExtraFromBundle(intent);
        }
    }

    @Override // android.app.Activity
    public void onBackPressed() {
        finish();
    }

    public void showToast(String str) {
        ToastUtils.showToast(this, str);
    }

    public void showLoading() {
        LoadingDialog loadingDialog = this.mLoadingDialog;
        if (loadingDialog == null || !loadingDialog.isShowing()) {
            LoadingDialog loadingDialog2 = new LoadingDialog(this);
            this.mLoadingDialog = loadingDialog2;
            loadingDialog2.setMessage(getLoadingMessage());
            this.mLoadingDialog.show();
        }
    }

    protected String getLoadingMessage() {
        return getString(R.string.game100d_loading);
    }

    public void hideLoading() {
        LoadingDialog loadingDialog = this.mLoadingDialog;
        if (loadingDialog == null || !loadingDialog.isShowing()) {
            return;
        }
        this.mLoadingDialog.dismiss();
    }

    @Override // android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
        UIManager.build().detach(this);
    }
}
