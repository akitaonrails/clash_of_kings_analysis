package com.gamelumi.sdk.ui.fragment;

import android.os.Bundle;
import android.text.Editable;
import android.text.TextUtils;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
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
import com.gamelumi.sdk.base.BaseFragment;
import com.gamelumi.sdk.config.GameConst;
import com.gamelumi.sdk.config.StatusCode;
import com.gamelumi.sdk.interf.Delegate;
import com.gamelumi.sdk.mvp.model.MemberInfo;
import com.gamelumi.sdk.mvp.model.TokenResponse;
import com.gamelumi.sdk.mvp.presenter.LoginPresenter;
import com.gamelumi.sdk.mvp.view.MemberLoginView;
import com.gamelumi.sdk.tools.GsonUtils;
import com.gamelumi.sdk.tools.Logger;
import com.gamelumi.sdk.tools.ManifestUtils;
import com.gamelumi.sdk.tools.StringUtils;
import com.gamelumi.sdk.ui.UIHelper;
import com.gamelumi.sdk.ui.widget.GameSdkTextWatcher;
import com.google.android.gms.auth.api.signin.GoogleSignIn;
import com.google.android.gms.auth.api.signin.GoogleSignInOptions;
import com.google.android.gms.common.GoogleApiAvailability;
import java.util.Arrays;

/* JADX INFO: loaded from: classes3.dex */
public class MemerLoginFragment extends BaseFragment implements MemberLoginView, View.OnClickListener {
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
    private TextView mTvPassportHint;

    @Override // com.gamelumi.sdk.base.BaseFragment
    protected void lazyFetchData() {
    }

    @Override // com.gamelumi.sdk.base.BaseFragment
    protected void findView() {
        EditText editText = (EditText) this.mContentView.findViewById(R.id.game100d_et_login_account);
        this.mEtLoginAccount = editText;
        editText.addTextChangedListener(new GameSdkTextWatcher() { // from class: com.gamelumi.sdk.ui.fragment.MemerLoginFragment.1
            @Override // com.gamelumi.sdk.ui.widget.GameSdkTextWatcher, android.text.TextWatcher
            public void afterTextChanged(Editable editable) {
                super.afterTextChanged(editable);
                if (editable == null || !StringUtils.checkAccount(editable.toString())) {
                    MemerLoginFragment.this.mTvAccountHint.setVisibility(0);
                } else {
                    MemerLoginFragment.this.mTvAccountHint.setVisibility(4);
                }
            }
        });
        this.mTvAccountHint = (TextView) this.mContentView.findViewById(R.id.game100d_tv_login_account_hint);
        EditText editText2 = (EditText) this.mContentView.findViewById(R.id.game100d_et_login_pwd);
        this.mEtLoginPassport = editText2;
        editText2.addTextChangedListener(new GameSdkTextWatcher() { // from class: com.gamelumi.sdk.ui.fragment.MemerLoginFragment.2
            @Override // com.gamelumi.sdk.ui.widget.GameSdkTextWatcher, android.text.TextWatcher
            public void afterTextChanged(Editable editable) {
                super.afterTextChanged(editable);
                if (editable == null || !StringUtils.checkPassword(editable.toString())) {
                    MemerLoginFragment.this.mTvPassportHint.setVisibility(0);
                } else {
                    MemerLoginFragment.this.mTvPassportHint.setVisibility(4);
                }
            }
        });
        Button button = (Button) this.mContentView.findViewById(R.id.game100d_btn_login);
        this.mBtnLogin = button;
        button.setOnClickListener(this);
        TextView textView = (TextView) this.mContentView.findViewById(R.id.game100d_btn_login_forget);
        this.mTvForgetLogin = textView;
        textView.setOnClickListener(this);
        Button button2 = (Button) this.mContentView.findViewById(R.id.game100d_btn_login_google);
        this.mBtnGooglePlus = button2;
        button2.setOnClickListener(this);
        Button button3 = (Button) this.mContentView.findViewById(R.id.game100d_btn_login_facebook);
        this.mBtnFacebook = button3;
        button3.setOnClickListener(this);
        TextView textView2 = (TextView) this.mContentView.findViewById(R.id.game100d_btn_reg);
        this.mBtnRegister = textView2;
        textView2.setOnClickListener(this);
    }

    @Override // com.gamelumi.sdk.base.BaseFragment
    protected int getFragmentLayoutID() {
        return R.layout.game100d_activity_member_login;
    }

    @Override // com.gamelumi.sdk.base.BaseFragment
    protected void initPresenter() {
        super.initPresenter();
        LoginPresenter loginPresenter = new LoginPresenter();
        this.mLoginPresenter = loginPresenter;
        loginPresenter.attachView((MemberLoginView) this);
    }

    @Override // com.gamelumi.sdk.mvp.view.MemberLoginView
    public void loginSuccess(String str, MemberInfo memberInfo) {
        hideLoading();
        Delegate.loginCallback.onSuccess(StatusCode.STATUS_CODE_SUCCESS, memberInfo);
    }

