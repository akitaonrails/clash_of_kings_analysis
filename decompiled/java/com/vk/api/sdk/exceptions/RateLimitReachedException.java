package com.vk.api.sdk.exceptions;

import com.google.firebase.analytics.FirebaseAnalytics;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: RateLimitReachedException.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0003\u0018\u00002\u00020\u0001B\u0015\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003¢\u0006\u0002\u0010\u0005¨\u0006\u0006"}, d2 = {"Lcom/vk/api/sdk/exceptions/RateLimitReachedException;", "Lcom/vk/api/sdk/exceptions/VKApiExecutionException;", FirebaseAnalytics.Param.METHOD, "", "message", "(Ljava/lang/String;Ljava/lang/String;)V", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class RateLimitReachedException extends VKApiExecutionException {
    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    public RateLimitReachedException(String method, String message) {
        super(29, method, false, message, null, null, null, null, 0, 496, null);
        Intrinsics.checkNotNullParameter(method, "method");
        Intrinsics.checkNotNullParameter(message, "message");
    }
}
