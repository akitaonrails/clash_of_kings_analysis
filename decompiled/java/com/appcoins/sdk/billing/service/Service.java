package com.appcoins.sdk.billing.service;

import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public interface Service {
    void makeRequest(String endPoint, String httpMethod, List<String> paths, Map<String, String> queries, Map<String, String> header, Map<String, Object> body, ServiceResponseListener serviceResponseListener);
}
