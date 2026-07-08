package com.gamelumi.sdk.ui;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.text.Editable;
import android.text.TextUtils;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.TextView;
import com.facebook.AccessToken;
import com.facebook.AuthenticationTokenClaims;
import com.facebook.CallbackManager;
import com.facebook.FacebookCallback;
import com.facebook.FacebookException;
import com.facebook.GraphRequest;
import com.facebook.GraphResponse;
import com.facebook.HttpMethod;
import com.facebook.login.LoginManager;
import com.facebook.login.LoginResult;
import com.gamelumi.sdk.R;
import com.gamelumi.sdk.base.BaseActivity;
import com.gamelumi.sdk.config.GameConst;
import com.gamelumi.sdk.config.StatusCode;
import com.gamelumi.sdk.interf.Delegate;
import com.gamelumi.sdk.mvp.model.MemberInfo;
import com.gamelumi.sdk.mvp.model.TokenResponse;
import com.gamelumi.sdk.mvp.presenter.LoginPresenter;
import com.gamelumi.sdk.mvp.view.MemberLoginView;
import com.gamelumi.sdk.tools.GsonUtils;
import com.gamelumi.sdk.tools.Logger;
import com.gamelumi.sdk.tools.StringUtils;
import com.gamelumi.sdk.ui.widget.GameSdkTextWatcher;
import com.google.android.gms.auth.api.signin.GoogleSignIn;
import com.google.android.gms.auth.api.signin.GoogleSignInAccount;
import com.google.android.gms.auth.api.signin.GoogleSignInOptions;
import com.google.android.gms.common.GoogleApiAvailability;
import com.google.android.gms.common.api.ApiException;
import java.util.Arrays;

/* JADX INFO: loaded from: classes3.dex */
public class MemberLoginActivity extends BaseActivity implements MemberLoginView, View.OnClickListener {
    private Button mBtnFacebook;
    private Button mBtnGooglePlus;
    private Button mBtnLogin;
    private TextView mBtnRegister;
    private CallbackManager mCallbackManager;
    private EditText mEtLoginAccount;
    private EditText mEtLoginPassport;
    private LoginPresenter mLoginPresenter;
    private TextView mTvAccountHint;
    private TextView mTvForgetLogin;
    private TextView mTvRegister;

    @Override // com.gamelumi.sdk.base.BaseActivity
    public int getActivityLayoutId() {
        if (TextUtils.equals(this.mOrientation, GameConst.LANDSCAPE)) {
            return R.layout.game100d_activity_member_login_land;
        }
        return R.layout.game100d_activity_member_login;
    }

    @Override // com.gamelumi.sdk.base.BaseActivity
    protected void initPresenter() {
        LoginPresenter loginPresenter = new LoginPresenter();
        this.mLoginPresenter = loginPresenter;
        loginPresenter.attachView((MemberLoginView) this);
    }

    @Override // com.gamelumi.sdk.base.BaseActivity
    protected String getLoadingMessage() {
        return getResources().getString(R.string.game100d_login_processing);
    }

    @Override // com.gamelumi.sdk.base.BaseActivity
    public void initView() {
        EditText editText = (EditText) findViewById(R.id.game100d_et_login_account);
        this.mEtLoginAccount = editText;
        editText.addTextChangedListener(new GameSdkTextWatcher() { // from class: com.gamelumi.sdk.ui.MemberLoginActivity.1
            @Override // com.gamelumi.sdk.ui.widget.GameSdkTextWatcher, android.text.TextWatcher
            public void afterTextChanged(Editable editable) {
                super.afterTextChanged(editable);
                if (editable == null || !StringUtils.isLetterOrNumber(editable.toString())) {
                    MemberLoginActivity.this.mTvAccountHint.setVisibility(0);
                } else {
                    MemberLoginActivity.this.mTvAccountHint.setVisibility(4);
                }
            }
        });
        this.mTvAccountHint = (TextView) findViewById(R.id.game100d_tv_login_account_hint);
        this.mEtLoginPassport = (EditText) findViewById(R.id.game100d_et_login_pwd);
        Button button = (Button) findViewById(R.id.game100d_btn_login);
        this.mBtnLogin = button;
        button.setOnClickListener(this);
        TextView textView = (TextView) findViewById(R.id.game100d_btn_login_forget);
        this.mTvForgetLogin = textView;
        textView.setOnClickListener(this);
        View viewFindViewById = findViewById(R.id.game100d_line);
        LinearLayout linearLayout = (LinearLayout) findViewById(R.id.game100d_ll_login_auth);
        Button button2 = (Button) findViewById(R.id.game100d_btn_login_google);
        this.mBtnGooglePlus = button2;
        button2.setOnClickListener(this);
        Button button3 = (Button) findViewById(R.id.game100d_btn_login_facebook);
        this.mBtnFacebook = button3;
        button3.setOnClickListener(this);
        TextView textView2 = (TextView) findViewById(R.id.game100d_btn_reg);
        this.mBtnRegister = textView2;
        textView2.setOnClickListener(this);
        TextView textView3 = (TextView) findViewById(R.id.game100d_btn_reg_land);
        this.mTvRegister = textView3;
        if (textView3 != null) {
            textView3.setOnClickListener(this);
        }
        if (this.config != null && !this.config.authorizedEnabled) {
            this.mBtnFacebook.setVisibility(8);
            this.mBtnGooglePlus.setVisibility(8);
            if (linearLayout != null) {
                linearLayout.setVisibility(8);
            }
            if (this.mTvRegister != null) {
                if (TextUtils.equals(this.mOrientation, GameConst.LANDSCAPE)) {
                    this.mTvRegister.setVisibility(0);
                } else {
                    this.mTvRegister.setVisibility(8);
                }
            }
            viewFindViewById.setVisibility(8);
            return;
        }
        this.mBtnFacebook.setVisibility(0);
        this.mBtnGooglePlus.setVisibility(0);
        if (linearLayout != null) {
            linearLayout.setVisibility(0);
        }
        TextView textView4 = this.mTvRegister;
        if (textView4 != null) {
            textView4.setVisibility(8);
        }
        viewFindViewById.setVisibility(0);
    }

