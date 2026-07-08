package com.gamelumi.sdk.ui;

import android.text.Editable;
import android.text.TextUtils;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.TextView;
import com.gamelumi.sdk.R;
import com.gamelumi.sdk.base.BaseActivity;
import com.gamelumi.sdk.mvp.model.MemberInfo;
import com.gamelumi.sdk.mvp.presenter.RegisterPresenter;
import com.gamelumi.sdk.mvp.view.MemberRegView;
import com.gamelumi.sdk.tools.Logger;
import com.gamelumi.sdk.tools.StringUtils;
import com.gamelumi.sdk.ui.widget.GameSdkTextWatcher;

/* JADX INFO: loaded from: classes3.dex */
public class MemberRegActivity extends BaseActivity implements MemberRegView, View.OnClickListener {
    private Button mBtnReg;
    private EditText mEtRegAccount;
    private EditText mEtRegEmail;
    private EditText mEtRegFullName;
    private EditText mEtRegPassport;
    private EditText mEtRegPassportConfirm;
    private EditText mEtRegTelephone;
    private RegisterPresenter mRegisterPresenter;
    private TextView mTvRegAccountHint;
    private TextView mTvRegEmailHint;
    private TextView mTvRegPassportConfirmHint;
    private TextView mTvRegPassportHint;
    private TextView mTvRegTelephoneHint;
    private TextView mTvToLogin;

    @Override // com.gamelumi.sdk.base.BaseActivity
    public int getActivityLayoutId() {
        return R.layout.game100d_activity_member_reg;
    }

    @Override // com.gamelumi.sdk.base.BaseActivity
    public void initView() {
        EditText editText = (EditText) findViewById(R.id.game100d_et_reg_account);
        this.mEtRegAccount = editText;
        editText.addTextChangedListener(new GameSdkTextWatcher() { // from class: com.gamelumi.sdk.ui.MemberRegActivity.1
            @Override // com.gamelumi.sdk.ui.widget.GameSdkTextWatcher, android.text.TextWatcher
            public void afterTextChanged(Editable editable) {
                super.afterTextChanged(editable);
                if (editable == null || !StringUtils.checkAccount(editable.toString())) {
                    MemberRegActivity.this.mTvRegAccountHint.setVisibility(0);
                } else {
                    MemberRegActivity.this.mTvRegAccountHint.setVisibility(4);
                }
            }
        });
        this.mTvRegAccountHint = (TextView) findViewById(R.id.game100d_tv_reg_account_hint);
        EditText editText2 = (EditText) findViewById(R.id.game100d_et_reg_pwd);
        this.mEtRegPassport = editText2;
        editText2.addTextChangedListener(new GameSdkTextWatcher() { // from class: com.gamelumi.sdk.ui.MemberRegActivity.2
            @Override // com.gamelumi.sdk.ui.widget.GameSdkTextWatcher, android.text.TextWatcher
            public void afterTextChanged(Editable editable) {
                super.afterTextChanged(editable);
                if (editable == null || !StringUtils.checkPassword(editable.toString())) {
                    MemberRegActivity.this.mTvRegPassportHint.setVisibility(0);
                } else {
                    MemberRegActivity.this.mTvRegPassportHint.setVisibility(4);
                }
            }
        });
        this.mTvRegPassportHint = (TextView) findViewById(R.id.game100d_tv_reg_pwd_hint);
        EditText editText3 = (EditText) findViewById(R.id.game100d_et_reg_pwd_confirm);
        this.mEtRegPassportConfirm = editText3;
        editText3.addTextChangedListener(new GameSdkTextWatcher() { // from class: com.gamelumi.sdk.ui.MemberRegActivity.3
            @Override // com.gamelumi.sdk.ui.widget.GameSdkTextWatcher, android.text.TextWatcher
            public void afterTextChanged(Editable editable) {
                super.afterTextChanged(editable);
                if (TextUtils.equals(MemberRegActivity.this.mEtRegPassport.getText().toString(), editable.toString())) {
                    MemberRegActivity.this.mTvRegPassportConfirmHint.setVisibility(4);
                } else {
                    MemberRegActivity.this.mTvRegPassportConfirmHint.setVisibility(0);
                }
            }
        });
        this.mTvRegPassportConfirmHint = (TextView) findViewById(R.id.game100d_tv_reg_confirm_pwd_hint);
        EditText editText4 = (EditText) findViewById(R.id.game100d_et_reg_email);
        this.mEtRegEmail = editText4;
        editText4.addTextChangedListener(new GameSdkTextWatcher() { // from class: com.gamelumi.sdk.ui.MemberRegActivity.4
            @Override // com.gamelumi.sdk.ui.widget.GameSdkTextWatcher, android.text.TextWatcher
            public void afterTextChanged(Editable editable) {
                super.afterTextChanged(editable);
                if (editable == null || !StringUtils.checkEmail(editable.toString())) {
                    MemberRegActivity.this.mTvRegEmailHint.setVisibility(0);
                } else {
                    MemberRegActivity.this.mTvRegEmailHint.setVisibility(4);
                }
            }
        });
        this.mTvRegEmailHint = (TextView) findViewById(R.id.game100d_tv_reg_email_hint);
        EditText editText5 = (EditText) findViewById(R.id.game100d_et_reg_telephone);
        this.mEtRegTelephone = editText5;
        editText5.addTextChangedListener(new GameSdkTextWatcher() { // from class: com.gamelumi.sdk.ui.MemberRegActivity.5
            @Override // com.gamelumi.sdk.ui.widget.GameSdkTextWatcher, android.text.TextWatcher
            public void afterTextChanged(Editable editable) {
                super.afterTextChanged(editable);
                String string = editable.toString();
                if (TextUtils.isEmpty(string)) {
                    MemberRegActivity.this.mTvRegTelephoneHint.setVisibility(4);
                } else if (string.length() < 10 || string.length() > 12) {
                    MemberRegActivity.this.mTvRegTelephoneHint.setVisibility(0);
                } else {
                    MemberRegActivity.this.mTvRegTelephoneHint.setVisibility(4);
                }
            }
        });
        this.mTvRegTelephoneHint = (TextView) findViewById(R.id.game100d_tv_reg_telephone_hint);
        this.mEtRegFullName = (EditText) findViewById(R.id.game100d_et_reg_fullName);
        Button button = (Button) findViewById(R.id.game100d_btn_reg);
        this.mBtnReg = button;
        button.setOnClickListener(this);
        TextView textView = (TextView) findViewById(R.id.game100d_btn_back_to_login);
        this.mTvToLogin = textView;
        textView.setOnClickListener(this);
    }

