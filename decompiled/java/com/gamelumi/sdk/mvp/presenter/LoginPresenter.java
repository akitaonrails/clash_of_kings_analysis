package com.gamelumi.sdk.mvp.presenter;

import android.text.TextUtils;
import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import com.gamelumi.sdk.base.BasePresenter;
import com.gamelumi.sdk.config.GameConst;
import com.gamelumi.sdk.config.HttpUrlConstants;
import com.gamelumi.sdk.config.StatusCode;
import com.gamelumi.sdk.interf.OnNetServiceListener;
import com.gamelumi.sdk.mvp.model.MemberInfo;
import com.gamelumi.sdk.mvp.model.RegResult;
import com.gamelumi.sdk.mvp.view.MemberLoginView;
import com.gamelumi.sdk.tools.GsonUtils;
import com.gamelumi.sdk.tools.Logger;
import com.gamelumi.sdk.tools.Md5Utils;
import com.gamelumi.sdk.tools.OkHttpClientHelper;
import com.gamelumi.sdk.tools.SpUtil;
import com.google.gson.JsonObject;
import java.io.IOException;

/* JADX INFO: loaded from: classes3.dex */
public class LoginPresenter implements BasePresenter<MemberLoginView> {
    private MemberLoginView mMemberLoginView;

    @Override // com.gamelumi.sdk.base.BasePresenter
    public void attachView(MemberLoginView memberLoginView) {
        this.mMemberLoginView = memberLoginView;
    }

    public void memberLogin(String str, String str2) {
        JsonObject jsonObject = new JsonObject();
        jsonObject.addProperty("loginId", str);
        jsonObject.addProperty("loginPwd", Md5Utils.getMd5(str2));
        jsonObject.addProperty(SDKConstants.PARAM_ACCESS_TOKEN, HttpUrlConstants.accessToken());
        OkHttpClientHelper.okPostJsonRequest(HttpUrlConstants.memberLogin(), jsonObject.toString(), new OnNetServiceListener() { // from class: com.gamelumi.sdk.mvp.presenter.LoginPresenter.1
            @Override // com.gamelumi.sdk.interf.OnNetServiceListener
            public void onResponse(String str3) {
                Logger.i("onResponse: >>> " + str3);
                RegResult regResult = (RegResult) GsonUtils.GsonToBean(str3, RegResult.class);
                if (regResult == null) {
                    LoginPresenter.this.mMemberLoginView.loginFailed(StatusCode.STATUS_CODE_PARAMS_PARSE_ERROR, str3);
                    return;
                }
                String resCode = regResult.getResCode();
                String resMsg = regResult.getResMsg();
                MemberInfo memberInfo = regResult.getMemberInfo();
                SpUtil.setUserInfo(str3);
                if (TextUtils.equals(StatusCode.STATUS_CODE_SUCCESS, resCode)) {
                    LoginPresenter.this.mMemberLoginView.loginSuccess(resCode, memberInfo);
                } else {
                    LoginPresenter.this.mMemberLoginView.loginFailed(resCode, resMsg);
                }
            }

            @Override // com.gamelumi.sdk.interf.OnNetServiceListener
            public void onFailure(String str3, IOException iOException) {
                Logger.i("onFailure: request>>> " + str3 + "  e >>> " + iOException.getLocalizedMessage());
                LoginPresenter.this.mMemberLoginView.loginFailed(HttpUrlConstants.SERVER_ERROR, HttpUrlConstants.SERVER_ERROR);
            }

            @Override // com.gamelumi.sdk.interf.OnNetServiceListener
            public void onNetDisconnected(String str3, String str4) {
                LoginPresenter.this.mMemberLoginView.loginFailed(StatusCode.STATUS_CODE_NETWORK_DISCONNECTED, HttpUrlConstants.NET_NO_LINKING);
            }
        });
    }

