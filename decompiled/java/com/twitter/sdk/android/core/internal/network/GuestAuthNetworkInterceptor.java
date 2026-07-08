package com.twitter.sdk.android.core.internal.network;

import java.io.IOException;
import okhttp3.Interceptor;
import okhttp3.Response;
import org.apache.http.HttpStatus;

/* JADX INFO: loaded from: classes3.dex */
public class GuestAuthNetworkInterceptor implements Interceptor {
    @Override // okhttp3.Interceptor
    public Response intercept(Interceptor.Chain chain) throws IOException {
        Response responseProceed = chain.proceed(chain.request());
        return responseProceed.code() == 403 ? responseProceed.newBuilder().code(HttpStatus.SC_UNAUTHORIZED).build() : responseProceed;
    }
}