    @Override // com.gamelumi.sdk.mvp.view.MemberLoginView
    public void loginSuccess(String str, MemberInfo memberInfo) {
        hideLoading();
        Delegate.loginCallback.onSuccess(StatusCode.STATUS_CODE_SUCCESS, memberInfo);
        finish();
    }

    @Override // com.gamelumi.sdk.mvp.view.MemberLoginView
    public void loginFailed(String str, String str2) {
        hideLoading();
        str.hashCode();
        switch (str) {
            case "-17":
                showToast(getResources().getString(R.string.game100d_login_account_valid));
                break;
            case "-18":
                showToast(getResources().getString(R.string.game100d_login_account_valid));
                break;
            case "E502576000101":
                showToast(getString(R.string.game100d_network_disconnected));
                break;
            case "E502576000102":
                showToast(getResources().getString(R.string.game100d_auth_login_cancel));
                break;
            case "E502576000103":
                if (!TextUtils.isEmpty(str2) && str2.contains("ERR_CONNECTION_REFUSED")) {
                    showToast(getResources().getString(R.string.game100d_auth_login_timeout));
                    break;
                } else {
                    showToast(getResources().getString(R.string.game100d_auth_login_error));
                    break;
                }
                break;
            case "E502576000104":
                showToast(getResources().getString(R.string.game100d_google_service_unavailable));
                break;
            default:
                showToast(getResources().getString(R.string.game100d_api_exception_hint));
                break;
        }
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        if (view == this.mBtnLogin) {
            String string = this.mEtLoginAccount.getText().toString();
            String string2 = this.mEtLoginPassport.getText().toString();
            if (!StringUtils.isLetterOrNumber(string)) {
                this.mTvAccountHint.setVisibility(0);
                return;
            }
            this.mTvAccountHint.setVisibility(4);
            if (TextUtils.isEmpty(string2)) {
                showToast(getResources().getString(R.string.game100d_login_account_valid));
                return;
            } else {
                if (getVisible(this.mTvAccountHint)) {
                    clearFocus();
                    showLoading();
                    this.mLoginPresenter.memberLogin(string, string2);
                    return;
                }
                return;
            }
        }
        if (view == this.mBtnRegister) {
            UIHelper.startMemberReg(this);
            return;
        }
        if (view == this.mTvRegister) {
            UIHelper.startMemberReg(this);
            return;
        }
        if (view == this.mBtnFacebook) {
            AccessToken currentAccessToken = AccessToken.getCurrentAccessToken();
            if (currentAccessToken != null && !currentAccessToken.isExpired()) {
                Logger.i(" userId >>> " + currentAccessToken.getUserId());
                executeAuthLoginAsync();
                return;
            }
            LoginManager loginManager = LoginManager.getInstance();
            loginManager.logInWithReadPermissions(this, Arrays.asList("public_profile", AuthenticationTokenClaims.JSON_KEY_USER_FRIENDS));
            CallbackManager callbackManagerCreate = CallbackManager.Factory.create();
            this.mCallbackManager = callbackManagerCreate;
            loginManager.registerCallback(callbackManagerCreate, new FacebookCallback<LoginResult>() { // from class: com.gamelumi.sdk.ui.MemberLoginActivity.2
                @Override // com.facebook.FacebookCallback
                public void onSuccess(LoginResult loginResult) {
                    Logger.i("Facebook login success...");
                    if (loginResult != null) {
                        AccessToken accessToken = loginResult.getAccessToken();
                        String userId = accessToken.getUserId();
                        String token = accessToken.getToken();
                        Logger.i("userProfile userId >>>  " + userId);
                        Logger.i("userProfile token >>>  " + token);
                        MemberLoginActivity.this.executeAuthLoginAsync();
                        return;
                    }
                    MemberLoginActivity.this.loginFailed(StatusCode.STATUS_CODE_AUTH_LOGIN_ERROR, "Auth Error");
                }

                @Override // com.facebook.FacebookCallback
                public void onCancel() {
                    Logger.i("Facebook login cancel...");
                    MemberLoginActivity.this.loginFailed(StatusCode.STATUS_CODE_AUTH_LOGIN_CANCEL, "Auth cancel");
                }

                @Override // com.facebook.FacebookCallback
                public void onError(FacebookException facebookException) {
                    Logger.i("Facebook login onError >>> " + facebookException.getMessage());
                    MemberLoginActivity.this.loginFailed(StatusCode.STATUS_CODE_AUTH_LOGIN_ERROR, "Auth error");
                }
            });
            return;
        }
        if (view == this.mBtnGooglePlus) {
            if (GoogleApiAvailability.getInstance().isGooglePlayServicesAvailable(this) == 0) {
                startActivityForResult(GoogleSignIn.getClient((Activity) this, new GoogleSignInOptions.Builder(GoogleSignInOptions.DEFAULT_SIGN_IN).requestEmail().requestIdToken(getString(R.string.server_client_id)).build()).getSignInIntent(), 256);
                return;
            } else {
                loginFailed(StatusCode.STATUS_CODE_GOOGLE_PLAY_SERVICE_UNAVAILABLE, "Google Play Service not available");
                return;
            }
        }
        if (view == this.mTvForgetLogin) {
            UIHelper.startFindPassword(this);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void executeAuthLoginAsync() {
        Bundle bundle = new Bundle();
        bundle.putString(GraphRequest.FIELDS_PARAM, "token_for_business");
        new GraphRequest(AccessToken.getCurrentAccessToken(), "/me/", bundle, HttpMethod.GET, new GraphRequest.Callback() { // from class: com.gamelumi.sdk.ui.MemberLoginActivity.3
            @Override // com.facebook.GraphRequest.Callback
            public void onCompleted(GraphResponse graphResponse) {
                String rawResponse = graphResponse.getRawResponse();
                Logger.i("GraphRequest >>> " + rawResponse);
                TokenResponse tokenResponse = (TokenResponse) GsonUtils.GsonToBean(rawResponse, TokenResponse.class);
                if (tokenResponse != null && !TextUtils.isEmpty(tokenResponse.getToken_for_business())) {
                    MemberLoginActivity.this.mLoginPresenter.authLoginByFacebook(tokenResponse.getToken_for_business());
                } else {
                    MemberLoginActivity.this.loginFailed(StatusCode.STATUS_CODE_AUTH_LOGIN_ERROR, "Auth Error");
                }
            }
        }).executeAsync();
    }

    private boolean getVisible(View view) {
        return view != null && view.getVisibility() == 4;
    }

    private void clearFocus() {
        EditText editText = this.mEtLoginAccount;
        if (editText != null) {
            editText.clearFocus();
        }
        EditText editText2 = this.mEtLoginPassport;
        if (editText2 != null) {
            editText2.clearFocus();
        }
    }

    @Override // android.app.Activity
    protected void onActivityResult(int i, int i2, Intent intent) throws Throwable {
        super.onActivityResult(i, i2, intent);
        if (i == 256) {
            try {
                GoogleSignInAccount result = GoogleSignIn.getSignedInAccountFromIntent(intent).getResult(ApiException.class);
                Logger.i("Signed in successfully, account >>> " + result.getIdToken());
                Logger.i("Signed in successfully, email >>> " + result.getEmail());
                this.mLoginPresenter.authLoginByGoogle(result.getEmail());
                return;
            } catch (ApiException e) {
                Logger.e("signInResult:failed code=" + e.getStatusCode());
                loginFailed(StatusCode.STATUS_CODE_AUTH_LOGIN_ERROR, "13");
                return;
            }
        }
        this.mCallbackManager.onActivityResult(i, i2, intent);
    }

    @Override // com.gamelumi.sdk.base.BaseActivity, android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
        LoginPresenter loginPresenter = this.mLoginPresenter;
        if (loginPresenter != null) {
            loginPresenter.detachView();
            this.mLoginPresenter = null;
        }
    }
}