    public void authLoginByGoogle(String str) {
        JsonObject jsonObject = new JsonObject();
        jsonObject.addProperty(GameConst.ID_TOKEN, str);
        jsonObject.addProperty(SDKConstants.PARAM_ACCESS_TOKEN, HttpUrlConstants.accessToken());
        OkHttpClientHelper.okPostJsonRequest(HttpUrlConstants.gpVerfiy(), jsonObject.toString(), new OnNetServiceListener() { // from class: com.gamelumi.sdk.mvp.presenter.LoginPresenter.2
            @Override // com.gamelumi.sdk.interf.OnNetServiceListener
            public void onResponse(String str2) {
                Logger.i("onResponse: >>> " + str2);
                RegResult regResult = (RegResult) GsonUtils.GsonToBean(str2, RegResult.class);
                if (regResult == null) {
                    LoginPresenter.this.mMemberLoginView.loginFailed(StatusCode.STATUS_CODE_PARAMS_PARSE_ERROR, str2);
                    return;
                }
                String resCode = regResult.getResCode();
                String resMsg = regResult.getResMsg();
                MemberInfo memberInfo = regResult.getMemberInfo();
                SpUtil.setUserInfo(str2);
                if (TextUtils.equals(StatusCode.STATUS_CODE_SUCCESS, resCode)) {
                    LoginPresenter.this.mMemberLoginView.loginSuccess(resCode, memberInfo);
                } else {
                    LoginPresenter.this.mMemberLoginView.loginFailed(resCode, resMsg);
                }
            }

            @Override // com.gamelumi.sdk.interf.OnNetServiceListener
            public void onFailure(String str2, IOException iOException) {
                Logger.e("onFailure: >>> " + iOException.getMessage());
                LoginPresenter.this.mMemberLoginView.loginFailed(HttpUrlConstants.SERVER_ERROR, HttpUrlConstants.SERVER_ERROR);
            }

            @Override // com.gamelumi.sdk.interf.OnNetServiceListener
            public void onNetDisconnected(String str2, String str3) {
                LoginPresenter.this.mMemberLoginView.loginFailed(HttpUrlConstants.NET_NO_LINKING, HttpUrlConstants.NET_NO_LINKING);
            }
        });
    }

    public void authLoginByFacebook(String str) {
        JsonObject jsonObject = new JsonObject();
        jsonObject.addProperty(GameConst.ID_TOKEN, str);
        jsonObject.addProperty(SDKConstants.PARAM_ACCESS_TOKEN, HttpUrlConstants.accessToken());
        OkHttpClientHelper.okPostJsonRequest(HttpUrlConstants.fbVerfiy(), jsonObject.toString(), new OnNetServiceListener() { // from class: com.gamelumi.sdk.mvp.presenter.LoginPresenter.3
            @Override // com.gamelumi.sdk.interf.OnNetServiceListener
            public void onResponse(String str2) {
                Logger.i("onResponse: >>> " + str2);
                RegResult regResult = (RegResult) GsonUtils.GsonToBean(str2, RegResult.class);
                if (regResult == null) {
                    LoginPresenter.this.mMemberLoginView.loginFailed(StatusCode.STATUS_CODE_PARAMS_PARSE_ERROR, str2);
                    return;
                }
                String resCode = regResult.getResCode();
                String resMsg = regResult.getResMsg();
                MemberInfo memberInfo = regResult.getMemberInfo();
                SpUtil.setUserInfo(str2);
                if (TextUtils.equals(StatusCode.STATUS_CODE_SUCCESS, resCode)) {
                    LoginPresenter.this.mMemberLoginView.loginSuccess(resCode, memberInfo);
                } else {
                    LoginPresenter.this.mMemberLoginView.loginFailed(resCode, resMsg);
                }
            }

            @Override // com.gamelumi.sdk.interf.OnNetServiceListener
            public void onFailure(String str2, IOException iOException) {
                LoginPresenter.this.mMemberLoginView.loginFailed(HttpUrlConstants.SERVER_ERROR, HttpUrlConstants.SERVER_ERROR);
            }

            @Override // com.gamelumi.sdk.interf.OnNetServiceListener
            public void onNetDisconnected(String str2, String str3) {
                LoginPresenter.this.mMemberLoginView.loginFailed(HttpUrlConstants.NET_NO_LINKING, HttpUrlConstants.NET_NO_LINKING);
            }
        });
    }

    @Override // com.gamelumi.sdk.base.BasePresenter
    public void detachView() {
        this.mMemberLoginView = null;
    }
}
