package com.gamelumi.sdk.config;

import com.gamelumi.sdk.tools.Logger;
import com.gamelumi.sdk.tools.Md5Utils;
import com.gamelumi.sdk.tools.SpUtil;

/* JADX INFO: loaded from: classes3.dex */
public final class HttpUrlConstants {
    private static final String BASE_DEV_URL = "http://47.75.223.55:8209/";
    private static final String BASE_PUBLIC_URL = "http://auth.travellet.net/";
    public static final String COOKIE_DATA = "cookieData";
    public static final String NET_NO_LINKING = "Network disconnected,please check and try again ...";
    public static final String NET_ON_FAILURE = "netFaiure";
    public static final String SERVER_ERROR = "Exception occurred ,please try again ... ";

    public static String accessToken() {
        GameConfig gameConfigObtainConfig = SpUtil.obtainConfig();
        StringBuilder sb = new StringBuilder();
        if (gameConfigObtainConfig != null) {
            sb.append(gameConfigObtainConfig.appKey);
            sb.append("_v1.0.0_android");
        } else {
            sb.append("3JPvHb9vtI_OSFiC6IMvNrEM_v1.0.0_android");
        }
        return Md5Utils.getMd5(sb.toString());
    }

    public static String memberLogin() {
        if (Logger.isDebug()) {
            return "http://47.75.223.55:8209/member/login";
        }
        return "http://auth.travellet.net/member/login";
    }

    public static String fbVerfiy() {
        return "http://auth.travellet.net/extmember/fbverfiy";
    }

    public static String gpVerfiy() {
        if (Logger.isDebug()) {
            return "http://47.75.223.55:8209/extmember/ggverfiy";
        }
        return "http://auth.travellet.net/extmember/ggverfiy";
    }

    public static String memberReg() {
        if (Logger.isDebug()) {
            return "http://47.75.223.55:8209/member/reg";
        }
        return "http://auth.travellet.net/member/reg";
    }

    public static String findPassword() {
        Logger.isDebug();
        return "https://id.100d.mobi/forgetpassword";
    }

    public static String getTokenForBusiness(String str, String str2) {
        String str3 = "https://graph.facebook.com/v2.11/" + str + "?fields=token_for_business&access_token=" + str2;
        Logger.e("getTokenForBusiness >>> " + str3);
        return str3;
    }
}
