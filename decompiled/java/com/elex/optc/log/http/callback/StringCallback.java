package com.elex.optc.log.http.callback;

import java.io.IOException;
import okhttp3.Response;

/* JADX INFO: loaded from: classes3.dex */
public abstract class StringCallback extends Callback<String> {
    @Override // com.elex.optc.log.http.callback.Callback
    public String parseNetworkResponse(Response response, int i) throws IOException {
        return response.body().string();
    }
}
