package com.naver.glink.android.sdk;

import android.app.Activity;
import android.text.TextUtils;
import android.widget.Toast;
import com.android.volley.VolleyError;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.api.listener.RequestListener;
import com.naver.glink.android.sdk.api.request.GRequests;
import com.naver.glink.android.sdk.api.request.Requests;
import com.naver.glink.android.sdk.configure.SdkBuildPhase;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes5.dex */
public class Statistics {
    public static final String CURRENCY_DOLLAR = "DOLLAR";
    public static final String CURRENCY_NONE = "NONE";
    public static final String CURRENCY_WON = "WON";
    public static final String MARKET_APPLE = "APPLE";
    public static final String MARKET_GOOGLE = "GOOGLE";
    public static final String MARKET_NONE = "NONE";
    public static final String MARKET_ONE = "ONE";

    static void sendRequest(String str) {
        Activity activityK = c.k();
        if (activityK == null) {
            return;
        }
        if (c.f()) {
            Requests.executeStaticsRequest(activityK, str);
        } else if (c.g()) {
            GRequests.executeStaticsRequest(activityK, str);
        }
    }

    private static void send(Map<String, String> map) {
        final Activity activityK = c.k();
        if (activityK == null) {
            return;
        }
        RequestListener<Responses.SuccessResponse> requestListener = c.d().b != SdkBuildPhase.REAL ? new RequestListener<Responses.SuccessResponse>() { // from class: com.naver.glink.android.sdk.Statistics.1
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(Responses.SuccessResponse successResponse) {
                Toast.makeText(activityK, successResponse.getMessage(), 1).show();
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onFailure(Responses.SuccessResponse successResponse, VolleyError volleyError) {
                Activity activity = activityK;
                Toast.makeText(activity, Response.getErrorMessage(activity, successResponse), 1).show();
            }
        } : null;
        if (c.f()) {
            Requests.gameStatisticsRequest(map).execute(activityK, requestListener);
        }
    }

    public static void sendNewUser(String str, String str2) {
        HashMap map = new HashMap();
        map.put("logType", "NU");
        map.put("gameUserId", str);
        if (!TextUtils.isEmpty(str2)) {
            map.put("market", str2);
        }
        send(map);
    }

    public static void sendPayUser(String str, double d, String str2, String str3, String str4) {
        HashMap map = new HashMap();
        map.put("logType", "PU");
        map.put("gameUserId", str);
        map.put("pay", String.valueOf(d));
        if (!TextUtils.isEmpty(str2)) {
            map.put("productCode", str2);
        }
        if (!TextUtils.isEmpty(str3)) {
            map.put(FirebaseAnalytics.Param.CURRENCY, str3);
        }
        if (!TextUtils.isEmpty(str4)) {
            map.put("market", str4);
        }
        send(map);
    }

    public static void sendPageVisit(String str) {
        HashMap map = new HashMap();
        map.put("logType", "PV");
        map.put("gameUserId", str);
        send(map);
    }
}
