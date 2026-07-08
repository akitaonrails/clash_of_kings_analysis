package com.vk.sdk.api.gifts.dto;

import com.facebook.share.internal.ShareConstants;
import com.google.gson.annotations.SerializedName;
import io.branch.referral.Branch;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: GiftsGift.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00000\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0017\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001BY\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f¢\u0006\u0002\u0010\rJ\u0010\u0010\u001a\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000fJ\u0010\u0010\u001b\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000fJ\u000b\u0010\u001c\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u000b\u0010\u001d\u001a\u0004\u0018\u00010\bHÆ\u0003J\u0010\u0010\u001e\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000fJ\u000b\u0010\u001f\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010 \u001a\u0004\u0018\u00010\fHÆ\u0003Jb\u0010!\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\fHÆ\u0001¢\u0006\u0002\u0010\"J\u0013\u0010#\u001a\u00020$2\b\u0010%\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010&\u001a\u00020\u0003HÖ\u0001J\t\u0010'\u001a\u00020\bHÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0010\u001a\u0004\b\u000e\u0010\u000fR\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0010\u001a\u0004\b\u0011\u0010\u000fR\u0018\u0010\u0005\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u0013R\u0018\u0010\u0007\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\u0015R\u001a\u0010\t\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0010\u001a\u0004\b\u0016\u0010\u000fR\u0018\u0010\n\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0017\u0010\u0015R\u0018\u0010\u000b\u001a\u0004\u0018\u00010\f8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0018\u0010\u0019¨\u0006("}, d2 = {"Lcom/vk/sdk/api/gifts/dto/GiftsGift;", "", "date", "", "fromId", Branch.FEATURE_TAG_GIFT, "Lcom/vk/sdk/api/gifts/dto/GiftsLayout;", "giftHash", "", "id", "message", ShareConstants.WEB_DIALOG_PARAM_PRIVACY, "Lcom/vk/sdk/api/gifts/dto/GiftsGiftPrivacy;", "(Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/gifts/dto/GiftsLayout;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Lcom/vk/sdk/api/gifts/dto/GiftsGiftPrivacy;)V", "getDate", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getFromId", "getGift", "()Lcom/vk/sdk/api/gifts/dto/GiftsLayout;", "getGiftHash", "()Ljava/lang/String;", "getId", "getMessage", "getPrivacy", "()Lcom/vk/sdk/api/gifts/dto/GiftsGiftPrivacy;", "component1", "component2", "component3", "component4", "component5", "component6", "component7", "copy", "(Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/gifts/dto/GiftsLayout;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Lcom/vk/sdk/api/gifts/dto/GiftsGiftPrivacy;)Lcom/vk/sdk/api/gifts/dto/GiftsGift;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class GiftsGift {

    @SerializedName("date")
    private final Integer date;

    @SerializedName("from_id")
    private final Integer fromId;

    @SerializedName(Branch.FEATURE_TAG_GIFT)
    private final GiftsLayout gift;

    @SerializedName("gift_hash")
    private final String giftHash;

    @SerializedName("id")
    private final Integer id;

    @SerializedName("message")
    private final String message;

    @SerializedName(ShareConstants.WEB_DIALOG_PARAM_PRIVACY)
    private final GiftsGiftPrivacy privacy;

    public GiftsGift() {
        this(null, null, null, null, null, null, null, 127, null);
    }

    public static /* synthetic */ GiftsGift copy$default(GiftsGift giftsGift, Integer num, Integer num2, GiftsLayout giftsLayout, String str, Integer num3, String str2, GiftsGiftPrivacy giftsGiftPrivacy, int i, Object obj) {
        if ((i & 1) != 0) {
            num = giftsGift.date;
        }
        if ((i & 2) != 0) {
            num2 = giftsGift.fromId;
        }
        Integer num4 = num2;
        if ((i & 4) != 0) {
            giftsLayout = giftsGift.gift;
        }
        GiftsLayout giftsLayout2 = giftsLayout;
        if ((i & 8) != 0) {
            str = giftsGift.giftHash;
        }
        String str3 = str;
        if ((i & 16) != 0) {
            num3 = giftsGift.id;
        }
        Integer num5 = num3;
        if ((i & 32) != 0) {
            str2 = giftsGift.message;
        }
        String str4 = str2;
        if ((i & 64) != 0) {
            giftsGiftPrivacy = giftsGift.privacy;
        }
        return giftsGift.copy(num, num4, giftsLayout2, str3, num5, str4, giftsGiftPrivacy);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getDate() {
        return this.date;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getFromId() {
        return this.fromId;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final GiftsLayout getGift() {
        return this.gift;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getGiftHash() {
        return this.giftHash;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final Integer getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final String getMessage() {
        return this.message;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final GiftsGiftPrivacy getPrivacy() {
        return this.privacy;
    }

    public final GiftsGift copy(Integer date, Integer fromId, GiftsLayout gift, String giftHash, Integer id, String message, GiftsGiftPrivacy privacy) {
        return new GiftsGift(date, fromId, gift, giftHash, id, message, privacy);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof GiftsGift)) {
            return false;
        }
        GiftsGift giftsGift = (GiftsGift) other;
        return Intrinsics.areEqual(this.date, giftsGift.date) && Intrinsics.areEqual(this.fromId, giftsGift.fromId) && Intrinsics.areEqual(this.gift, giftsGift.gift) && Intrinsics.areEqual(this.giftHash, giftsGift.giftHash) && Intrinsics.areEqual(this.id, giftsGift.id) && Intrinsics.areEqual(this.message, giftsGift.message) && this.privacy == giftsGift.privacy;
    }

    public int hashCode() {
        Integer num = this.date;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        Integer num2 = this.fromId;
        int iHashCode2 = (iHashCode + (num2 == null ? 0 : num2.hashCode())) * 31;
        GiftsLayout giftsLayout = this.gift;
        int iHashCode3 = (iHashCode2 + (giftsLayout == null ? 0 : giftsLayout.hashCode())) * 31;
        String str = this.giftHash;
        int iHashCode4 = (iHashCode3 + (str == null ? 0 : str.hashCode())) * 31;
        Integer num3 = this.id;
        int iHashCode5 = (iHashCode4 + (num3 == null ? 0 : num3.hashCode())) * 31;
        String str2 = this.message;
        int iHashCode6 = (iHashCode5 + (str2 == null ? 0 : str2.hashCode())) * 31;
        GiftsGiftPrivacy giftsGiftPrivacy = this.privacy;
        return iHashCode6 + (giftsGiftPrivacy != null ? giftsGiftPrivacy.hashCode() : 0);
    }

    public String toString() {
        return "GiftsGift(date=" + this.date + ", fromId=" + this.fromId + ", gift=" + this.gift + ", giftHash=" + this.giftHash + ", id=" + this.id + ", message=" + this.message + ", privacy=" + this.privacy + ')';
    }

    public GiftsGift(Integer num, Integer num2, GiftsLayout giftsLayout, String str, Integer num3, String str2, GiftsGiftPrivacy giftsGiftPrivacy) {
        this.date = num;
        this.fromId = num2;
        this.gift = giftsLayout;
        this.giftHash = str;
        this.id = num3;
        this.message = str2;
        this.privacy = giftsGiftPrivacy;
    }

    public /* synthetic */ GiftsGift(Integer num, Integer num2, GiftsLayout giftsLayout, String str, Integer num3, String str2, GiftsGiftPrivacy giftsGiftPrivacy, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : num2, (i & 4) != 0 ? null : giftsLayout, (i & 8) != 0 ? null : str, (i & 16) != 0 ? null : num3, (i & 32) != 0 ? null : str2, (i & 64) != 0 ? null : giftsGiftPrivacy);
    }

    public final Integer getDate() {
        return this.date;
    }

    public final Integer getFromId() {
        return this.fromId;
    }

    public final GiftsLayout getGift() {
        return this.gift;
    }

    public final String getGiftHash() {
        return this.giftHash;
    }

    public final Integer getId() {
        return this.id;
    }

    public final String getMessage() {
        return this.message;
    }

    public final GiftsGiftPrivacy getPrivacy() {
        return this.privacy;
    }
}
