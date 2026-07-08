package com.gamelumi.sdk.tools;

import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import com.alibaba.fastjson.support.spring.FastJsonJsonView;
import com.gamelumi.sdk.base.GameSdkApplication;
import com.gamelumi.sdk.config.HttpUrlConstants;
import com.gamelumi.sdk.config.StatusCode;
import com.gamelumi.sdk.interf.OnNetServiceListener;
import com.google.gson.Gson;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.TimeUnit;
import okhttp3.Call;
import okhttp3.Callback;
import okhttp3.FormBody;
import okhttp3.MediaType;
import okhttp3.OkHttpClient;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;

/* JADX INFO: loaded from: classes3.dex */
public class OkHttpClientHelper {
    private static final String TAG = "OkHttpClientHelper";
    private static volatile OkHttpClientHelper httpClientHelper;
    private static OkHttpClient okHttpClient;
    private boolean checkNet;
    private Handler mHandler;

    private OkHttpClientHelper() {
        okHttpClient = new OkHttpClient.Builder().connectTimeout(15L, TimeUnit.SECONDS).readTimeout(15L, TimeUnit.SECONDS).writeTimeout(15L, TimeUnit.SECONDS).build();
        this.mHandler = new Handler(Looper.getMainLooper());
    }

    private static OkHttpClientHelper getInstance() {
        if (httpClientHelper == null) {
            httpClientHelper = new OkHttpClientHelper();
        }
        return httpClientHelper;
    }

    public static void doGetFormRequest(String str, Map<String, String> map, OnNetServiceListener onNetServiceListener) {
        getInstance().doGetRequest(str, map, onNetServiceListener);
    }

    public static void doPostFormRequest(String str, Map<String, String> map, OnNetServiceListener onNetServiceListener) {
        getInstance().doPostRequest(str, map, onNetServiceListener);
    }

    public static void okPostJsonRequest(String str, String str2, OnNetServiceListener onNetServiceListener) {
        getInstance().doPostJsonRequest(str, str2, onNetServiceListener);
    }

    public static void okGetRequest(String str, OnNetServiceListener onNetServiceListener) {
        getInstance().getMethod(str, onNetServiceListener);
    }

    private void doGetRequest(String str, Map<String, String> map, final OnNetServiceListener onNetServiceListener) {
        if (map == null) {
            map = new HashMap<>();
        }
        okHttpClient.newCall(new Request.Builder().url(urlJoint(str, map)).build()).enqueue(new Callback() { // from class: com.gamelumi.sdk.tools.OkHttpClientHelper.1
            @Override // okhttp3.Callback
            public void onFailure(Call call, IOException iOException) {
                OkHttpClientHelper.this.deliverDataFailure(HttpUrlConstants.NET_ON_FAILURE, iOException, onNetServiceListener);
            }

            @Override // okhttp3.Callback
            public void onResponse(Call call, Response response) throws IOException {
                if (response.isSuccessful()) {
                    OkHttpClientHelper.this.deliverDataSuccess(response.body().string(), onNetServiceListener);
                } else {
                    throw new IOException(response + "");
                }
            }
        });
    }

    private void getMethod(String str, final OnNetServiceListener onNetServiceListener) {
        okHttpClient.newCall(new Request.Builder().url(str).build()).enqueue(new Callback() { // from class: com.gamelumi.sdk.tools.OkHttpClientHelper.2
            @Override // okhttp3.Callback
            public void onFailure(Call call, IOException iOException) {
                OkHttpClientHelper.this.deliverDataFailure(HttpUrlConstants.NET_ON_FAILURE, iOException, onNetServiceListener);
            }

            @Override // okhttp3.Callback
            public void onResponse(Call call, Response response) throws IOException {
                if (!response.isSuccessful()) {
                    OkHttpClientHelper.this.deliverDataSuccess("请求异常", onNetServiceListener);
                } else {
                    OkHttpClientHelper.this.deliverDataSuccess(response.body().string(), onNetServiceListener);
                }
            }
        });
    }

    private void doPostRequest(String str, Map<String, String> map, final OnNetServiceListener onNetServiceListener) {
        String value;
        if (map == null) {
            map = new HashMap<>();
        }
        FormBody.Builder builder = new FormBody.Builder();
        for (Map.Entry<String, String> entry : map.entrySet()) {
            String key = entry.getKey();
            if (entry.getValue() == null) {
                value = "";
            } else {
                value = entry.getValue();
            }
            builder.add(key, value);
        }
        okHttpClient.newCall(new Request.Builder().url(str).post(builder.build()).build()).enqueue(new Callback() { // from class: com.gamelumi.sdk.tools.OkHttpClientHelper.3
            @Override // okhttp3.Callback
            public void onFailure(Call call, IOException iOException) {
                OkHttpClientHelper.this.deliverDataFailure(HttpUrlConstants.SERVER_ERROR, iOException, onNetServiceListener);
            }

            @Override // okhttp3.Callback
            public void onResponse(Call call, Response response) throws IOException {
                if (response.isSuccessful()) {
                    Log.i(OkHttpClientHelper.TAG, "new headers :: " + response.networkResponse().request().headers());
                    OkHttpClientHelper.this.deliverDataSuccess(response.body().string(), onNetServiceListener);
                    return;
                }
                OkHttpClientHelper.this.deliverDataFailure(HttpUrlConstants.SERVER_ERROR, new IOException(response + ""), onNetServiceListener);
            }
        });
    }