    @Override // com.gamelumi.sdk.base.BaseActivity
    protected void initPresenter() {
        RegisterPresenter registerPresenter = new RegisterPresenter();
        this.mRegisterPresenter = registerPresenter;
        registerPresenter.attachView((MemberRegView) this);
    }

    @Override // com.gamelumi.sdk.mvp.view.MemberRegView
    public void regSuccess(String str, MemberInfo memberInfo) {
        hideLoading();
        UIHelper.startRegInfo(this, str, memberInfo);
        finish();
    }

    @Override // com.gamelumi.sdk.mvp.view.MemberRegView
    public void regFailed(String str, String str2) {
        hideLoading();
        Logger.i("regFailed msg >>> " + str);
        str.hashCode();
        switch (str) {
            case "-2":
                showToast(getString(R.string.game100d_register_password_invalid));
                break;
            case "-3":
                showToast(getString(R.string.game100d_register_email_invalid));
                break;
            case "-13":
                showToast(getString(R.string.game100d_register_account_exist));
                break;
            case "-23":
                showToast(getString(R.string.game100d_register_email_occupy));
                break;
            case "-28":
                showToast(getString(R.string.game100d_register_phone_exist));
                break;
            case "E502576000009":
                showToast(getString(R.string.game100d_account_occupy));
                break;
            case "E502576000101":
                showToast(getString(R.string.game100d_network_disconnected));
                break;
            default:
                UIHelper.startRegInfo(this, str, null);
                break;
        }
    }

    @Override // com.gamelumi.sdk.base.BaseActivity
    protected String getLoadingMessage() {
        return getResources().getString(R.string.game100d_register_processing);
    }

    private void clearFocus() {
        EditText editText = this.mEtRegAccount;
        if (editText != null) {
            editText.clearFocus();
        }
        EditText editText2 = this.mEtRegPassport;
        if (editText2 != null) {
            editText2.clearFocus();
        }
        EditText editText3 = this.mEtRegEmail;
        if (editText3 != null) {
            editText3.clearFocus();
        }
        EditText editText4 = this.mEtRegFullName;
        if (editText4 != null) {
            editText4.clearFocus();
        }
        EditText editText5 = this.mEtRegPassportConfirm;
        if (editText5 != null) {
            editText5.clearFocus();
        }
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        if (view == this.mBtnReg) {
            String string = this.mEtRegAccount.getText().toString();
            if (!StringUtils.checkAccount(string)) {
                this.mTvRegAccountHint.setVisibility(0);
            } else {
                this.mTvRegAccountHint.setVisibility(4);
            }
            String string2 = this.mEtRegPassport.getText().toString();
            if (!StringUtils.checkPassword(string2)) {
                this.mTvRegPassportHint.setVisibility(0);
            } else {
                this.mTvRegPassportHint.setVisibility(4);
            }
            String string3 = this.mEtRegPassportConfirm.getText().toString();
            if (!TextUtils.isEmpty(string2) && TextUtils.equals(string2, string3)) {
                this.mTvRegPassportConfirmHint.setVisibility(4);
            } else {
                this.mTvRegPassportConfirmHint.setVisibility(0);
            }
            String string4 = this.mEtRegEmail.getText().toString();
            if (!StringUtils.checkEmail(string4)) {
                this.mTvRegEmailHint.setVisibility(0);
            } else {
                this.mTvRegEmailHint.setVisibility(4);
            }
            String string5 = this.mEtRegTelephone.getText().toString();
            if (!StringUtils.isEmpty(string5)) {
                if (string5.length() >= 10 && string5.length() <= 12) {
                    this.mTvRegTelephoneHint.setVisibility(4);
                } else {
                    this.mTvRegTelephoneHint.setVisibility(0);
                }
            } else {
                this.mTvRegTelephoneHint.setVisibility(4);
            }
            String string6 = this.mEtRegFullName.getText().toString();
            if (getVisible(this.mTvRegAccountHint) && getVisible(this.mTvRegPassportHint) && getVisible(this.mTvRegPassportConfirmHint) && getVisible(this.mTvRegEmailHint) && getVisible(this.mTvRegTelephoneHint)) {
                clearFocus();
                showLoading();
                this.mRegisterPresenter.memberReg(string, string2, string6, string4, string5);
                return;
            }
            return;
        }
        if (view == this.mTvToLogin) {
            finish();
        }
    }

    private boolean getVisible(View view) {
        return view != null && view.getVisibility() == 4;
    }

    @Override // com.gamelumi.sdk.base.BaseActivity, android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
        this.mRegisterPresenter.detachView();
    }
}
