package com.naver.glink.android.sdk.login.neoid;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.text.TextUtils;
import android.util.Log;
import android.widget.Toast;
import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.android.volley.Response;
import com.android.volley.toolbox.StringRequest;
import com.google.gson.GsonBuilder;
import com.naver.glink.android.sdk.Glink;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.f;
import com.naver.glink.android.sdk.api.CacheRequests;
import com.naver.glink.android.sdk.api.GResponses;
import com.naver.glink.android.sdk.api.listener.RequestListener;
import com.naver.glink.android.sdk.api.request.RequestHelper;
import com.naver.glink.android.sdk.api.request.VolleyQueue;
import com.naver.glink.android.sdk.login.neoid.NeoIdInAppBrowserActivity;
import java.util.HashMap;

/* JADX INFO: loaded from: classes5.dex */
public class NeoIdSdkManager {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static String f161a = "NeoIdSdkManager";
    private static Context b;
    private static Glink.OnLoggedInListener c;

    public enum NeoIdTokenState {
        NEED_INIT,
        NEED_LOGIN,
        OK
    }

    public static String a() {
        return "0.1.11";
    }

    public static void a(Context context) {
        b = context.getApplicationContext();
    }

    public static void b() {
        c = null;
    }

    public static NeoIdTokenState c() {
        Context context = b;
        if (context == null) {
            return NeoIdTokenState.NEED_INIT;
        }
        if (TextUtils.isEmpty(c.a(context))) {
            return NeoIdTokenState.NEED_LOGIN;
        }
        return NeoIdTokenState.OK;
    }

    public static String d() {
        return c.a(b);
    }

    public static void e() {
        c.a(b, "");
        c.b(b, "");
    }

    public static void a(final Activity activity, final Glink.OnLoggedInListener onLoggedInListener) {
        if (!f.a(activity)) {
            Toast.makeText(activity, R.string.network_error, 1).show();
        } else {
            CacheRequests.connectionsRequest.execute(activity, new RequestListener<GResponses.ConnectionsResponse>() { // from class: com.naver.glink.android.sdk.login.neoid.NeoIdSdkManager.1
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onSuccess(GResponses.ConnectionsResponse connectionsResponse) {
                    NeoIdSdkManager.b(activity, onLoggedInListener, connectionsResponse);
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void b(Activity activity, Glink.OnLoggedInListener onLoggedInListener, GResponses.ConnectionsResponse connectionsResponse) {
        c = onLoggedInListener;
        HashMap map = new HashMap();
        map.put("cafeId", String.valueOf(com.naver.glink.android.sdk.c.d().e.f131a));
        if (CacheRequests.getChannelId() != -1) {
            map.put("channelId", String.valueOf(CacheRequests.getChannelId()));
        }
        map.put(AuthorizationResponseParser.CLIENT_ID_STATE, com.naver.glink.android.sdk.c.d().e.b);
        map.put("timeZoneId", RequestHelper.getTimeZoneId());
        map.put("langCode", RequestHelper.getSystemLangCode());
        String str = connectionsResponse.optional.apis.getLogin() + "?" + RequestHelper.makeQueryString(map);
        String str2 = connectionsResponse.optional.apis.finish_path;
        Intent intent = new Intent(activity, (Class<?>) NeoIdInAppBrowserActivity.class);
        intent.putExtra("url", str);
        intent.putExtra(NeoIdInAppBrowserActivity.c.c, str2);
        activity.startActivity(intent);
    }

    static void a(String str) {
        VolleyQueue.getInstance(b).getRequestQueue().add(new StringRequest(str, new Response.Listener<String>() { // from class: com.naver.glink.android.sdk.login.neoid.NeoIdSdkManager.2
            @Override // com.android.volley.Response.Listener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onResponse(String str2) {
                try {
                    GResponses.LoginResponse loginResponse = (GResponses.LoginResponse) new GsonBuilder().create().fromJson(str2, GResponses.LoginResponse.class);
                    if (loginResponse.isSuccess()) {
                        String str3 = loginResponse.rtn_data.token;
                        if (!TextUtils.isEmpty(str3)) {
                            c.a(NeoIdSdkManager.b, str3);
                            c.b(NeoIdSdkManager.b, loginResponse.rtn_data.sns_cd);
                        }
                        NeoIdSdkManager.a(loginResponse.isSuccess());
                    }
                } catch (Exception e) {
                    Log.e(NeoIdSdkManager.f161a, "exception: " + e);
                }
            }
        }, null));
    }

    static void a(boolean z) {
        Glink.OnLoggedInListener onLoggedInListener = c;
        if (onLoggedInListener != null) {
            onLoggedInListener.onLoggedIn(z);
            c = null;
        }
    }
}
