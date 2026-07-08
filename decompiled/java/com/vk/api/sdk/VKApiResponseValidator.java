package com.vk.api.sdk;

import com.google.firebase.analytics.FirebaseAnalytics;
import kotlin.Metadata;
import okhttp3.Headers;

/* JADX INFO: compiled from: VKApiResponseValidator.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000$\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\bf\u0018\u00002\u00020\u0001J(\u0010\u0002\u001a\u00020\u00032\u0006\u0010\u0004\u001a\u00020\u00052\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\b\u001a\u00020\u00052\u0006\u0010\t\u001a\u00020\nH&¨\u0006\u000b"}, d2 = {"Lcom/vk/api/sdk/VKApiResponseValidator;", "", "validateResponse", "", FirebaseAnalytics.Param.METHOD, "", "extended", "", "response", "headers", "Lokhttp3/Headers;", "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public interface VKApiResponseValidator {
    void validateResponse(String method, boolean extended, String response, Headers headers);
}
