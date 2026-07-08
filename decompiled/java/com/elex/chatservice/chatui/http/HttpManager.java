package com.elex.chatservice.chatui.http;

import com.elex.chatservice.chatui.http.HttpLoggingInterceptor;
import java.io.IOException;
import java.util.concurrent.TimeUnit;
import okhttp3.Interceptor;
import okhttp3.MediaType;
import okhttp3.OkHttpClient;
import okhttp3.Response;

/* JADX INFO: loaded from: classes.dex */
public class HttpManager {
    protected static final int CLIENT_ALL_TIMEOUT = 15;
    protected static final int CLIENT_TIMEOUT = 10;
    protected static final int DOWNLOAD_TIMEOUT = 30;
    public static final MediaType JSON = MediaType.parse("application/json; charset=utf-8");
    private OkHttpClient client;
    private HttpLoggingInterceptor clientLogger;
    private OkHttpClient heavyClient;
    private HttpLoggingInterceptor heavyClientLogger;
    private OkHttpClient retryClient;

    private static class Instance {
        public static final HttpManager instance = new HttpManager();

        private Instance() {
        }
    }

    public static HttpManager getInstance() {
        return Instance.instance;
    }

    private HttpManager() {
        HttpLoggingInterceptor httpLoggingInterceptor = new HttpLoggingInterceptor();
        this.clientLogger = httpLoggingInterceptor;
        httpLoggingInterceptor.setLevel(HttpLoggingInterceptor.Level.NONE);
        this.client = new OkHttpClient.Builder().callTimeout(15L, TimeUnit.SECONDS).addInterceptor(this.clientLogger).build();
        HttpLoggingInterceptor httpLoggingInterceptor2 = new HttpLoggingInterceptor();
        this.heavyClientLogger = httpLoggingInterceptor2;
        httpLoggingInterceptor2.setLevel(HttpLoggingInterceptor.Level.NONE);
        this.heavyClient = new OkHttpClient.Builder().connectTimeout(30L, TimeUnit.SECONDS).writeTimeout(30L, TimeUnit.SECONDS).readTimeout(30L, TimeUnit.SECONDS).addInterceptor(this.heavyClientLogger).build();
    }

    public void setDebugMode(boolean z) {
        if (z) {
            this.clientLogger.setLevel(HttpLoggingInterceptor.Level.BODY);
            this.heavyClientLogger.setLevel(HttpLoggingInterceptor.Level.BODY);
        } else {
            this.clientLogger.setLevel(HttpLoggingInterceptor.Level.NONE);
            this.heavyClientLogger.setLevel(HttpLoggingInterceptor.Level.NONE);
        }
    }

    public OkHttpClient getHttpClient() {
        return this.client;
    }

    public OkHttpClient getRetryClient() {
        if (this.retryClient == null) {
            this.retryClient = new OkHttpClient.Builder().callTimeout(15L, TimeUnit.SECONDS).addInterceptor(this.clientLogger).addInterceptor(new OkhttpRetryInterceptor(3)).build();
        }
        return this.retryClient;
    }

    public OkHttpClient getDownloadHttpClient() {
        return this.heavyClient;
    }

    public OkHttpClient getTranslateHttpClient() {
        return this.client;
    }

    public OkHttpClient getUploadHttpClient() {
        return this.heavyClient;
    }

    public static class OkhttpRetryInterceptor implements Interceptor {
        private int maxRetry;

        public OkhttpRetryInterceptor(int i) {
            this.maxRetry = i;
        }

        @Override // okhttp3.Interceptor
        public Response intercept(Interceptor.Chain chain) throws IOException {
            return retry(chain, 0);
        }

        Response retry(Interceptor.Chain chain, int i) {
            try {
                try {
                    return chain.proceed(chain.request());
                } catch (Exception unused) {
                    if (this.maxRetry > i) {
                        retry(chain, i + 1);
                    }
                    return null;
                }
            } catch (Throwable unused2) {
                return null;
            }
        }
    }
}
