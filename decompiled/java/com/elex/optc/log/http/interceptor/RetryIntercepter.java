package com.elex.optc.log.http.interceptor;

import com.elex.optc.log.LogUtil;
import java.io.IOException;
import okhttp3.Interceptor;
import okhttp3.Request;
import okhttp3.Response;

/* JADX INFO: loaded from: classes3.dex */
public class RetryIntercepter implements Interceptor {
    public int maxRetry;
    private int retryNum = 0;

    public RetryIntercepter(int i) {
        this.maxRetry = i;
    }

    @Override // okhttp3.Interceptor
    public Response intercept(Interceptor.Chain chain) throws IOException {
        int i;
        Request request = chain.request();
        LogUtil.d("RetryIntercepter", "retryNum=" + this.retryNum);
        Response responseProceed = chain.proceed(request);
        while (!responseProceed.isSuccessful() && (i = this.retryNum) < this.maxRetry) {
            this.retryNum = i + 1;
            LogUtil.d("RetryIntercepter while", "retryNum=" + this.retryNum);
            responseProceed = chain.proceed(request);
        }
        return responseProceed;
    }
}
