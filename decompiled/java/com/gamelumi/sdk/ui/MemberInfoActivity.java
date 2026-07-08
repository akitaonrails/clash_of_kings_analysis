package com.gamelumi.sdk.ui;

import android.animation.AnimatorSet;
import android.animation.ObjectAnimator;
import android.animation.PropertyValuesHolder;
import android.content.Intent;
import android.text.TextUtils;
import android.view.View;
import android.view.animation.AccelerateInterpolator;
import android.view.animation.LinearInterpolator;
import android.widget.ImageView;
import android.widget.TextView;
import com.gamelumi.sdk.R;
import com.gamelumi.sdk.base.BaseActivity;
import com.gamelumi.sdk.config.GameConst;
import com.gamelumi.sdk.config.StatusCode;
import com.gamelumi.sdk.interf.Delegate;
import com.gamelumi.sdk.manager.UIManager;
import com.gamelumi.sdk.mvp.model.MemberInfo;
import com.gamelumi.sdk.tools.Logger;
import com.gamelumi.sdk.tools.SpUtil;
import java.io.Serializable;

/* JADX INFO: loaded from: classes3.dex */
public class MemberInfoActivity extends BaseActivity {
    private ImageView ivRegStatus;
    private MemberInfo mMemberInfo;
    private String mRegStatusCode;
    private TextView tvRegErrorHint;
    private TextView tvRegStatusBack;
    private TextView tvRegStatusMsg;

    @Override // com.gamelumi.sdk.base.BaseActivity
    protected int getActivityLayoutId() {
        return R.layout.game100d_activity_reg_info;
    }

    @Override // com.gamelumi.sdk.base.BaseActivity
    protected void getExtraFromBundle(Intent intent) {
        super.getExtraFromBundle(intent);
        this.mRegStatusCode = intent.getStringExtra(GameConst.REGISTER_RESULT_STATE_CODE);
        Serializable serializableExtra = intent.getSerializableExtra(GameConst.REGISTER_RESULT_MEMBER_INFO);
        if (serializableExtra instanceof MemberInfo) {
            this.mMemberInfo = (MemberInfo) serializableExtra;
        }
        this.mMemberInfo = SpUtil.getMemberInfo();
    }

    @Override // com.gamelumi.sdk.base.BaseActivity
    public void initView() {
        this.ivRegStatus = (ImageView) findViewById(R.id.game100d_iv_reg_status);
        this.tvRegStatusMsg = (TextView) findViewById(R.id.game100d_tv_reg_result);
        this.tvRegErrorHint = (TextView) findViewById(R.id.game100d_tv_reg_result_hint);
        this.tvRegStatusBack = (TextView) findViewById(R.id.game100d_tv_reg_back);
        Logger.i("initView: mRegStatusCode >>> " + this.mRegStatusCode);
        String str = this.mRegStatusCode;
        str.hashCode();
        if (str.equals(StatusCode.STATUS_CODE_SUCCESS)) {
            this.ivRegStatus.setImageResource(R.drawable.game100d_icon_success);
            startSuccessAnimation();
            this.tvRegStatusMsg.setText(R.string.game100d_register_success);
            this.tvRegErrorHint.setVisibility(4);
            this.tvRegStatusBack.setText(R.string.game100d_login_game);
        } else {
            setMemberRegInfo(R.string.game100d_api_exception_hint);
        }
        this.tvRegStatusBack.setOnClickListener(new View.OnClickListener() { // from class: com.gamelumi.sdk.ui.MemberInfoActivity.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                MemberInfoActivity.this.onBackPressed();
            }
        });
    }

    private void startSuccessAnimation() {
        ObjectAnimator objectAnimatorOfPropertyValuesHolder = ObjectAnimator.ofPropertyValuesHolder(this.ivRegStatus, PropertyValuesHolder.ofFloat("scaleX", 0.8f, 1.0f), PropertyValuesHolder.ofFloat("scaleY", 0.8f, 1.0f));
        objectAnimatorOfPropertyValuesHolder.setInterpolator(new AccelerateInterpolator());
        objectAnimatorOfPropertyValuesHolder.setDuration(400L);
        ObjectAnimator objectAnimatorOfPropertyValuesHolder2 = ObjectAnimator.ofPropertyValuesHolder(this.ivRegStatus, PropertyValuesHolder.ofFloat("Rotation", 3.0f, -3.0f, 0.0f));
        objectAnimatorOfPropertyValuesHolder2.setInterpolator(new LinearInterpolator());
        objectAnimatorOfPropertyValuesHolder2.setDuration(280L);
        objectAnimatorOfPropertyValuesHolder2.setRepeatCount(6);
        AnimatorSet animatorSet = new AnimatorSet();
        animatorSet.playTogether(objectAnimatorOfPropertyValuesHolder, objectAnimatorOfPropertyValuesHolder2);
        animatorSet.setTarget(this.ivRegStatus);
        animatorSet.setStartDelay(100L);
        animatorSet.start();
    }

    private void setMemberRegInfo(int i) {
        this.ivRegStatus.setImageResource(R.drawable.game100d_icon_failure);
        this.tvRegStatusMsg.setText(R.string.game100d_register_error);
        this.tvRegErrorHint.setVisibility(0);
        this.tvRegErrorHint.setText(i);
        this.tvRegStatusBack.setText(R.string.game100d_back_register);
    }

    private void exitSdk() {
        Delegate.loginCallback.onSuccess(StatusCode.STATUS_CODE_SUCCESS, this.mMemberInfo);
        UIManager.build().exit();
    }

    @Override // com.gamelumi.sdk.base.BaseActivity, android.app.Activity
    public void onBackPressed() {
        if (TextUtils.equals(StatusCode.STATUS_CODE_SUCCESS, this.mRegStatusCode)) {
            exitSdk();
        } else {
            finish();
        }
    }

    @Override // com.gamelumi.sdk.base.BaseActivity, android.app.Activity
    protected void onDestroy() {
        ImageView imageView = this.ivRegStatus;
        if (imageView != null) {
            imageView.clearAnimation();
        }
        super.onDestroy();
    }
}
