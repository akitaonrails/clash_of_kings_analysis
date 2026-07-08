package com.vk.sdk.api;

import com.google.gson.JsonElement;
import kotlin.Metadata;

/* JADX INFO: compiled from: ApiResponseParser.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0016\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\bà\u0080\u0001\u0018\u0000*\u0004\b\u0000\u0010\u00012\u00020\u0002J\u0015\u0010\u0003\u001a\u00028\u00002\u0006\u0010\u0004\u001a\u00020\u0005H&¢\u0006\u0002\u0010\u0006¨\u0006\u0007"}, d2 = {"Lcom/vk/sdk/api/ApiResponseParser;", "T", "", "parseResponse", "json", "Lcom/google/gson/JsonElement;", "(Lcom/google/gson/JsonElement;)Ljava/lang/Object;", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public interface ApiResponseParser<T> {
    T parseResponse(JsonElement json);
}
