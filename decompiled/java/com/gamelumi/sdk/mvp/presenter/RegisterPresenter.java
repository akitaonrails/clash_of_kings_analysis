package com.gamelumi.sdk.mvp.presenter;

import android.text.TextUtils;
import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import com.gamelumi.sdk.base.BasePresenter;
import com.gamelumi.sdk.config.HttpUrlConstants;
import com.gamelumi.sdk.config.StatusCode;
import com.gamelumi.sdk.interf.OnNetServiceListener;
import com.gamelumi.sdk.mvp.model.MemberInfo;
import com.gamelumi.sdk.mvp.model.RegResult;
import com.gamelumi.sdk.mvp.view.MemberRegView;
import com.gamelumi.sdk.tools.GsonUtils;
import com.gamelumi.sdk.tools.Logger;
import com.gamelumi.sdk.tools.Md5Utils;
import com.gamelumi.sdk.tools.OkHttpClientHelper;
import com.gamelumi.sdk.tools.SpUtil;
import com.google.gson.JsonObject;
import java.io.IOException;

/* JADX INFO: loaded from: classes3.dex */
public class RegisterPresenter implements BasePresenter<MemberRegView> {
    private MemberRegView mRegView;

    @Override // com.gamelumi.sdk.base.BasePresenter
    public void attachView(MemberRegView memberRegView) {
        this.mRegView = memberRegView;
    }

    public void memberReg(String str, String str2, String str3, String str4, String str5) {
        JsonObject jsonObject = new JsonObject();
        jsonObject.addProperty("loginId", str);
        jsonObject.addProperty("loginPwd", Md5Utils.getMd5(str2));
        jsonObject.addProperty("fullName", str3);
        jsonObject.addProperty("email", str4);
        jsonObject.addProperty("telphone", str5);
        jsonObject.addProperty(SDKConstants.PARAM_ACCESS_TOKEN, HttpUrlConstants.accessToken());
        OkHttpClientHelper.okPostJsonRequest(HttpUrlConstants.memberReg(), jsonObject.toString(), new OnNetServiceListener() { // from class: com.gamelumi.sdk.mvp.presenter.RegisterPresenter.1
            @Override // com.gamelumi.sdk.interf.OnNetServiceListener
            public void onResponse(String str6) {
                Logger.i("onResponse: >>> " + str6);
                RegResult regResult = (RegResult) GsonUtils.GsonToBean(str6, RegResult.class);
                if (regResult == null) {
                    RegisterPresenter.this.mRegView.regFailed(StatusCode.STATUS_CODE_PARAMS_PARSE_ERROR, str6);
                    return;
                }
                String resCode = regResult.getResCode();
                String resMsg = regResult.getResMsg();
                MemberInfo memberInfo = regResult.getMemberInfo();
                SpUtil.setUserInfo(str6);
                if (TextUtils.equals(StatusCode.STATUS_CODE_SUCCESS, resCode)) {
                    RegisterPresenter.this.mRegView.regSuccess(resCode, memberInfo);
                } else {
                    RegisterPresenter.this.mRegView.regFailed(resCode, resMsg);
                }
            }

            @Override // com.gamelumi.sdk.interf.OnNetServiceListener
            public void onFailure(String str6, IOException iOException) {
                Logger.i("onFailure: request>>> " + str6 + "  e >>> " + iOException.getLocalizedMessage());
                RegisterPresenter.this.mRegView.regFailed(StatusCode.STATUS_CODE_API_EXCEPTION, HttpUrlConstants.SERVER_ERROR);
            }

            @Override // com.gamelumi.sdk.interf.OnNetServiceListener
            public void onNetDisconnected(String str6, String str7) {
                RegisterPresenter.this.mRegView.regFailed(StatusCode.STATUS_CODE_NETWORK_DISCONNECTED, HttpUrlConstants.NET_NO_LINKING);
            }
        });
    }

    @Override // com.gamelumi.sdk.base.BasePresenter
    public void detachView() {
        this.mRegView = null;
    }
}
