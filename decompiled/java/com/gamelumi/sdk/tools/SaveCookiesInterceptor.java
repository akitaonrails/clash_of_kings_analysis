package com.gamelumi.sdk.tools;

import android.content.SharedPreferences;
import android.text.TextUtils;
import com.gamelumi.sdk.base.GameSdkApplication;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import okhttp3.Interceptor;
import okhttp3.Request;
import okhttp3.Response;

/* JADX INFO: loaded from: classes3.dex */
public class SaveCookiesInterceptor implements Interceptor {
    private static final String COOKIE_PREF = "cookies_prefs";

    @Override // okhttp3.Interceptor
    public Response intercept(Interceptor.Chain chain) throws IOException {
        Request request = chain.request();
        Response responseProceed = chain.proceed(request);
        if (!responseProceed.headers("set-cookie").isEmpty()) {
            saveCookie(request.url().getUrl(), request.url().host(), encodeCookie(responseProceed.headers("set-cookie")));
        }
        return responseProceed;
    }

    private String encodeCookie(List<String> list) {
        StringBuilder sb = new StringBuilder();
        ArrayList arrayList = new ArrayList();
        Iterator<String> it = list.iterator();
        while (it.hasNext()) {
            for (String str : it.next().split(";")) {
                if (!arrayList.contains(str)) {
                    arrayList.add(str);
                }
            }
        }
        Iterator it2 = arrayList.iterator();
        while (it2.hasNext()) {
            sb.append((String) it2.next());
            sb.append(";");
        }
        int iLastIndexOf = sb.lastIndexOf(";");
        if (sb.length() - 1 == iLastIndexOf) {
            sb.deleteCharAt(iLastIndexOf);
        }
        return sb.toString();
    }

    private void saveCookie(String str, String str2, String str3) {
        SharedPreferences.Editor editorEdit = GameSdkApplication.getApplication().getSharedPreferences(COOKIE_PREF, 0).edit();
        if (TextUtils.isEmpty(str)) {
            throw new NullPointerException("url is null.");
        }
        editorEdit.putString(str, str3);
        if (!TextUtils.isEmpty(str2)) {
            editorEdit.putString(str2, str3);
        }
        editorEdit.apply();
    }
}
