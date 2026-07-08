package com.gamelumi.sdk.mvp.view;

import com.gamelumi.sdk.base.BaseView;
import com.gamelumi.sdk.mvp.model.MemberInfo;

/* JADX INFO: loaded from: classes3.dex */
public interface MemberLoginView extends BaseView {
    void loginFailed(String str, String str2);

    void loginSuccess(String str, MemberInfo memberInfo);
}
