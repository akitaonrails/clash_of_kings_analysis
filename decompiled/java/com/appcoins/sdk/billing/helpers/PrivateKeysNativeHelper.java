package com.appcoins.sdk.billing.helpers;

import kotlin.Metadata;

/* JADX INFO: compiled from: PrivateKeysNativeHelper.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000\u0014\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0005\b\u0000\u0018\u0000 \b2\u00020\u0001:\u0002\u0007\bB\u0005¢\u0006\u0002\u0010\u0002J\u0019\u0010\u0003\u001a\u00020\u00042\u0006\u0010\u0005\u001a\u00020\u00042\u0006\u0010\u0006\u001a\u00020\u0004H\u0086 ¨\u0006\t"}, d2 = {"Lcom/appcoins/sdk/billing/helpers/PrivateKeysNativeHelper;", "", "()V", "getApiKey", "", "buildType", "key", "ApiKeys", "Companion", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class PrivateKeysNativeHelper {

    /* JADX INFO: compiled from: PrivateKeysNativeHelper.kt */
    @Metadata(d1 = {"\u0000\f\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0002\b\u0003\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u0007\b\u0002¢\u0006\u0002\u0010\u0002j\u0002\b\u0003¨\u0006\u0004"}, d2 = {"Lcom/appcoins/sdk/billing/helpers/PrivateKeysNativeHelper$ApiKeys;", "", "(Ljava/lang/String;I)V", "INDICATIVE_API_KEY", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
    public enum ApiKeys {
        INDICATIVE_API_KEY
    }

    public final native String getApiKey(String buildType, String key);

    static {
        System.loadLibrary("native-keys-storer");
    }
}
