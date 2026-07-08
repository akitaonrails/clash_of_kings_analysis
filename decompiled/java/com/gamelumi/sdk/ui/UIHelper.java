package com.gamelumi.sdk.ui;

import android.content.Context;
import android.content.Intent;
import com.gamelumi.sdk.config.GameConst;
import com.gamelumi.sdk.mvp.model.MemberInfo;

/* JADX INFO: loaded from: classes3.dex */
public class UIHelper {
    public static void startMemberLogin(Context context) {
        context.startActivity(new Intent(context, (Class<?>) MemberLoginActivity.class));
    }

    public static void startMemberReg(Context context) {
        context.startActivity(new Intent(context, (Class<?>) MemberRegActivity.class));
    }

    public static void startFindPassword(Context context) {
        context.startActivity(new Intent(context, (Class<?>) FindPassportActivity.class));
    }

    public static void startRegInfo(Context context, String str, MemberInfo memberInfo) {
        Intent intent = new Intent(context, (Class<?>) MemberInfoActivity.class);
        intent.putExtra(GameConst.REGISTER_RESULT_STATE_CODE, str);
        intent.putExtra(GameConst.REGISTER_RESULT_MEMBER_INFO, memberInfo);
        context.startActivity(intent);
    }
}
