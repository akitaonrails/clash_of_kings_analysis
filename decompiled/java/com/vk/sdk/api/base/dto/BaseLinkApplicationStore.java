package com.vk.sdk.api.base.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: BaseLinkApplicationStore.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u0007\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u000b\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B\u001d\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0006J\u0010\u0010\f\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\bJ\u000b\u0010\r\u001a\u0004\u0018\u00010\u0005HÆ\u0003J&\u0010\u000e\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\u000fJ\u0013\u0010\u0010\u001a\u00020\u00112\b\u0010\u0012\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0013\u001a\u00020\u0014HÖ\u0001J\t\u0010\u0015\u001a\u00020\u0005HÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\t\u001a\u0004\b\u0007\u0010\bR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000b¨\u0006\u0016"}, d2 = {"Lcom/vk/sdk/api/base/dto/BaseLinkApplicationStore;", "", "id", "", "name", "", "(Ljava/lang/Float;Ljava/lang/String;)V", "getId", "()Ljava/lang/Float;", "Ljava/lang/Float;", "getName", "()Ljava/lang/String;", "component1", "component2", "copy", "(Ljava/lang/Float;Ljava/lang/String;)Lcom/vk/sdk/api/base/dto/BaseLinkApplicationStore;", "equals", "", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class BaseLinkApplicationStore {

    @SerializedName("id")
    private final Float id;

    @SerializedName("name")
    private final String name;

    /* JADX WARN: Multi-variable type inference failed */
    public BaseLinkApplicationStore() {
        this(null, 0 == true ? 1 : 0, 3, 0 == true ? 1 : 0);
    }

    public static /* synthetic */ BaseLinkApplicationStore copy$default(BaseLinkApplicationStore baseLinkApplicationStore, Float f, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            f = baseLinkApplicationStore.id;
        }
        if ((i & 2) != 0) {
            str = baseLinkApplicationStore.name;
        }
        return baseLinkApplicationStore.copy(f, str);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Float getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getName() {
        return this.name;
    }

    public final BaseLinkApplicationStore copy(Float id, String name) {
        return new BaseLinkApplicationStore(id, name);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof BaseLinkApplicationStore)) {
            return false;
        }
        BaseLinkApplicationStore baseLinkApplicationStore = (BaseLinkApplicationStore) other;
        return Intrinsics.areEqual((Object) this.id, (Object) baseLinkApplicationStore.id) && Intrinsics.areEqual(this.name, baseLinkApplicationStore.name);
    }

    public int hashCode() {
        Float f = this.id;
        int iHashCode = (f == null ? 0 : f.hashCode()) * 31;
        String str = this.name;
        return iHashCode + (str != null ? str.hashCode() : 0);
    }

    public String toString() {
        return "BaseLinkApplicationStore(id=" + this.id + ", name=" + this.name + ')';
    }

    public BaseLinkApplicationStore(Float f, String str) {
        this.id = f;
        this.name = str;
    }

    public /* synthetic */ BaseLinkApplicationStore(Float f, String str, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : f, (i & 2) != 0 ? null : str);
    }

    public final Float getId() {
        return this.id;
    }

    public final String getName() {
        return this.name;
    }
}
