package com.appcoins.sdk.billing.service;

import com.alibaba.fastjson.support.spring.FastJsonJsonView;
import com.appcoins.sdk.billing.helpers.WalletUtils;
import com.appcoins.sdk.billing.utils.RequestBuilderUtils;
import com.appcoins.sdk.core.logger.Logger;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public class BdsService implements Service {
    public static final int TIME_OUT_IN_MILLIS = 30000;
    public final String baseUrl;
    public final int timeoutInMillis;

    public BdsService(String baseUrl, int timeoutInMillis) {
        this.baseUrl = baseUrl;
        this.timeoutInMillis = timeoutInMillis;
    }

    RequestResponse createRequest(String baseUrl, String endPoint, String httpMethod, List<String> paths, Map<String, String> queries, Map<String, String> header, Map<String, Object> body) {
        InputStream inputStream;
        HttpURLConnection httpURLConnectionOpenUrlConnection = null;
        try {
            try {
                String strBuildUrl = RequestBuilderUtils.buildUrl(baseUrl, endPoint, paths, queries);
                Logger.logDebug("Url -> " + strBuildUrl);
                httpURLConnectionOpenUrlConnection = openUrlConnection(new URL(strBuildUrl), httpMethod);
                httpURLConnectionOpenUrlConnection.setReadTimeout(this.timeoutInMillis);
                setUserAgent(httpURLConnectionOpenUrlConnection);
                setHeaders(httpURLConnectionOpenUrlConnection, header);
                handlePostPatchRequests(httpURLConnectionOpenUrlConnection, httpMethod, body);
                int responseCode = httpURLConnectionOpenUrlConnection.getResponseCode();
                if (responseCode >= 400) {
                    inputStream = httpURLConnectionOpenUrlConnection.getErrorStream();
                    WalletUtils.INSTANCE.getSdkAnalytics().sendUnsuccessfulBackendRequestEvent(baseUrl + endPoint, httpURLConnectionOpenUrlConnection.getResponseCode() + " " + httpURLConnectionOpenUrlConnection.getResponseMessage());
                } else {
                    inputStream = httpURLConnectionOpenUrlConnection.getInputStream();
                }
                RequestResponse response = readResponse(inputStream, responseCode);
                if (httpURLConnectionOpenUrlConnection != null) {
                    httpURLConnectionOpenUrlConnection.disconnect();
                }
                return response;
            } catch (Exception e) {
                WalletUtils.INSTANCE.getSdkAnalytics().sendUnsuccessfulBackendRequestEvent(baseUrl + endPoint, e.toString());
                RequestResponse requestResponseHandleException = handleException(httpURLConnectionOpenUrlConnection, e);
                if (httpURLConnectionOpenUrlConnection != null) {
                    httpURLConnectionOpenUrlConnection.disconnect();
                }
                return requestResponseHandleException;
            }
        } catch (Throwable th) {
            if (httpURLConnectionOpenUrlConnection != null) {
                httpURLConnectionOpenUrlConnection.disconnect();
            }
            throw th;
        }
    }

    private void handlePostPatchRequests(HttpURLConnection urlConnection, String httpMethod, Map<String, Object> body) throws IOException {
        if (isValidPostPatchRequest(httpMethod, body)) {
            if (httpMethod.equals("PATCH")) {
                urlConnection.setRequestProperty("X-HTTP-Method-Override", "PATCH");
            }
            setPostOutput(urlConnection, body);
        }
    }

    private boolean isValidPostPatchRequest(String httpMethod, Map<String, Object> body) {
        return (httpMethod.equals("POST") || httpMethod.equals("PATCH")) && body != null;
    }

    private void setUserAgent(HttpURLConnection urlConnection) {
        urlConnection.setRequestProperty("User-Agent", WalletUtils.INSTANCE.getUserAgent());
    }

    private void setHeaders(HttpURLConnection urlConnection, Map<String, String> header) {
        if (header != null) {
            for (Map.Entry<String, String> entry : header.entrySet()) {
                urlConnection.setRequestProperty(entry.getKey(), entry.getValue());
            }
        }
    }

    private HttpURLConnection openUrlConnection(URL url, String httpMethod) throws IOException {
        HttpURLConnection httpURLConnection = (HttpURLConnection) url.openConnection();
        httpURLConnection.setRequestMethod(httpMethod);
        return httpURLConnection;
    }

    private RequestResponse readResponse(InputStream inputStream, int responseCode) throws IOException {
        BufferedReader bufferedReader = new BufferedReader(new InputStreamReader(inputStream));
        StringBuilder sb = new StringBuilder();
        while (true) {
            String line = bufferedReader.readLine();
            if (line != null) {
                sb.append(line);
            } else {
                bufferedReader.close();
                return new RequestResponse(responseCode, sb.toString(), null);
            }
        }
    }

    private void setPostOutput(HttpURLConnection urlConnection, Map<String, Object> bodyKeys) throws IOException {
        urlConnection.setRequestProperty("Content-Type", FastJsonJsonView.DEFAULT_CONTENT_TYPE);
        urlConnection.setRequestProperty("Accept", FastJsonJsonView.DEFAULT_CONTENT_TYPE);
        urlConnection.setDoOutput(true);
        OutputStream outputStream = urlConnection.getOutputStream();
        byte[] bytes = RequestBuilderUtils.buildBody(bodyKeys).getBytes();
        outputStream.write(bytes, 0, bytes.length);
    }

    private RequestResponse handleException(HttpURLConnection urlConnection, Exception firstException) {
        int responseCode;
        Logger.logError("Failed to create backend request: " + firstException);
        if (urlConnection != null) {
            try {
                responseCode = urlConnection.getResponseCode();
            } catch (IOException e) {
                Logger.logError("Failed to read response code from request: " + e);
                responseCode = 500;
            }
        } else {
            responseCode = 500;
        }
        return new RequestResponse(responseCode, null, firstException);
    }

    @Override // com.appcoins.sdk.billing.service.Service
    public void makeRequest(String endPoint, String httpMethod, List<String> paths, Map<String, String> queries, Map<String, String> header, Map<String, Object> body, ServiceResponseListener serviceResponseListener) {
        new ServiceAsyncTaskExecutorAsync(this, this.baseUrl, endPoint, httpMethod, paths == null ? new ArrayList() : paths, queries == null ? new HashMap() : queries, header, body, serviceResponseListener).execute();
    }
}
