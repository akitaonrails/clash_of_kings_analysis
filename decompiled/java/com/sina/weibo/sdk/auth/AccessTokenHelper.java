package com.sina.weibo.sdk.auth;

import android.content.Context;
import android.content.SharedPreferences;
import android.text.TextUtils;
import com.sina.weibo.sdk.g;
import com.sina.weibo.sdk.k;
import com.sina.weibo.sdk.q;
import com.sina.weibo.sdk.s;
import java.util.concurrent.ThreadPoolExecutor;

/* JADX INFO: loaded from: classes5.dex */
public class AccessTokenHelper {
    private static final String PREFERENCES_NAME = "com_weibo_sdk_android";

    public class a implements s<String> {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        public final /* synthetic */ Context f526a;

        public a(Context context) {
            this.f526a = context;
        }
    }

    public static void clearAccessToken(Context context) {
        if (context == null) {
            return;
        }
        SharedPreferences.Editor editorEdit = context.getSharedPreferences(PREFERENCES_NAME, 0).edit();
        editorEdit.clear();
        editorEdit.apply();
    }

    public static Oauth2AccessToken readAccessToken(Context context) {
        if (context == null) {
            return null;
        }
        Oauth2AccessToken oauth2AccessToken = new Oauth2AccessToken();
        SharedPreferences sharedPreferences = context.getSharedPreferences(PREFERENCES_NAME, 0);
        oauth2AccessToken.setUid(sharedPreferences.getString("uid", ""));
        oauth2AccessToken.setScreenName(sharedPreferences.getString(Oauth2AccessToken.KEY_SCREEN_NAME, ""));
        oauth2AccessToken.setAccessToken(sharedPreferences.getString("access_token", ""));
        oauth2AccessToken.setRefreshToken(sharedPreferences.getString("refresh_token", ""));
        oauth2AccessToken.setExpiresTime(sharedPreferences.getLong("expires_in", 0L));
        return oauth2AccessToken;
    }

    public static void refreshAccessToken(Context context, String str) {
        Oauth2AccessToken accessToken = readAccessToken(context);
        if (accessToken != null) {
            q qVar = new q(str, accessToken, new a(context));
            ThreadPoolExecutor threadPoolExecutor = g.a.f537a.f536a.f533a;
            if (qVar.f541a != 1) {
                int iA = k.a(qVar.f541a);
                if (iA == 1) {
                    throw new IllegalStateException("Cannot execute task: the task is already running.");
                }
                if (iA == 2) {
                    throw new IllegalStateException("Cannot execute task: the task has already been executed (a task can be executed only once)");
                }
            }
            qVar.f541a = 2;
            qVar.b.getClass();
            qVar.b.getClass();
            threadPoolExecutor.execute(qVar.c);
        }
    }

    public static void writeAccessToken(Context context, Oauth2AccessToken oauth2AccessToken) {
        if (context == null || oauth2AccessToken == null || TextUtils.isEmpty(oauth2AccessToken.getAccessToken())) {
            return;
        }
        SharedPreferences.Editor editorEdit = context.getSharedPreferences(PREFERENCES_NAME, 0).edit();
        editorEdit.putString("uid", oauth2AccessToken.getUid());
        editorEdit.putString(Oauth2AccessToken.KEY_SCREEN_NAME, oauth2AccessToken.getScreenName());
        editorEdit.putString("access_token", oauth2AccessToken.getAccessToken());
        editorEdit.putString("refresh_token", oauth2AccessToken.getRefreshToken());
        editorEdit.putLong("expires_in", oauth2AccessToken.getExpiresTime());
        editorEdit.apply();
    }
}
