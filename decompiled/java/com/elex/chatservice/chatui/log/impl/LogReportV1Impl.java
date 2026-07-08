package com.elex.chatservice.chatui.log.impl;

import android.util.Log;
import com.elex.chatservice.chatui.http.HttpManager;
import com.elex.chatservice.chatui.log.SDKLog;
import java.io.IOException;
import okhttp3.Call;
import okhttp3.Callback;
import okhttp3.MediaType;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class LogReportV1Impl implements LogReportInterface {
    private static final MediaType JSON = MediaType.parse("application/json; charset=utf-8");
    private static final String TAG = "LogReportV1Impl";
    private String mUrl;

    LogReportV1Impl(String str) {
        this.mUrl = str;
    }

    @Override // com.elex.chatservice.chatui.log.impl.LogReportInterface
    public void reportError(String str, String str2, JSONObject jSONObject) {
        try {
            reportError(getParam(str, str2, jSONObject));
        } catch (Exception e) {
            Log.e(TAG, "reportError error:", e);
        }
    }

    @Override // com.elex.chatservice.chatui.log.impl.LogReportInterface
    public void reportError(JSONObject jSONObject) {
        try {
            HttpManager.getInstance().getHttpClient().newCall(new Request.Builder().url(this.mUrl).post(RequestBody.create(JSON, jSONObject.toString())).build()).enqueue(new Callback() { // from class: com.elex.chatservice.chatui.log.impl.LogReportV1Impl.1
                @Override // okhttp3.Callback
                public void onFailure(Call call, IOException iOException) {
                    Log.d(LogReportV1Impl.TAG, "reportError:onFailure." + iOException.getMessage());
                }

                @Override // okhttp3.Callback
                public void onResponse(Call call, Response response) {
                    Log.d(LogReportV1Impl.TAG, "reportError:onResponse.response.code:" + response.code());
                    response.close();
                }
            });
        } catch (Exception e) {
            Log.e(TAG, "reportError error:", e);
        }
    }

    @Override // com.elex.chatservice.chatui.log.impl.LogReportInterface
    public void reportChat(JSONObject jSONObject) {
        SDKLog.d(TAG, "reportChat");
        reportError(jSONObject);
    }

    private JSONObject getParam(String str, String str2, JSONObject jSONObject) {
        JSONObject jSONObject2 = new JSONObject();
        try {
            jSONObject2.put(str, getParam(str2, jSONObject));
        } catch (Exception e) {
            Log.e(TAG, "getParam error:", e);
        }
        return jSONObject2;
    }

    private JSONObject getParam(String str, JSONObject jSONObject) throws JSONException {
        JSONObject jSONObject2 = new JSONObject();
        jSONObject2.put("url", str);
        jSONObject2.put("param", jSONObject);
        return jSONObject2;
    }
}
