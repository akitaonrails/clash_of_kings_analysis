package com.gamelumi.sdk.mvp.view;

import com.gamelumi.sdk.base.BaseView;
import com.gamelumi.sdk.mvp.model.MemberInfo;

/* JADX INFO: loaded from: classes3.dex */
public interface MemberRegView extends BaseView {
    void regFailed(String str, String str2);

    void regSuccess(String str, MemberInfo memberInfo);
}
