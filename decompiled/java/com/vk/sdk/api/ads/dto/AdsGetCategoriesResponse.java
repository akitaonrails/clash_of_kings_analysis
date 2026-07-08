package com.vk.sdk.api.ads.dto;

import com.appcoins.sdk.billing.payflow.PayflowRepository;
import com.appcoins.sdk.billing.payflow.PaymentFlowMethod;
import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsGetCategoriesResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B)\u0012\u0010\b\u0002\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0005\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u0006J\u0011\u0010\n\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003HÆ\u0003J\u0011\u0010\u000b\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003HÆ\u0003J-\u0010\f\u001a\u00020\u00002\u0010\b\u0002\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0005\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003HÆ\u0001J\u0013\u0010\r\u001a\u00020\u000e2\b\u0010\u000f\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0010\u001a\u00020\u0011HÖ\u0001J\t\u0010\u0012\u001a\u00020\u0013HÖ\u0001R\u001e\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0007\u0010\bR\u001e\u0010\u0005\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\b¨\u0006\u0014"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsGetCategoriesResponse;", "", PaymentFlowMethod.DEFAULT_WEB_PAYMENT_URL_VERSION, "", "Lcom/vk/sdk/api/ads/dto/AdsCategory;", PayflowRepository.PAYFLOW_VERSION, "(Ljava/util/List;Ljava/util/List;)V", "getV1", "()Ljava/util/List;", "getV2", "component1", "component2", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsGetCategoriesResponse {

    @SerializedName(PaymentFlowMethod.DEFAULT_WEB_PAYMENT_URL_VERSION)
    private final List<AdsCategory> v1;

    @SerializedName(PayflowRepository.PAYFLOW_VERSION)
    private final List<AdsCategory> v2;

    /* JADX WARN: Multi-variable type inference failed */
    public AdsGetCategoriesResponse() {
        this(null, 0 == true ? 1 : 0, 3, 0 == true ? 1 : 0);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ AdsGetCategoriesResponse copy$default(AdsGetCategoriesResponse adsGetCategoriesResponse, List list, List list2, int i, Object obj) {
        if ((i & 1) != 0) {
            list = adsGetCategoriesResponse.v1;
        }
        if ((i & 2) != 0) {
            list2 = adsGetCategoriesResponse.v2;
        }
        return adsGetCategoriesResponse.copy(list, list2);
    }

    public final List<AdsCategory> component1() {
        return this.v1;
    }

    public final List<AdsCategory> component2() {
        return this.v2;
    }

    public final AdsGetCategoriesResponse copy(List<AdsCategory> v1, List<AdsCategory> v2) {
        return new AdsGetCategoriesResponse(v1, v2);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AdsGetCategoriesResponse)) {
            return false;
        }
        AdsGetCategoriesResponse adsGetCategoriesResponse = (AdsGetCategoriesResponse) other;
        return Intrinsics.areEqual(this.v1, adsGetCategoriesResponse.v1) && Intrinsics.areEqual(this.v2, adsGetCategoriesResponse.v2);
    }

    public int hashCode() {
        List<AdsCategory> list = this.v1;
        int iHashCode = (list == null ? 0 : list.hashCode()) * 31;
        List<AdsCategory> list2 = this.v2;
        return iHashCode + (list2 != null ? list2.hashCode() : 0);
    }

    public String toString() {
        return "AdsGetCategoriesResponse(v1=" + this.v1 + ", v2=" + this.v2 + ')';
    }

    public AdsGetCategoriesResponse(List<AdsCategory> list, List<AdsCategory> list2) {
        this.v1 = list;
        this.v2 = list2;
    }

    public /* synthetic */ AdsGetCategoriesResponse(List list, List list2, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : list, (i & 2) != 0 ? null : list2);
    }

    public final List<AdsCategory> getV1() {
        return this.v1;
    }

    public final List<AdsCategory> getV2() {
        return this.v2;
    }
}