    @Override // com.gamelumi.sdk.mvp.view.MemberLoginView
    public void loginFailed(String str, String str2) {
        hideLoading();
        str.hashCode();
        switch (str) {
            case "-17":
                showToast(getResources().getString(R.string.game100d_login_account_not_exist));
                break;
            case "-18":
                showToast(getResources().getString(R.string.game100d_login_password_error));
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
            if (!StringUtils.checkAccount(string)) {
                this.mTvAccountHint.setVisibility(0);
            } else {
                this.mTvAccountHint.setVisibility(4);
            }
            if (!StringUtils.checkPassword(string2)) {
                this.mTvPassportHint.setVisibility(0);
            } else {
                this.mTvPassportHint.setVisibility(4);
            }
            if (getVisible(this.mTvAccountHint) && getVisible(this.mTvPassportHint)) {
                clearFocus();
                showLoading();
                this.mLoginPresenter.memberLogin(string, string2);
                return;
            }
            return;
        }
        if (view == this.mBtnRegister) {
            UIHelper.startMemberReg(this.mContext);
            return;
        }
        if (view == this.mBtnFacebook) {
            LoginManager loginManager = LoginManager.getInstance();
            loginManager.logInWithReadPermissions(this, Arrays.asList("public_profile", AuthenticationTokenClaims.JSON_KEY_USER_FRIENDS));
            CallbackManager callbackManagerCreate = CallbackManager.Factory.create();
            this.mCallbackManager = callbackManagerCreate;
            loginManager.registerCallback(callbackManagerCreate, new FacebookCallback<LoginResult>() { // from class: com.gamelumi.sdk.ui.fragment.MemerLoginFragment.3
                @Override // com.facebook.FacebookCallback
                public void onSuccess(LoginResult loginResult) {
                    Logger.i("Facebook login success...");
                    if (loginResult != null) {
                        AccessToken accessToken = loginResult.getAccessToken();
                        String userId = accessToken.getUserId();
                        String token = accessToken.getToken();
                        Logger.i("userProfile userId >>>  " + userId);
                        Logger.i("userProfile token >>>  " + token);
                        Bundle bundle = new Bundle();
                        bundle.putString(GraphRequest.FIELDS_PARAM, "token_for_business");
                        new GraphRequest(AccessToken.getCurrentAccessToken(), "/me/", bundle, HttpMethod.GET, new GraphRequest.Callback() { // from class: com.gamelumi.sdk.ui.fragment.MemerLoginFragment.3.1
                            @Override // com.facebook.GraphRequest.Callback
                            public void onCompleted(GraphResponse graphResponse) {
                                String rawResponse = graphResponse.getRawResponse();
                                Logger.i("GraphRequest >>> " + rawResponse);
                                TokenResponse tokenResponse = (TokenResponse) GsonUtils.GsonToBean(rawResponse, TokenResponse.class);
                                if (tokenResponse != null && !TextUtils.isEmpty(tokenResponse.getToken_for_business())) {
                                    MemerLoginFragment.this.mLoginPresenter.authLoginByFacebook(tokenResponse.getToken_for_business());
                                } else {
                                    MemerLoginFragment.this.loginFailed(StatusCode.STATUS_CODE_AUTH_LOGIN_ERROR, "Auth Error");
                                }
                            }
                        }).executeAsync();
                        return;
                    }
                    MemerLoginFragment.this.loginFailed(StatusCode.STATUS_CODE_AUTH_LOGIN_ERROR, "Auth Error");
                }

                @Override // com.facebook.FacebookCallback
                public void onCancel() {
                    Logger.i("Facebook login cancel...");
                    MemerLoginFragment.this.loginFailed(StatusCode.STATUS_CODE_AUTH_LOGIN_CANCEL, "Auth cancel");
                }

                @Override // com.facebook.FacebookCallback
                public void onError(FacebookException facebookException) {
                    Logger.i("Facebook login onError >>> " + facebookException.getMessage());
                    MemerLoginFragment.this.loginFailed(StatusCode.STATUS_CODE_AUTH_LOGIN_ERROR, "Auth error");
                }
            });
            return;
        }
        if (view == this.mBtnGooglePlus) {
            if (GoogleApiAvailability.getInstance().isGooglePlayServicesAvailable(this.mContext) == 0) {
                String metaData = ManifestUtils.getMetaData(this.mContext, GameConst.SERVER_CLIENT_ID);
                Logger.i("  serverClientId >>> " + metaData);
                if (TextUtils.isEmpty(metaData)) {
                    showToast(getString(R.string.game100d_auth_init_failed));
                    return;
                } else {
                    startActivityForResult(GoogleSignIn.getClient(this.mContext, new GoogleSignInOptions.Builder(GoogleSignInOptions.DEFAULT_SIGN_IN).requestEmail().requestIdToken(metaData).build()).getSignInIntent(), 256);
                    return;
                }
            }
            loginFailed(StatusCode.STATUS_CODE_GOOGLE_PLAY_SERVICE_UNAVAILABLE, "Google Play Service not available");
            return;
        }
        if (view == this.mTvForgetLogin) {
            UIHelper.startFindPassword(this.mContext);
        }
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

    @Override // com.gamelumi.sdk.base.BaseFragment, androidx.fragment.app.Fragment
    public void onDestroy() {
        LoginPresenter loginPresenter = this.mLoginPresenter;
        if (loginPresenter != null) {
            loginPresenter.detachView();
            this.mLoginPresenter = null;
        }
        super.onDestroy();
    }
}
