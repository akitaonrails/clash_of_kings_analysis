package com.vk.sdk.api.base.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: BaseLinkApplication.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000,\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u0007\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u000b\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u001d\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0006J\u0010\u0010\f\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\bJ\u000b\u0010\r\u001a\u0004\u0018\u00010\u0005HÆ\u0003J&\u0010\u000e\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\u000fJ\u0013\u0010\u0010\u001a\u00020\u00112\b\u0010\u0012\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0013\u001a\u00020\u0014HÖ\u0001J\t\u0010\u0015\u001a\u00020\u0016HÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\t\u001a\u0004\b\u0007\u0010\bR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000b¨\u0006\u0017"}, d2 = {"Lcom/vk/sdk/api/base/dto/BaseLinkApplication;", "", "appId", "", "store", "Lcom/vk/sdk/api/base/dto/BaseLinkApplicationStore;", "(Ljava/lang/Float;Lcom/vk/sdk/api/base/dto/BaseLinkApplicationStore;)V", "getAppId", "()Ljava/lang/Float;", "Ljava/lang/Float;", "getStore", "()Lcom/vk/sdk/api/base/dto/BaseLinkApplicationStore;", "component1", "component2", "copy", "(Ljava/lang/Float;Lcom/vk/sdk/api/base/dto/BaseLinkApplicationStore;)Lcom/vk/sdk/api/base/dto/BaseLinkApplication;", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class BaseLinkApplication {

    @SerializedName("app_id")
    private final Float appId;

    @SerializedName("store")
    private final BaseLinkApplicationStore store;

    /* JADX WARN: Multi-variable type inference failed */
    public BaseLinkApplication() {
        this(null, 0 == true ? 1 : 0, 3, 0 == true ? 1 : 0);
    }

    public static /* synthetic */ BaseLinkApplication copy$default(BaseLinkApplication baseLinkApplication, Float f, BaseLinkApplicationStore baseLinkApplicationStore, int i, Object obj) {
        if ((i & 1) != 0) {
            f = baseLinkApplication.appId;
        }
        if ((i & 2) != 0) {
            baseLinkApplicationStore = baseLinkApplication.store;
        }
        return baseLinkApplication.copy(f, baseLinkApplicationStore);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Float getAppId() {
        return this.appId;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final BaseLinkApplicationStore getStore() {
        return this.store;
    }

    public final BaseLinkApplication copy(Float appId, BaseLinkApplicationStore store) {
        return new BaseLinkApplication(appId, store);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof BaseLinkApplication)) {
            return false;
        }
        BaseLinkApplication baseLinkApplication = (BaseLinkApplication) other;
        return Intrinsics.areEqual((Object) this.appId, (Object) baseLinkApplication.appId) && Intrinsics.areEqual(this.store, baseLinkApplication.store);
    }

    public int hashCode() {
        Float f = this.appId;
        int iHashCode = (f == null ? 0 : f.hashCode()) * 31;
        BaseLinkApplicationStore baseLinkApplicationStore = this.store;
        return iHashCode + (baseLinkApplicationStore != null ? baseLinkApplicationStore.hashCode() : 0);
    }

    public String toString() {
        return "BaseLinkApplication(appId=" + this.appId + ", store=" + this.store + ')';
    }

    public BaseLinkApplication(Float f, BaseLinkApplicationStore baseLinkApplicationStore) {
        this.appId = f;
        this.store = baseLinkApplicationStore;
    }

    public /* synthetic */ BaseLinkApplication(Float f, BaseLinkApplicationStore baseLinkApplicationStore, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : f, (i & 2) != 0 ? null : baseLinkApplicationStore);
    }

    public final Float getAppId() {
        return this.appId;
    }

    public final BaseLinkApplicationStore getStore() {
        return this.store;
    }
}
