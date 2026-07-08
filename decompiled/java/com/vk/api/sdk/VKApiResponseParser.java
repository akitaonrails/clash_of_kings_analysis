package com.vk.api.sdk;

import com.vk.api.sdk.exceptions.VKApiException;

/* JADX INFO: loaded from: classes6.dex */
public interface VKApiResponseParser<Result> {
    Result parse(String str) throws VKApiException;
}