    private void doPostJsonRequest(String str, String str2, final OnNetServiceListener onNetServiceListener) {
        RequestBody requestBodyCreate = FormBody.create(MediaType.parse(FastJsonJsonView.DEFAULT_CONTENT_TYPE), str2);
        Logger.i("post url >>> " + str);
        Logger.i("post json >>> " + str2);
        okHttpClient.newCall(new Request.Builder().url(str).post(requestBodyCreate).build()).enqueue(new Callback() { // from class: com.gamelumi.sdk.tools.OkHttpClientHelper.4
            @Override // okhttp3.Callback
            public void onFailure(Call call, IOException iOException) {
                OkHttpClientHelper.this.deliverDataFailure(HttpUrlConstants.SERVER_ERROR, iOException, onNetServiceListener);
            }

            @Override // okhttp3.Callback
            public void onResponse(Call call, Response response) throws IOException {
                if (response.isSuccessful()) {
                    Log.i(OkHttpClientHelper.TAG, "new headers :: " + response.networkResponse().request().headers());
                    OkHttpClientHelper.this.deliverDataSuccess(response.body().string(), onNetServiceListener);
                    return;
                }
                OkHttpClientHelper.this.deliverDataFailure(HttpUrlConstants.NET_ON_FAILURE, new IOException(response + ""), onNetServiceListener);
            }
        });
    }

    private void doPostJsonRequest(String str, Map<String, String> map, final OnNetServiceListener onNetServiceListener) {
        okHttpClient.newCall(buildJsonPostRequest(str, new Gson().toJson(map))).enqueue(new Callback() { // from class: com.gamelumi.sdk.tools.OkHttpClientHelper.5
            @Override // okhttp3.Callback
            public void onFailure(Call call, IOException iOException) {
                OkHttpClientHelper.this.deliverDataFailure(HttpUrlConstants.SERVER_ERROR, iOException, onNetServiceListener);
            }

            @Override // okhttp3.Callback
            public void onResponse(Call call, Response response) throws IOException {
                if (response.isSuccessful()) {
                    OkHttpClientHelper.this.deliverDataSuccess(response.body().string(), onNetServiceListener);
                } else {
                    throw new IOException(response + "");
                }
            }
        });
    }

    private Request buildJsonPostRequest(String str, String str2) {
        return new Request.Builder().url(str).post(RequestBody.create(MediaType.parse("application/json; charset=utf-8"), str2)).build();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void deliverDataFailure(final String str, final IOException iOException, final OnNetServiceListener onNetServiceListener) {
        this.checkNet = NetworkUtils.isConnected(GameSdkApplication.getApplication());
        this.mHandler.post(new Runnable() { // from class: com.gamelumi.sdk.tools.OkHttpClientHelper.6
            @Override // java.lang.Runnable
            public void run() {
                if (onNetServiceListener != null) {
                    try {
                        if (OkHttpClientHelper.this.checkNet) {
                            onNetServiceListener.onFailure(str, iOException);
                        } else {
                            onNetServiceListener.onNetDisconnected(StatusCode.STATUS_CODE_NETWORK_DISCONNECTED, HttpUrlConstants.NET_NO_LINKING);
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void deliverDataSuccess(final String str, final OnNetServiceListener onNetServiceListener) {
        this.mHandler.post(new Runnable() { // from class: com.gamelumi.sdk.tools.OkHttpClientHelper.7
            @Override // java.lang.Runnable
            public void run() {
                if (onNetServiceListener != null) {
                    try {
                        OkHttpClientHelper.this.checkNet = NetworkUtils.isConnected(GameSdkApplication.getApplication());
                        if (!OkHttpClientHelper.this.checkNet) {
                            onNetServiceListener.onNetDisconnected(HttpUrlConstants.NET_NO_LINKING, HttpUrlConstants.NET_NO_LINKING);
                        } else {
                            onNetServiceListener.onResponse(str);
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                }
            }
        });
    }

    private static String urlJoint(String str, Map<String, String> map) {
        StringBuilder sb = new StringBuilder(str);
        boolean z = true;
        for (Map.Entry<String, String> entry : map.entrySet()) {
            if (z && !str.contains("?")) {
                sb.append("?");
                z = false;
            } else {
                sb.append("&");
            }
            sb.append(entry.getKey());
            sb.append("=");
            sb.append(entry.getValue());
        }
        return sb.toString();
    }
}
