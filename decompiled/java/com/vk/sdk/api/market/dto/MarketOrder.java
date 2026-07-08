package com.vk.sdk.api.market.dto;

import com.facebook.appevents.integrity.IntegrityManager;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.base.dto.BaseLink;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;
import org.apache.http.cookie.ClientCookie;

/* JADX INFO: compiled from: MarketOrder.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000@\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0007\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b,\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B¯\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0005\u0012\u0006\u0010\u0007\u001a\u00020\u0003\u0012\u0006\u0010\b\u001a\u00020\u0003\u0012\u0006\u0010\t\u001a\u00020\u0003\u0012\u0006\u0010\n\u001a\u00020\u000b\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0014\u001a\n\u0012\u0004\u0012\u00020\u0016\u0018\u00010\u0015\u0012\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u0018¢\u0006\u0002\u0010\u0019J\t\u00102\u001a\u00020\u0003HÆ\u0003J\u000b\u00103\u001a\u0004\u0018\u00010\rHÆ\u0003J\u000b\u00104\u001a\u0004\u0018\u00010\rHÆ\u0003J\u000b\u00105\u001a\u0004\u0018\u00010\rHÆ\u0003J\u000b\u00106\u001a\u0004\u0018\u00010\rHÆ\u0003J\u0010\u00107\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u00100J\u0011\u00108\u001a\n\u0012\u0004\u0012\u00020\u0016\u0018\u00010\u0015HÆ\u0003J\u000b\u00109\u001a\u0004\u0018\u00010\u0018HÆ\u0003J\t\u0010:\u001a\u00020\u0005HÆ\u0003J\t\u0010;\u001a\u00020\u0005HÆ\u0003J\t\u0010<\u001a\u00020\u0003HÆ\u0003J\t\u0010=\u001a\u00020\u0003HÆ\u0003J\t\u0010>\u001a\u00020\u0003HÆ\u0003J\t\u0010?\u001a\u00020\u000bHÆ\u0003J\u000b\u0010@\u001a\u0004\u0018\u00010\rHÆ\u0003J\u000b\u0010A\u001a\u0004\u0018\u00010\rHÆ\u0003JÆ\u0001\u0010B\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00052\b\b\u0002\u0010\u0007\u001a\u00020\u00032\b\b\u0002\u0010\b\u001a\u00020\u00032\b\b\u0002\u0010\t\u001a\u00020\u00032\b\b\u0002\u0010\n\u001a\u00020\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0014\u001a\n\u0012\u0004\u0012\u00020\u0016\u0018\u00010\u00152\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u0018HÆ\u0001¢\u0006\u0002\u0010CJ\u0013\u0010D\u001a\u00020E2\b\u0010F\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010G\u001a\u00020\u0003HÖ\u0001J\t\u0010H\u001a\u00020\rHÖ\u0001R\u0018\u0010\u0011\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001a\u0010\u001bR\u0018\u0010\u0017\u001a\u0004\u0018\u00010\u00188\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001c\u0010\u001dR\u0018\u0010\u0010\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001e\u0010\u001bR\u0016\u0010\u0007\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001f\u0010 R\u0018\u0010\f\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b!\u0010\u001bR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\"\u0010#R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b$\u0010 R\u0016\u0010\t\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b%\u0010 R\u0018\u0010\u0012\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b&\u0010\u001bR\u001e\u0010\u0014\u001a\n\u0012\u0004\u0012\u00020\u0016\u0018\u00010\u00158\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b'\u0010(R\u0016\u0010\b\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b)\u0010 R\u0016\u0010\n\u001a\u00020\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b*\u0010+R\u0018\u0010\u000f\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b,\u0010\u001bR\u0018\u0010\u000e\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b-\u0010\u001bR\u0016\u0010\u0006\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b.\u0010#R\u001a\u0010\u0013\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u00101\u001a\u0004\b/\u00100¨\u0006I"}, d2 = {"Lcom/vk/sdk/api/market/dto/MarketOrder;", "", "id", "", "groupId", "Lcom/vk/dto/common/id/UserId;", "userId", "date", "status", "itemsCount", "totalPrice", "Lcom/vk/sdk/api/market/dto/MarketPrice;", "displayOrderId", "", "trackNumber", "trackLink", ClientCookie.COMMENT_ATTR, IntegrityManager.INTEGRITY_TYPE_ADDRESS, "merchantComment", "weight", "previewOrderItems", "", "Lcom/vk/sdk/api/market/dto/MarketOrderItem;", "cancelInfo", "Lcom/vk/sdk/api/base/dto/BaseLink;", "(ILcom/vk/dto/common/id/UserId;Lcom/vk/dto/common/id/UserId;IIILcom/vk/sdk/api/market/dto/MarketPrice;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/util/List;Lcom/vk/sdk/api/base/dto/BaseLink;)V", "getAddress", "()Ljava/lang/String;", "getCancelInfo", "()Lcom/vk/sdk/api/base/dto/BaseLink;", "getComment", "getDate", "()I", "getDisplayOrderId", "getGroupId", "()Lcom/vk/dto/common/id/UserId;", "getId", "getItemsCount", "getMerchantComment", "getPreviewOrderItems", "()Ljava/util/List;", "getStatus", "getTotalPrice", "()Lcom/vk/sdk/api/market/dto/MarketPrice;", "getTrackLink", "getTrackNumber", "getUserId", "getWeight", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component16", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(ILcom/vk/dto/common/id/UserId;Lcom/vk/dto/common/id/UserId;IIILcom/vk/sdk/api/market/dto/MarketPrice;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/util/List;Lcom/vk/sdk/api/base/dto/BaseLink;)Lcom/vk/sdk/api/market/dto/MarketOrder;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MarketOrder {

    @SerializedName(IntegrityManager.INTEGRITY_TYPE_ADDRESS)
    private final String address;

    @SerializedName("cancel_info")
    private final BaseLink cancelInfo;

    @SerializedName(ClientCookie.COMMENT_ATTR)
    private final String comment;

    @SerializedName("date")
    private final int date;

    @SerializedName("display_order_id")
    private final String displayOrderId;

    @SerializedName(FirebaseAnalytics.Param.GROUP_ID)
    private final UserId groupId;

    @SerializedName("id")
    private final int id;

    @SerializedName("items_count")
    private final int itemsCount;

    @SerializedName("merchant_comment")
    private final String merchantComment;

    @SerializedName("preview_order_items")
    private final List<MarketOrderItem> previewOrderItems;

    @SerializedName("status")
    private final int status;

    @SerializedName("total_price")
    private final MarketPrice totalPrice;

    @SerializedName("track_link")
    private final String trackLink;

    @SerializedName("track_number")
    private final String trackNumber;

    @SerializedName("user_id")
    private final UserId userId;

    @SerializedName("weight")
    private final Integer weight;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final String getTrackLink() {
        return this.trackLink;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final String getComment() {
        return this.comment;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final String getAddress() {
        return this.address;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final String getMerchantComment() {
        return this.merchantComment;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final Integer getWeight() {
        return this.weight;
    }

    public final List<MarketOrderItem> component15() {
        return this.previewOrderItems;
    }

    /* JADX INFO: renamed from: component16, reason: from getter */
    public final BaseLink getCancelInfo() {
        return this.cancelInfo;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final UserId getGroupId() {
        return this.groupId;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final UserId getUserId() {
        return this.userId;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final int getDate() {
        return this.date;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final int getStatus() {
        return this.status;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final int getItemsCount() {
        return this.itemsCount;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final MarketPrice getTotalPrice() {
        return this.totalPrice;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final String getDisplayOrderId() {
        return this.displayOrderId;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final String getTrackNumber() {
        return this.trackNumber;
    }

    public final MarketOrder copy(int id, UserId groupId, UserId userId, int date, int status, int itemsCount, MarketPrice totalPrice, String displayOrderId, String trackNumber, String trackLink, String comment, String address, String merchantComment, Integer weight, List<MarketOrderItem> previewOrderItems, BaseLink cancelInfo) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        Intrinsics.checkNotNullParameter(userId, "userId");
        Intrinsics.checkNotNullParameter(totalPrice, "totalPrice");
        return new MarketOrder(id, groupId, userId, date, status, itemsCount, totalPrice, displayOrderId, trackNumber, trackLink, comment, address, merchantComment, weight, previewOrderItems, cancelInfo);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MarketOrder)) {
            return false;
        }
        MarketOrder marketOrder = (MarketOrder) other;
        return this.id == marketOrder.id && Intrinsics.areEqual(this.groupId, marketOrder.groupId) && Intrinsics.areEqual(this.userId, marketOrder.userId) && this.date == marketOrder.date && this.status == marketOrder.status && this.itemsCount == marketOrder.itemsCount && Intrinsics.areEqual(this.totalPrice, marketOrder.totalPrice) && Intrinsics.areEqual(this.displayOrderId, marketOrder.displayOrderId) && Intrinsics.areEqual(this.trackNumber, marketOrder.trackNumber) && Intrinsics.areEqual(this.trackLink, marketOrder.trackLink) && Intrinsics.areEqual(this.comment, marketOrder.comment) && Intrinsics.areEqual(this.address, marketOrder.address) && Intrinsics.areEqual(this.merchantComment, marketOrder.merchantComment) && Intrinsics.areEqual(this.weight, marketOrder.weight) && Intrinsics.areEqual(this.previewOrderItems, marketOrder.previewOrderItems) && Intrinsics.areEqual(this.cancelInfo, marketOrder.cancelInfo);
    }

    public int hashCode() {
        int iHashCode = ((((((((((((this.id * 31) + this.groupId.hashCode()) * 31) + this.userId.hashCode()) * 31) + this.date) * 31) + this.status) * 31) + this.itemsCount) * 31) + this.totalPrice.hashCode()) * 31;
        String str = this.displayOrderId;
        int iHashCode2 = (iHashCode + (str == null ? 0 : str.hashCode())) * 31;
        String str2 = this.trackNumber;
        int iHashCode3 = (iHashCode2 + (str2 == null ? 0 : str2.hashCode())) * 31;
        String str3 = this.trackLink;
        int iHashCode4 = (iHashCode3 + (str3 == null ? 0 : str3.hashCode())) * 31;
        String str4 = this.comment;
        int iHashCode5 = (iHashCode4 + (str4 == null ? 0 : str4.hashCode())) * 31;
        String str5 = this.address;
        int iHashCode6 = (iHashCode5 + (str5 == null ? 0 : str5.hashCode())) * 31;
        String str6 = this.merchantComment;
        int iHashCode7 = (iHashCode6 + (str6 == null ? 0 : str6.hashCode())) * 31;
        Integer num = this.weight;
        int iHashCode8 = (iHashCode7 + (num == null ? 0 : num.hashCode())) * 31;
        List<MarketOrderItem> list = this.previewOrderItems;
        int iHashCode9 = (iHashCode8 + (list == null ? 0 : list.hashCode())) * 31;
        BaseLink baseLink = this.cancelInfo;
        return iHashCode9 + (baseLink != null ? baseLink.hashCode() : 0);
    }

    public String toString() {
        return "MarketOrder(id=" + this.id + ", groupId=" + this.groupId + ", userId=" + this.userId + ", date=" + this.date + ", status=" + this.status + ", itemsCount=" + this.itemsCount + ", totalPrice=" + this.totalPrice + ", displayOrderId=" + this.displayOrderId + ", trackNumber=" + this.trackNumber + ", trackLink=" + this.trackLink + ", comment=" + this.comment + ", address=" + this.address + ", merchantComment=" + this.merchantComment + ", weight=" + this.weight + ", previewOrderItems=" + this.previewOrderItems + ", cancelInfo=" + this.cancelInfo + ')';
    }

    public MarketOrder(int i, UserId groupId, UserId userId, int i2, int i3, int i4, MarketPrice totalPrice, String str, String str2, String str3, String str4, String str5, String str6, Integer num, List<MarketOrderItem> list, BaseLink baseLink) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        Intrinsics.checkNotNullParameter(userId, "userId");
        Intrinsics.checkNotNullParameter(totalPrice, "totalPrice");
        this.id = i;
        this.groupId = groupId;
        this.userId = userId;
        this.date = i2;
        this.status = i3;
        this.itemsCount = i4;
        this.totalPrice = totalPrice;
        this.displayOrderId = str;
        this.trackNumber = str2;
        this.trackLink = str3;
        this.comment = str4;
        this.address = str5;
        this.merchantComment = str6;
        this.weight = num;
        this.previewOrderItems = list;
        this.cancelInfo = baseLink;
    }

    public /* synthetic */ MarketOrder(int i, UserId userId, UserId userId2, int i2, int i3, int i4, MarketPrice marketPrice, String str, String str2, String str3, String str4, String str5, String str6, Integer num, List list, BaseLink baseLink, int i5, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, userId, userId2, i2, i3, i4, marketPrice, (i5 & 128) != 0 ? null : str, (i5 & 256) != 0 ? null : str2, (i5 & 512) != 0 ? null : str3, (i5 & 1024) != 0 ? null : str4, (i5 & 2048) != 0 ? null : str5, (i5 & 4096) != 0 ? null : str6, (i5 & 8192) != 0 ? null : num, (i5 & 16384) != 0 ? null : list, (i5 & 32768) != 0 ? null : baseLink);
    }

    public final int getId() {
        return this.id;
    }

    public final UserId getGroupId() {
        return this.groupId;
    }

    public final UserId getUserId() {
        return this.userId;
    }

    public final int getDate() {
        return this.date;
    }

    public final int getStatus() {
        return this.status;
    }

    public final int getItemsCount() {
        return this.itemsCount;
    }

    public final MarketPrice getTotalPrice() {
        return this.totalPrice;
    }

    public final String getDisplayOrderId() {
        return this.displayOrderId;
    }

    public final String getTrackNumber() {
        return this.trackNumber;
    }

    public final String getTrackLink() {
        return this.trackLink;
    }

    public final String getComment() {
        return this.comment;
    }

    public final String getAddress() {
        return this.address;
    }

    public final String getMerchantComment() {
        return this.merchantComment;
    }

    public final Integer getWeight() {
        return this.weight;
    }

    public final List<MarketOrderItem> getPreviewOrderItems() {
        return this.previewOrderItems;
    }

    public final BaseLink getCancelInfo() {
        return this.cancelInfo;
    }
}
