package com.ksyun.ks3.services;

import com.loopj.android.http.AsyncHttpClient;

/* JADX INFO: loaded from: classes5.dex */
public class AsyncHttpClientFactory {
    private static AsyncHttpClient instance;

    private AsyncHttpClientFactory() {
    }

    static AsyncHttpClient getInstance() {
        if (instance == null) {
            instance = new AsyncHttpClient();
        }
        return instance;
    }

    static AsyncHttpClient getInstance(Ks3ClientConfiguration ks3ClientConfiguration) {
        if (instance == null) {
            AsyncHttpClient asyncHttpClient = new AsyncHttpClient();
            instance = asyncHttpClient;
            asyncHttpClient.setConnectTimeout(ks3ClientConfiguration.getConnectionTimeout());
            instance.setTimeout(ks3ClientConfiguration.getSocketTimeout());
            instance.setUserAgent(ks3ClientConfiguration.getUserAgent());
            instance.setMaxConnections(ks3ClientConfiguration.getMaxConnections());
            instance.setThreadPool(ks3ClientConfiguration.getThreadPool());
            instance.setMaxRetriesAndTimeout(ks3ClientConfiguration.getMaxRetrytime(), ks3ClientConfiguration.getRetryTimeOut());
            if (ks3ClientConfiguration.getProxyUsername() != null && ks3ClientConfiguration.getProxyPort() > 0) {
                instance.setProxy(ks3ClientConfiguration.getProxyHost(), ks3ClientConfiguration.getProxyPort(), ks3ClientConfiguration.getProxyUsername(), ks3ClientConfiguration.getProxyPassword());
            }
        }
        return instance;
    }
}
