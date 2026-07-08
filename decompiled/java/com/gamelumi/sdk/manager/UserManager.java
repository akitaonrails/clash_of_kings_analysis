package com.gamelumi.sdk.manager;

import com.gamelumi.sdk.mvp.model.MemberInfo;
import com.gamelumi.sdk.tools.SpUtil;

/* JADX INFO: loaded from: classes3.dex */
public class UserManager {
    private UserManager() {
        throw new IllegalStateException("You can't get instance by this way ...");
    }

    public static boolean isLogin() {
        return getMemberInfo() != null;
    }

    public static String getUserId() {
        return isLogin() ? getMemberInfo().getMemberNo() : "";
    }

    public static String getAccount() {
        return isLogin() ? getMemberInfo().getLoginId() : "";
    }

    public static String getFullName() {
        return isLogin() ? getMemberInfo().getFullName() : "";
    }

    public static String getEmail() {
        return isLogin() ? getMemberInfo().getEmail() : "";
    }

    public static String getTelephone() {
        return isLogin() ? getMemberInfo().getTelphone() : "";
    }

    public static String getUserType() {
        return isLogin() ? getMemberInfo().getUserType() : "";
    }

    public static boolean logout() {
        return SpUtil.clear();
    }

    private static MemberInfo getMemberInfo() {
        return SpUtil.getMemberInfo();
    }
}
