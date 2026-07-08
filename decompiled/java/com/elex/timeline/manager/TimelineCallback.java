package com.elex.timeline.manager;

import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.elex.optc.log.LogUtil;
import com.elex.optc.log.http.callback.Callback;
import java.io.IOException;
import okhttp3.Call;
import okhttp3.Response;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public abstract class TimelineCallback extends Callback<String> {
    private static final String TAG = "TimelineCallback";

    public abstract void onFailed(int i, String str);

    public abstract void onFinish();

    public abstract void onSuccess(String str);

    @Override // com.elex.optc.log.http.callback.Callback
    public String parseNetworkResponse(Response response, int i) throws IOException {
        return response.body().string();
    }

    @Override // com.elex.optc.log.http.callback.Callback
    public void onError(Call call, Exception exc, int i) {
        LogUtil.e(TAG, "onError exception : " + exc.getMessage());
        onFailed(i, exc.getMessage());
        onFinish();
    }

    @Override // com.elex.optc.log.http.callback.Callback
    public void onResponse(String str, int i) {
        LogUtil.d(TAG, "onResponse : " + str);
        try {
            JSONObject jSONObject = new JSONObject(str);
            int iOptInt = jSONObject.optInt(AuthorizationResponseParser.CODE);
            if (iOptInt == 0) {
                onSuccess(str);
            } else {
                onFailed(-1, jSONObject.optString(AuthorizationResponseParser.CODE));
                LogUtil.e(TAG, "onResponse error code = " + iOptInt);
            }
            onFinish();
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}
