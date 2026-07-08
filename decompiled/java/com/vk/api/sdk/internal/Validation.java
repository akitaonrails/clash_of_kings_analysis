package com.vk.api.sdk.internal;

import android.content.Context;
import android.text.TextUtils;
import com.facebook.gamingservices.cloudgaming.internal.SDKConstants;
import com.vk.api.sdk.exceptions.VKApiCodes;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: Validation.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0010\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0005\bÆ\u0002\u0018\u00002\u00020\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002J\u0010\u0010\u0003\u001a\u00020\u00042\b\u0010\u0005\u001a\u0004\u0018\u00010\u0006J\u000e\u0010\u0007\u001a\u00020\u00042\u0006\u0010\b\u001a\u00020\tJ\u0010\u0010\n\u001a\u00020\u00042\b\u0010\u000b\u001a\u0004\u0018\u00010\fJ\u0010\u0010\r\u001a\u00020\u00042\b\u0010\u000e\u001a\u0004\u0018\u00010\u0006J\u0010\u0010\u000f\u001a\u00020\u00042\b\u0010\u0010\u001a\u0004\u0018\u00010\u0006¨\u0006\u0011"}, d2 = {"Lcom/vk/api/sdk/internal/Validation;", "", "()V", "assertAccessTokenValid", "", SDKConstants.PARAM_ACCESS_TOKEN, "", "assertCallsPerSecondLimitValid", "limit", "", "assertContextValid", "context", "Landroid/content/Context;", "assertHttpHostValid", "host", "assertLangValid", VKApiCodes.PARAM_LANG, "vkcore_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class Validation {
    public static final Validation INSTANCE = new Validation();

    private Validation() {
    }

    public final void assertContextValid(Context context) {
        if (context == null) {
            throw new IllegalArgumentException("context is null");
        }
    }

    public final void assertCallsPerSecondLimitValid(int limit) {
        if (limit > 0) {
            return;
        }
        throw new IllegalArgumentException("Illegal callsPerSecondLimit value: " + limit);
    }

    public final void assertHttpHostValid(String host) {
        if (host == null || host.length() == 0) {
            StringBuilder sb = new StringBuilder("Illegal host value: ");
            Intrinsics.checkNotNull(host);
            sb.append(host);
            throw new IllegalArgumentException(sb.toString());
        }
    }

    public final void assertLangValid(String lang) {
        if (TextUtils.isEmpty(lang)) {
            StringBuilder sb = new StringBuilder("Illegal lang value: ");
            Intrinsics.checkNotNull(lang);
            sb.append(lang);
            throw new IllegalArgumentException(sb.toString());
        }
    }

    public final void assertAccessTokenValid(String accessToken) {
        if (accessToken == null) {
            throw new IllegalArgumentException("Illegal accessToken value");
        }
    }
}
