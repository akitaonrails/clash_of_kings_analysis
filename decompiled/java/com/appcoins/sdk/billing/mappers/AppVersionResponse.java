package com.appcoins.sdk.billing.mappers;

import java.util.List;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AppVersionResponseMapper.kt */
/* JADX INFO: loaded from: classes.dex */
@kotlin.Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u000b\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B!\u0012\b\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005¢\u0006\u0002\u0010\u0007J\u0010\u0010\r\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\tJ\u0011\u0010\u000e\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005HÆ\u0003J,\u0010\u000f\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\u0010J\u0013\u0010\u0011\u001a\u00020\u00122\b\u0010\u0013\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0014\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0015\u001a\u00020\u0016HÖ\u0001R\u0015\u0010\u0002\u001a\u0004\u0018\u00010\u0003¢\u0006\n\n\u0002\u0010\n\u001a\u0004\b\b\u0010\tR\u0019\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\f¨\u0006\u0017"}, d2 = {"Lcom/appcoins/sdk/billing/mappers/AppVersionResponse;", "", "responseCode", "", "versions", "", "Lcom/appcoins/sdk/billing/mappers/Version;", "(Ljava/lang/Integer;Ljava/util/List;)V", "getResponseCode", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getVersions", "()Ljava/util/List;", "component1", "component2", "copy", "(Ljava/lang/Integer;Ljava/util/List;)Lcom/appcoins/sdk/billing/mappers/AppVersionResponse;", "equals", "", "other", "hashCode", "toString", "", "android-appcoins-billing_release"}, k = 1, mv = {1, 5, 1}, xi = 48)
public final /* data */ class AppVersionResponse {
    private final Integer responseCode;
    private final List<Version> versions;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ AppVersionResponse copy$default(AppVersionResponse appVersionResponse, Integer num, List list, int i, Object obj) {
        if ((i & 1) != 0) {
            num = appVersionResponse.responseCode;
        }
        if ((i & 2) != 0) {
            list = appVersionResponse.versions;
        }
        return appVersionResponse.copy(num, list);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getResponseCode() {
        return this.responseCode;
    }

    public final List<Version> component2() {
        return this.versions;
    }

    public final AppVersionResponse copy(Integer responseCode, List<Version> versions) {
        return new AppVersionResponse(responseCode, versions);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AppVersionResponse)) {
            return false;
        }
        AppVersionResponse appVersionResponse = (AppVersionResponse) other;
        return Intrinsics.areEqual(this.responseCode, appVersionResponse.responseCode) && Intrinsics.areEqual(this.versions, appVersionResponse.versions);
    }

    public int hashCode() {
        Integer num = this.responseCode;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        List<Version> list = this.versions;
        return iHashCode + (list != null ? list.hashCode() : 0);
    }

    public String toString() {
        return "AppVersionResponse(responseCode=" + this.responseCode + ", versions=" + this.versions + ')';
    }

    public AppVersionResponse(Integer num, List<Version> list) {
        this.responseCode = num;
        this.versions = list;
    }

    public /* synthetic */ AppVersionResponse(Integer num, List list, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(num, (i & 2) != 0 ? null : list);
    }

    public final Integer getResponseCode() {
        return this.responseCode;
    }

    public final List<Version> getVersions() {
        return this.versions;
    }
}
