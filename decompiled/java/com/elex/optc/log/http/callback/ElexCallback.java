package com.elex.optc.log.http.callback;

import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.elex.optc.log.LogUtil;
import java.io.IOException;
import okhttp3.Call;
import okhttp3.Response;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes3.dex */
public abstract class ElexCallback extends Callback<String> {
    public abstract void onFailed();

    public abstract void onSuccess();

    @Override // com.elex.optc.log.http.callback.Callback
    public String parseNetworkResponse(Response response, int i) throws IOException {
        return response.body().string();
    }

    @Override // com.elex.optc.log.http.callback.Callback
    public void onError(Call call, Exception exc, int i) {
        LogUtil.e("OPT.HTTP", "onError exception : " + exc.getMessage());
        onFailed();
    }

    @Override // com.elex.optc.log.http.callback.Callback
    public void onResponse(String str, int i) {
        LogUtil.d("OPT.HTTP", "onResponse : " + str);
        try {
            int iOptInt = new JSONObject(str).optInt(AuthorizationResponseParser.CODE);
            if (iOptInt == 0) {
                onSuccess();
            } else {
                onFailed();
                LogUtil.e("OPT.HTTP", "onResponse error code = " + iOptInt);
            }
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }
}
