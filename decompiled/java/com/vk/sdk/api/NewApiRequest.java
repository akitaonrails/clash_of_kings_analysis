package com.vk.sdk.api;

import com.google.gson.JsonElement;
import com.google.gson.JsonParser;
import com.vk.api.sdk.VKApiConfig;
import com.vk.api.sdk.requests.VKRequest;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: NewApiRequest.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0007\n\u0002\u0018\u0002\n\u0002\b\u0002\b\u0000\u0018\u0000*\u0004\b\u0000\u0010\u00012\b\u0012\u0004\u0012\u0002H\u00010\u00022\b\u0012\u0004\u0012\u0002H\u00010\u0003B\u001d\b\u0000\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\f\u0010\u0006\u001a\b\u0012\u0004\u0012\u00028\u00000\u0003¢\u0006\u0002\u0010\u0007J\u0015\u0010\b\u001a\u00028\u00002\u0006\u0010\t\u001a\u00020\u0005H\u0016¢\u0006\u0002\u0010\nJ\u0016\u0010\u000b\u001a\u00028\u00002\u0006\u0010\f\u001a\u00020\rH\u0096\u0001¢\u0006\u0002\u0010\u000e¨\u0006\u000f"}, d2 = {"Lcom/vk/sdk/api/NewApiRequest;", "T", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/ApiResponseParser;", "methodName", "", "parser", "(Ljava/lang/String;Lcom/vk/sdk/api/ApiResponseParser;)V", "parse", "response", "(Ljava/lang/String;)Ljava/lang/Object;", "parseResponse", "json", "Lcom/google/gson/JsonElement;", "(Lcom/google/gson/JsonElement;)Ljava/lang/Object;", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class NewApiRequest<T> extends VKRequest<T> implements ApiResponseParser<T> {
    private final /* synthetic */ ApiResponseParser<T> $$delegate_0;

    @Override // com.vk.sdk.api.ApiResponseParser
    public T parseResponse(JsonElement json) {
        Intrinsics.checkNotNullParameter(json, "json");
        return this.$$delegate_0.parseResponse(json);
    }

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    public NewApiRequest(String methodName, ApiResponseParser<T> parser) {
        super(methodName, VKApiConfig.DEFAULT_API_VERSION);
        Intrinsics.checkNotNullParameter(methodName, "methodName");
        Intrinsics.checkNotNullParameter(parser, "parser");
        this.$$delegate_0 = parser;
    }

    @Override // com.vk.api.sdk.requests.VKRequest, com.vk.api.sdk.VKApiResponseParser
    public T parse(String response) {
        Intrinsics.checkNotNullParameter(response, "response");
        JsonElement responseJson = JsonParser.parseString(response).getAsJsonObject().get("response");
        Intrinsics.checkNotNullExpressionValue(responseJson, "responseJson");
        return parseResponse(responseJson);
    }
}
