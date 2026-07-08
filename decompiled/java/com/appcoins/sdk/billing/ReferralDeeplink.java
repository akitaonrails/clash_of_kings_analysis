package com.appcoins.sdk.billing;

import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: ReferralDeeplink.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000\u0018\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\b\u0018\u00002\u00020\u0001B%\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0007R\u0013\u0010\u0006\u001a\u0004\u0018\u00010\u0005¢\u0006\b\n\u0000\u001a\u0004\b\b\u0010\tR\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000bR\u0013\u0010\u0004\u001a\u0004\u0018\u00010\u0005¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\t¨\u0006\r"}, d2 = {"Lcom/appcoins/sdk/billing/ReferralDeeplink;", "", "responseCode", "Lcom/appcoins/sdk/billing/ResponseCode;", "storeDeeplink", "", "fallbackDeeplink", "(Lcom/appcoins/sdk/billing/ResponseCode;Ljava/lang/String;Ljava/lang/String;)V", "getFallbackDeeplink", "()Ljava/lang/String;", "getResponseCode", "()Lcom/appcoins/sdk/billing/ResponseCode;", "getStoreDeeplink", "appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final class ReferralDeeplink {
    private final String fallbackDeeplink;
    private final ResponseCode responseCode;
    private final String storeDeeplink;

    public ReferralDeeplink(ResponseCode responseCode, String str, String str2) {
        Intrinsics.checkNotNullParameter(responseCode, "responseCode");
        this.responseCode = responseCode;
        this.storeDeeplink = str;
        this.fallbackDeeplink = str2;
    }

    public /* synthetic */ ReferralDeeplink(ResponseCode responseCode, String str, String str2, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(responseCode, (i & 2) != 0 ? null : str, (i & 4) != 0 ? null : str2);
    }

    public final ResponseCode getResponseCode() {
        return this.responseCode;
    }

    public final String getStoreDeeplink() {
        return this.storeDeeplink;
    }

    public final String getFallbackDeeplink() {
        return this.fallbackDeeplink;
    }
}
