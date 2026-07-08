package com.gamelumi.sdk.tools;

import android.content.SharedPreferences;
import android.text.TextUtils;
import com.gamelumi.sdk.base.GameSdkApplication;
import com.gamelumi.sdk.config.HttpUrlConstants;
import java.io.IOException;
import okhttp3.Interceptor;
import okhttp3.Request;
import okhttp3.Response;

/* JADX INFO: loaded from: classes3.dex */
public class AddCookiesInterceptor implements Interceptor {
    private static final String COOKIE_PREF = "cookies_prefs";

    @Override // okhttp3.Interceptor
    public Response intercept(Interceptor.Chain chain) throws IOException {
        Request request = chain.request();
        Request.Builder builderNewBuilder = request.newBuilder();
        String cookie = getCookie(request.url().getUrl(), request.url().host());
        if (!TextUtils.isEmpty(cookie)) {
            builderNewBuilder.addHeader("Cookie", cookie);
            Logger.i("interceptor addHeader Cookie: " + cookie);
        }
        return chain.proceed(builderNewBuilder.build());
    }

    private String getCookie(String str, String str2) {
        SharedPreferences sharedPreferences = GameSdkApplication.getApplication().getSharedPreferences(COOKIE_PREF, 0);
        String string = sharedPreferences.getString(str2, "");
        Logger.i("interceptor getCookie: " + string);
        SpUtil.setString(HttpUrlConstants.COOKIE_DATA, string);
        if (TextUtils.isEmpty(str2) || !sharedPreferences.contains(str2) || TextUtils.isEmpty(sharedPreferences.getString(str2, ""))) {
            return null;
        }
        return sharedPreferences.getString(str2, "");
    }
}
