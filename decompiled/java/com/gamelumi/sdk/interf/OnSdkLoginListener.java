package com.gamelumi.sdk.interf;

import com.gamelumi.sdk.mvp.model.MemberInfo;

/* JADX INFO: loaded from: classes3.dex */
public interface OnSdkLoginListener {
    void onFailure(String str, String str2);

    void onSuccess(String str, MemberInfo memberInfo);
}
