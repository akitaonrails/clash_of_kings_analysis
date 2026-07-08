package com.vk.sdk.api.ads.dto;

import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsAccesses.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B\u001d\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0006J\u000b\u0010\u000b\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\f\u001a\u0004\u0018\u00010\u0005HÆ\u0003J!\u0010\r\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005HÆ\u0001J\u0013\u0010\u000e\u001a\u00020\u000f2\b\u0010\u0010\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0011\u001a\u00020\u0012HÖ\u0001J\t\u0010\u0013\u001a\u00020\u0003HÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0007\u0010\bR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\n¨\u0006\u0014"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsAccesses;", "", AuthorizationResponseParser.CLIENT_ID_STATE, "", "role", "Lcom/vk/sdk/api/ads/dto/AdsAccessRole;", "(Ljava/lang/String;Lcom/vk/sdk/api/ads/dto/AdsAccessRole;)V", "getClientId", "()Ljava/lang/String;", "getRole", "()Lcom/vk/sdk/api/ads/dto/AdsAccessRole;", "component1", "component2", "copy", "equals", "", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsAccesses {

    @SerializedName("client_id")
    private final String clientId;

    @SerializedName("role")
    private final AdsAccessRole role;

    /* JADX WARN: Multi-variable type inference failed */
    public AdsAccesses() {
        this(null, 0 == true ? 1 : 0, 3, 0 == true ? 1 : 0);
    }

    public static /* synthetic */ AdsAccesses copy$default(AdsAccesses adsAccesses, String str, AdsAccessRole adsAccessRole, int i, Object obj) {
        if ((i & 1) != 0) {
            str = adsAccesses.clientId;
        }
        if ((i & 2) != 0) {
            adsAccessRole = adsAccesses.role;
        }
        return adsAccesses.copy(str, adsAccessRole);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getClientId() {
        return this.clientId;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final AdsAccessRole getRole() {
        return this.role;
    }

    public final AdsAccesses copy(String clientId, AdsAccessRole role) {
        return new AdsAccesses(clientId, role);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AdsAccesses)) {
            return false;
        }
        AdsAccesses adsAccesses = (AdsAccesses) other;
        return Intrinsics.areEqual(this.clientId, adsAccesses.clientId) && this.role == adsAccesses.role;
    }

    public int hashCode() {
        String str = this.clientId;
        int iHashCode = (str == null ? 0 : str.hashCode()) * 31;
        AdsAccessRole adsAccessRole = this.role;
        return iHashCode + (adsAccessRole != null ? adsAccessRole.hashCode() : 0);
    }

    public String toString() {
        return "AdsAccesses(clientId=" + this.clientId + ", role=" + this.role + ')';
    }

    public AdsAccesses(String str, AdsAccessRole adsAccessRole) {
        this.clientId = str;
        this.role = adsAccessRole;
    }

    public /* synthetic */ AdsAccesses(String str, AdsAccessRole adsAccessRole, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : str, (i & 2) != 0 ? null : adsAccessRole);
    }

    public final String getClientId() {
        return this.clientId;
    }

    public final AdsAccessRole getRole() {
        return this.role;
    }
}
