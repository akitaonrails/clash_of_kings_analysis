package com.sobot.web.http;

import com.appcoins.sdk.billing.analytics.AnalyticsSuperLabels;
import com.elex.timeline.view.fragment.TimelineFragment;
import com.google.firebase.messaging.Constants;
import com.naver.glink.android.sdk.a;
import com.sobot.web.utils.LogUtils;
import java.io.IOException;
import java.util.Map;
import java.util.concurrent.TimeUnit;
import okhttp3.Call;
import okhttp3.FormBody;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.Response;
import okhttp3.logging.HttpLoggingInterceptor;

/* JADX INFO: loaded from: classes5.dex */
public class HttpClient {
    private static final long CONNECT_TIMEOUT = 10;
    private static final long READ_TIMEOUT = 30;
    private static final long WRITE_TIMEOUT = 30;
    private static HttpClient instance;
    private OkHttpClient client;

    public interface Callback {
        void onFailure(String str);

        void onSuccess(String str);
    }

    private HttpClient() {
        HttpLoggingInterceptor httpLoggingInterceptor = new HttpLoggingInterceptor();
        httpLoggingInterceptor.setLevel(HttpLoggingInterceptor.Level.BODY);
        this.client = new OkHttpClient.Builder().connectTimeout(CONNECT_TIMEOUT, TimeUnit.SECONDS).readTimeout(30L, TimeUnit.SECONDS).writeTimeout(30L, TimeUnit.SECONDS).addInterceptor(httpLoggingInterceptor).build();
    }

    public static synchronized HttpClient getInstance() {
        if (instance == null) {
            instance = new HttpClient();
        }
        return instance;
    }

    public void get(String str, final Callback callback) {
        this.client.newCall(new Request.Builder().url(str).get().build()).enqueue(new okhttp3.Callback() { // from class: com.sobot.web.http.HttpClient.1
            @Override // okhttp3.Callback
            public void onFailure(Call call, IOException iOException) {
                callback.onFailure(iOException.getMessage());
            }

            @Override // okhttp3.Callback
            public void onResponse(Call call, Response response) throws IOException {
                if (response.isSuccessful()) {
                    callback.onSuccess(response.body().string());
                } else {
                    callback.onFailure("HTTP Error: " + response.code());
                }
            }
        });
    }

    public void post(String str, Map<String, Object> map, String str2, String str3, String str4, final Callback callback) {
        FormBody.Builder builder = new FormBody.Builder();
        if (map != null) {
            for (Map.Entry<String, Object> entry : map.entrySet()) {
                if (entry.getValue() != null) {
                    builder.add(entry.getKey(), entry.getValue().toString());
                }
            }
        }
        this.client.newCall(new Request.Builder().url(str).post(builder.build()).addHeader(Constants.MessagePayloadKeys.FROM, "2").addHeader("version", a.f).addHeader("appId", str2).addHeader("partnerId", str3).addHeader(TimelineFragment.SORT_TYPE_LATEST, System.currentTimeMillis() + "").addHeader("locale", str4).addHeader(AnalyticsSuperLabels.LANGUAGE, str4).build()).enqueue(new okhttp3.Callback() { // from class: com.sobot.web.http.HttpClient.2
            @Override // okhttp3.Callback
            public void onFailure(Call call, IOException iOException) {
                callback.onFailure(iOException.getMessage());
            }

            @Override // okhttp3.Callback
            public void onResponse(Call call, Response response) throws IOException {
                if (response.isSuccessful()) {
                    String strString = response.body().string();
                    LogUtils.d("result:" + strString);
                    callback.onSuccess(strString);
                    return;
                }
                callback.onFailure("HTTP Error: " + response.code());
            }
        });
    }
}
