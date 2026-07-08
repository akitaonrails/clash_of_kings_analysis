package com.vk.sdk.api.ads.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsTargetGroup.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0017\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001BM\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\nJ\u0010\u0010\u0014\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\fJ\u000b\u0010\u0015\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u0010\u0010\u0016\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\fJ\u0010\u0010\u0017\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\fJ\u000b\u0010\u0018\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u000b\u0010\u0019\u001a\u0004\u0018\u00010\u0005HÆ\u0003JV\u0010\u001a\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\u001bJ\u0013\u0010\u001c\u001a\u00020\u001d2\b\u0010\u001e\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001f\u001a\u00020\u0003HÖ\u0001J\t\u0010 \u001a\u00020\u0005HÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\r\u001a\u0004\b\u000b\u0010\fR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000fR\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\r\u001a\u0004\b\u0010\u0010\fR\u001a\u0010\u0007\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\r\u001a\u0004\b\u0011\u0010\fR\u0018\u0010\b\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u000fR\u0018\u0010\t\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\u000f¨\u0006!"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsTargetGroup;", "", "audienceCount", "", "domain", "", "id", "lifetime", "name", "pixel", "(Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;)V", "getAudienceCount", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getDomain", "()Ljava/lang/String;", "getId", "getLifetime", "getName", "getPixel", "component1", "component2", "component3", "component4", "component5", "component6", "copy", "(Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;)Lcom/vk/sdk/api/ads/dto/AdsTargetGroup;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsTargetGroup {

    @SerializedName("audience_count")
    private final Integer audienceCount;

    @SerializedName("domain")
    private final String domain;

    @SerializedName("id")
    private final Integer id;

    @SerializedName("lifetime")
    private final Integer lifetime;

    @SerializedName("name")
    private final String name;

    @SerializedName("pixel")
    private final String pixel;

    public AdsTargetGroup() {
        this(null, null, null, null, null, null, 63, null);
    }

    public static /* synthetic */ AdsTargetGroup copy$default(AdsTargetGroup adsTargetGroup, Integer num, String str, Integer num2, Integer num3, String str2, String str3, int i, Object obj) {
        if ((i & 1) != 0) {
            num = adsTargetGroup.audienceCount;
        }
        if ((i & 2) != 0) {
            str = adsTargetGroup.domain;
        }
        String str4 = str;
        if ((i & 4) != 0) {
            num2 = adsTargetGroup.id;
        }
        Integer num4 = num2;
        if ((i & 8) != 0) {
            num3 = adsTargetGroup.lifetime;
        }
        Integer num5 = num3;
        if ((i & 16) != 0) {
            str2 = adsTargetGroup.name;
        }
        String str5 = str2;
        if ((i & 32) != 0) {
            str3 = adsTargetGroup.pixel;
        }
        return adsTargetGroup.copy(num, str4, num4, num5, str5, str3);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getAudienceCount() {
        return this.audienceCount;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getDomain() {
        return this.domain;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getLifetime() {
        return this.lifetime;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getName() {
        return this.name;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final String getPixel() {
        return this.pixel;
    }

    public final AdsTargetGroup copy(Integer audienceCount, String domain, Integer id, Integer lifetime, String name, String pixel) {
        return new AdsTargetGroup(audienceCount, domain, id, lifetime, name, pixel);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AdsTargetGroup)) {
            return false;
        }
        AdsTargetGroup adsTargetGroup = (AdsTargetGroup) other;
        return Intrinsics.areEqual(this.audienceCount, adsTargetGroup.audienceCount) && Intrinsics.areEqual(this.domain, adsTargetGroup.domain) && Intrinsics.areEqual(this.id, adsTargetGroup.id) && Intrinsics.areEqual(this.lifetime, adsTargetGroup.lifetime) && Intrinsics.areEqual(this.name, adsTargetGroup.name) && Intrinsics.areEqual(this.pixel, adsTargetGroup.pixel);
    }

    public int hashCode() {
        Integer num = this.audienceCount;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        String str = this.domain;
        int iHashCode2 = (iHashCode + (str == null ? 0 : str.hashCode())) * 31;
        Integer num2 = this.id;
        int iHashCode3 = (iHashCode2 + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.lifetime;
        int iHashCode4 = (iHashCode3 + (num3 == null ? 0 : num3.hashCode())) * 31;
        String str2 = this.name;
        int iHashCode5 = (iHashCode4 + (str2 == null ? 0 : str2.hashCode())) * 31;
        String str3 = this.pixel;
        return iHashCode5 + (str3 != null ? str3.hashCode() : 0);
    }

    public String toString() {
        return "AdsTargetGroup(audienceCount=" + this.audienceCount + ", domain=" + this.domain + ", id=" + this.id + ", lifetime=" + this.lifetime + ", name=" + this.name + ", pixel=" + this.pixel + ')';
    }

    public AdsTargetGroup(Integer num, String str, Integer num2, Integer num3, String str2, String str3) {
        this.audienceCount = num;
        this.domain = str;
        this.id = num2;
        this.lifetime = num3;
        this.name = str2;
        this.pixel = str3;
    }

    public /* synthetic */ AdsTargetGroup(Integer num, String str, Integer num2, Integer num3, String str2, String str3, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : str, (i & 4) != 0 ? null : num2, (i & 8) != 0 ? null : num3, (i & 16) != 0 ? null : str2, (i & 32) != 0 ? null : str3);
    }

    public final Integer getAudienceCount() {
        return this.audienceCount;
    }

    public final String getDomain() {
        return this.domain;
    }

    public final Integer getId() {
        return this.id;
    }

    public final Integer getLifetime() {
        return this.lifetime;
    }

    public final String getName() {
        return this.name;
    }

    public final String getPixel() {
        return this.pixel;
    }
}
