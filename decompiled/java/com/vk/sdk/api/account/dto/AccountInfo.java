package com.vk.sdk.api.account.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.api.sdk.exceptions.VKApiCodes;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AccountInfo.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00000\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0003\n\u0002\u0010\u000b\n\u0000\n\u0002\u0010\b\n\u0002\b\u0006\n\u0002\u0010 \n\u0002\b*\b\u0086\b\u0018\u00002\u00020\u0001B§\u0001\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\n\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\f\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u0001\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\f\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0012\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u0013¢\u0006\u0002\u0010\u0014J\u000b\u0010*\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0010\u0010+\u001a\u0004\u0018\u00010\fHÆ\u0003¢\u0006\u0002\u0010\u001cJ\u000b\u0010,\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010-\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0011\u0010.\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u0013HÆ\u0003J\u000b\u0010/\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u00100\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u000b\u00101\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u00102\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0010\u00103\u001a\u0004\u0018\u00010\nHÆ\u0003¢\u0006\u0002\u0010%J\u0010\u00104\u001a\u0004\u0018\u00010\fHÆ\u0003¢\u0006\u0002\u0010\u001cJ\u0010\u00105\u001a\u0004\u0018\u00010\fHÆ\u0003¢\u0006\u0002\u0010\u001cJ\u000b\u00106\u001a\u0004\u0018\u00010\u0001HÆ\u0003J°\u0001\u00107\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\n2\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u00012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0012\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u0013HÆ\u0001¢\u0006\u0002\u00108J\u0013\u00109\u001a\u00020\n2\b\u0010:\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010;\u001a\u00020\fHÖ\u0001J\t\u0010<\u001a\u00020\u0006HÖ\u0001R\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0015\u0010\u0016R\u0018\u0010\u0005\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0017\u0010\u0018R\u0018\u0010\u0007\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0019\u0010\u0016R\u0018\u0010\b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001a\u0010\u0016R\u001a\u0010\u000f\u001a\u0004\u0018\u00010\f8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b\u001b\u0010\u001cR\u0018\u0010\u000e\u001a\u0004\u0018\u00010\u00018\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001e\u0010\u001fR\u001a\u0010\u000b\u001a\u0004\u0018\u00010\f8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b \u0010\u001cR\u0018\u0010\u0010\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b!\u0010\u0016R\u0018\u0010\u0011\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\"\u0010\u0016R\u001a\u0010\r\u001a\u0004\u0018\u00010\f8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001d\u001a\u0004\b#\u0010\u001cR\u001a\u0010\t\u001a\u0004\u0018\u00010\n8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010&\u001a\u0004\b$\u0010%R\u001e\u0010\u0012\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b'\u0010(R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b)\u0010\u0016¨\u0006="}, d2 = {"Lcom/vk/sdk/api/account/dto/AccountInfo;", "", "wishlistsAePromoBannerShow", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "2faRequired", "country", "", "httpsRequired", "intro", "showVkAppsIntro", "", "miniAppsAdsSlotId", "", "qrPromotion", "linkRedirects", VKApiCodes.PARAM_LANG, "noWallReplies", "ownPostsDefault", "subscriptions", "", "(Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Object;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/util/List;)V", "get2faRequired", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getCountry", "()Ljava/lang/String;", "getHttpsRequired", "getIntro", "getLang", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getLinkRedirects", "()Ljava/lang/Object;", "getMiniAppsAdsSlotId", "getNoWallReplies", "getOwnPostsDefault", "getQrPromotion", "getShowVkAppsIntro", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getSubscriptions", "()Ljava/util/List;", "getWishlistsAePromoBannerShow", "component1", "component10", "component11", "component12", "component13", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Object;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/util/List;)Lcom/vk/sdk/api/account/dto/AccountInfo;", "equals", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AccountInfo {

    @SerializedName("2fa_required")
    private final BaseBoolInt 2faRequired;

    @SerializedName("country")
    private final String country;

    @SerializedName("https_required")
    private final BaseBoolInt httpsRequired;

    @SerializedName("intro")
    private final BaseBoolInt intro;

    @SerializedName(VKApiCodes.PARAM_LANG)
    private final Integer lang;

    @SerializedName("link_redirects")
    private final Object linkRedirects;

    @SerializedName("mini_apps_ads_slot_id")
    private final Integer miniAppsAdsSlotId;

    @SerializedName("no_wall_replies")
    private final BaseBoolInt noWallReplies;

    @SerializedName("own_posts_default")
    private final BaseBoolInt ownPostsDefault;

    @SerializedName("qr_promotion")
    private final Integer qrPromotion;

    @SerializedName("show_vk_apps_intro")
    private final Boolean showVkAppsIntro;

    @SerializedName("subscriptions")
    private final List<Integer> subscriptions;

    @SerializedName("wishlists_ae_promo_banner_show")
    private final BaseBoolInt wishlistsAePromoBannerShow;

    public AccountInfo() {
        this(null, null, null, null, null, null, null, null, null, null, null, null, null, 8191, null);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final BaseBoolInt getWishlistsAePromoBannerShow() {
        return this.wishlistsAePromoBannerShow;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final Integer getLang() {
        return this.lang;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final BaseBoolInt getNoWallReplies() {
        return this.noWallReplies;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final BaseBoolInt getOwnPostsDefault() {
        return this.ownPostsDefault;
    }

    public final List<Integer> component13() {
        return this.subscriptions;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final BaseBoolInt get2faRequired() {
        return this.2faRequired;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getCountry() {
        return this.country;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final BaseBoolInt getHttpsRequired() {
        return this.httpsRequired;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final BaseBoolInt getIntro() {
        return this.intro;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Boolean getShowVkAppsIntro() {
        return this.showVkAppsIntro;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Integer getMiniAppsAdsSlotId() {
        return this.miniAppsAdsSlotId;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Integer getQrPromotion() {
        return this.qrPromotion;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final Object getLinkRedirects() {
        return this.linkRedirects;
    }

    public final AccountInfo copy(BaseBoolInt wishlistsAePromoBannerShow, BaseBoolInt baseBoolInt, String country, BaseBoolInt httpsRequired, BaseBoolInt intro, Boolean showVkAppsIntro, Integer miniAppsAdsSlotId, Integer qrPromotion, Object linkRedirects, Integer lang, BaseBoolInt noWallReplies, BaseBoolInt ownPostsDefault, List<Integer> subscriptions) {
        return new AccountInfo(wishlistsAePromoBannerShow, baseBoolInt, country, httpsRequired, intro, showVkAppsIntro, miniAppsAdsSlotId, qrPromotion, linkRedirects, lang, noWallReplies, ownPostsDefault, subscriptions);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AccountInfo)) {
            return false;
        }
        AccountInfo accountInfo = (AccountInfo) other;
        return this.wishlistsAePromoBannerShow == accountInfo.wishlistsAePromoBannerShow && this.2faRequired == accountInfo.2faRequired && Intrinsics.areEqual(this.country, accountInfo.country) && this.httpsRequired == accountInfo.httpsRequired && this.intro == accountInfo.intro && Intrinsics.areEqual(this.showVkAppsIntro, accountInfo.showVkAppsIntro) && Intrinsics.areEqual(this.miniAppsAdsSlotId, accountInfo.miniAppsAdsSlotId) && Intrinsics.areEqual(this.qrPromotion, accountInfo.qrPromotion) && Intrinsics.areEqual(this.linkRedirects, accountInfo.linkRedirects) && Intrinsics.areEqual(this.lang, accountInfo.lang) && this.noWallReplies == accountInfo.noWallReplies && this.ownPostsDefault == accountInfo.ownPostsDefault && Intrinsics.areEqual(this.subscriptions, accountInfo.subscriptions);
    }

    public int hashCode() {
        BaseBoolInt baseBoolInt = this.wishlistsAePromoBannerShow;
        int iHashCode = (baseBoolInt == null ? 0 : baseBoolInt.hashCode()) * 31;
        BaseBoolInt baseBoolInt2 = this.2faRequired;
        int iHashCode2 = (iHashCode + (baseBoolInt2 == null ? 0 : baseBoolInt2.hashCode())) * 31;
        String str = this.country;
        int iHashCode3 = (iHashCode2 + (str == null ? 0 : str.hashCode())) * 31;
        BaseBoolInt baseBoolInt3 = this.httpsRequired;
        int iHashCode4 = (iHashCode3 + (baseBoolInt3 == null ? 0 : baseBoolInt3.hashCode())) * 31;
        BaseBoolInt baseBoolInt4 = this.intro;
        int iHashCode5 = (iHashCode4 + (baseBoolInt4 == null ? 0 : baseBoolInt4.hashCode())) * 31;
        Boolean bool = this.showVkAppsIntro;
        int iHashCode6 = (iHashCode5 + (bool == null ? 0 : bool.hashCode())) * 31;
        Integer num = this.miniAppsAdsSlotId;
        int iHashCode7 = (iHashCode6 + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.qrPromotion;
        int iHashCode8 = (iHashCode7 + (num2 == null ? 0 : num2.hashCode())) * 31;
        Object obj = this.linkRedirects;
        int iHashCode9 = (iHashCode8 + (obj == null ? 0 : obj.hashCode())) * 31;
        Integer num3 = this.lang;
        int iHashCode10 = (iHashCode9 + (num3 == null ? 0 : num3.hashCode())) * 31;
        BaseBoolInt baseBoolInt5 = this.noWallReplies;
        int iHashCode11 = (iHashCode10 + (baseBoolInt5 == null ? 0 : baseBoolInt5.hashCode())) * 31;
        BaseBoolInt baseBoolInt6 = this.ownPostsDefault;
        int iHashCode12 = (iHashCode11 + (baseBoolInt6 == null ? 0 : baseBoolInt6.hashCode())) * 31;
        List<Integer> list = this.subscriptions;
        return iHashCode12 + (list != null ? list.hashCode() : 0);
    }

    public String toString() {
        return "AccountInfo(wishlistsAePromoBannerShow=" + this.wishlistsAePromoBannerShow + ", 2faRequired=" + this.2faRequired + ", country=" + this.country + ", httpsRequired=" + this.httpsRequired + ", intro=" + this.intro + ", showVkAppsIntro=" + this.showVkAppsIntro + ", miniAppsAdsSlotId=" + this.miniAppsAdsSlotId + ", qrPromotion=" + this.qrPromotion + ", linkRedirects=" + this.linkRedirects + ", lang=" + this.lang + ", noWallReplies=" + this.noWallReplies + ", ownPostsDefault=" + this.ownPostsDefault + ", subscriptions=" + this.subscriptions + ')';
    }

    public AccountInfo(BaseBoolInt baseBoolInt, BaseBoolInt baseBoolInt2, String str, BaseBoolInt baseBoolInt3, BaseBoolInt baseBoolInt4, Boolean bool, Integer num, Integer num2, Object obj, Integer num3, BaseBoolInt baseBoolInt5, BaseBoolInt baseBoolInt6, List<Integer> list) {
        this.wishlistsAePromoBannerShow = baseBoolInt;
        this.2faRequired = baseBoolInt2;
        this.country = str;
        this.httpsRequired = baseBoolInt3;
        this.intro = baseBoolInt4;
        this.showVkAppsIntro = bool;
        this.miniAppsAdsSlotId = num;
        this.qrPromotion = num2;
        this.linkRedirects = obj;
        this.lang = num3;
        this.noWallReplies = baseBoolInt5;
        this.ownPostsDefault = baseBoolInt6;
        this.subscriptions = list;
    }

    public /* synthetic */ AccountInfo(BaseBoolInt baseBoolInt, BaseBoolInt baseBoolInt2, String str, BaseBoolInt baseBoolInt3, BaseBoolInt baseBoolInt4, Boolean bool, Integer num, Integer num2, Object obj, Integer num3, BaseBoolInt baseBoolInt5, BaseBoolInt baseBoolInt6, List list, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : baseBoolInt, (i & 2) != 0 ? null : baseBoolInt2, (i & 4) != 0 ? null : str, (i & 8) != 0 ? null : baseBoolInt3, (i & 16) != 0 ? null : baseBoolInt4, (i & 32) != 0 ? null : bool, (i & 64) != 0 ? null : num, (i & 128) != 0 ? null : num2, (i & 256) != 0 ? null : obj, (i & 512) != 0 ? null : num3, (i & 1024) != 0 ? null : baseBoolInt5, (i & 2048) != 0 ? null : baseBoolInt6, (i & 4096) == 0 ? list : null);
    }

    public final BaseBoolInt getWishlistsAePromoBannerShow() {
        return this.wishlistsAePromoBannerShow;
    }

    public final BaseBoolInt get2faRequired() {
        return this.2faRequired;
    }

    public final String getCountry() {
        return this.country;
    }

    public final BaseBoolInt getHttpsRequired() {
        return this.httpsRequired;
    }

    public final BaseBoolInt getIntro() {
        return this.intro;
    }

    public final Boolean getShowVkAppsIntro() {
        return this.showVkAppsIntro;
    }

    public final Integer getMiniAppsAdsSlotId() {
        return this.miniAppsAdsSlotId;
    }

    public final Integer getQrPromotion() {
        return this.qrPromotion;
    }

    public final Object getLinkRedirects() {
        return this.linkRedirects;
    }

    public final Integer getLang() {
        return this.lang;
    }

    public final BaseBoolInt getNoWallReplies() {
        return this.noWallReplies;
    }

    public final BaseBoolInt getOwnPostsDefault() {
        return this.ownPostsDefault;
    }

    public final List<Integer> getSubscriptions() {
        return this.subscriptions;
    }
}
