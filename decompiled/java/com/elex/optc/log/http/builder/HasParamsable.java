package com.elex.optc.log.http.builder;

import java.util.Map;

/* JADX INFO: loaded from: classes3.dex */
public interface HasParamsable {
    OkHttpRequestBuilder addParams(String str, String str2);

    OkHttpRequestBuilder params(Map<String, String> map);
}
