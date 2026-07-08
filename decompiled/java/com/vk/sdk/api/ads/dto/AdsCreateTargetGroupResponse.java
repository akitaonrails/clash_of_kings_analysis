package com.vk.sdk.api.ads.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsCreateTargetGroupResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u000b\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B\u001d\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0006J\u0010\u0010\f\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\bJ\u000b\u0010\r\u001a\u0004\u0018\u00010\u0005HÆ\u0003J&\u0010\u000e\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\u000fJ\u0013\u0010\u0010\u001a\u00020\u00112\b\u0010\u0012\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0013\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0014\u001a\u00020\u0005HÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\t\u001a\u0004\b\u0007\u0010\bR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000b¨\u0006\u0015"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsCreateTargetGroupResponse;", "", "id", "", "pixel", "", "(Ljava/lang/Integer;Ljava/lang/String;)V", "getId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getPixel", "()Ljava/lang/String;", "component1", "component2", "copy", "(Ljava/lang/Integer;Ljava/lang/String;)Lcom/vk/sdk/api/ads/dto/AdsCreateTargetGroupResponse;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsCreateTargetGroupResponse {

    @SerializedName("id")
    private final Integer id;

    @SerializedName("pixel")
    private final String pixel;

    /* JADX WARN: Multi-variable type inference failed */
    public AdsCreateTargetGroupResponse() {
        this(null, 0 == true ? 1 : 0, 3, 0 == true ? 1 : 0);
    }

    public static /* synthetic */ AdsCreateTargetGroupResponse copy$default(AdsCreateTargetGroupResponse adsCreateTargetGroupResponse, Integer num, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            num = adsCreateTargetGroupResponse.id;
        }
        if ((i & 2) != 0) {
            str = adsCreateTargetGroupResponse.pixel;
        }
        return adsCreateTargetGroupResponse.copy(num, str);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getPixel() {
        return this.pixel;
    }

    public final AdsCreateTargetGroupResponse copy(Integer id, String pixel) {
        return new AdsCreateTargetGroupResponse(id, pixel);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AdsCreateTargetGroupResponse)) {
            return false;
        }
        AdsCreateTargetGroupResponse adsCreateTargetGroupResponse = (AdsCreateTargetGroupResponse) other;
        return Intrinsics.areEqual(this.id, adsCreateTargetGroupResponse.id) && Intrinsics.areEqual(this.pixel, adsCreateTargetGroupResponse.pixel);
    }

    public int hashCode() {
        Integer num = this.id;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        String str = this.pixel;
        return iHashCode + (str != null ? str.hashCode() : 0);
    }

    public String toString() {
        return "AdsCreateTargetGroupResponse(id=" + this.id + ", pixel=" + this.pixel + ')';
    }

    public AdsCreateTargetGroupResponse(Integer num, String str) {
        this.id = num;
        this.pixel = str;
    }

    public /* synthetic */ AdsCreateTargetGroupResponse(Integer num, String str, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : str);
    }

    public final Integer getId() {
        return this.id;
    }

    public final String getPixel() {
        return this.pixel;
    }
}
