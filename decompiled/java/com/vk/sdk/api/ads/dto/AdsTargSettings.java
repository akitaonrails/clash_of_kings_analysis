package com.vk.sdk.api.ads.dto;

import com.google.android.gms.drive.DriveFile;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import com.vk.sdk.api.base.dto.BasePropertyExists;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsTargSettings.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000:\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0004\n\u0002\u0010\u000e\n\u0002\b\n\n\u0002\u0018\u0002\n\u0002\b\b\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\bO\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B\u0085\u0003\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0013\u0012\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\u001c\u0012\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\u001f\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010 \u001a\u0004\u0018\u00010!\u0012\n\b\u0002\u0010\"\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010#\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010$\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010%\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010&\u001a\u0004\u0018\u00010\b¢\u0006\u0002\u0010'J\u0010\u0010N\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010)J\u0010\u0010O\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010)J\u000b\u0010P\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010Q\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010R\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010S\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010T\u001a\u0004\u0018\u00010\u0013HÆ\u0003J\u000b\u0010U\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010V\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010W\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010X\u001a\u0004\u0018\u00010\bHÆ\u0003J\u0010\u0010Y\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010)J\u0010\u0010Z\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010)J\u0010\u0010[\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010)J\u000b\u0010\\\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010]\u001a\u0004\u0018\u00010\u001cHÆ\u0003J\u000b\u0010^\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010_\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010`\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010a\u001a\u0004\u0018\u00010!HÆ\u0003J\u0010\u0010b\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010)J\u0010\u0010c\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010)J\u0010\u0010d\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010)J\u000b\u0010e\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010f\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010g\u001a\u0004\u0018\u00010\bHÆ\u0003J\u0010\u0010h\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010)J\u000b\u0010i\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010j\u001a\u0004\u0018\u00010\bHÆ\u0003J\u0010\u0010k\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010)J\u000b\u0010l\u001a\u0004\u0018\u00010\bHÆ\u0003J\u000b\u0010m\u001a\u0004\u0018\u00010\bHÆ\u0003J\u008e\u0003\u0010n\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u00132\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\u001c2\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\u001f\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010 \u001a\u0004\u0018\u00010!2\n\b\u0002\u0010\"\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010#\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010$\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010%\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010&\u001a\u0004\u0018\u00010\bHÆ\u0001¢\u0006\u0002\u0010oJ\u0013\u0010p\u001a\u00020q2\b\u0010r\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010s\u001a\u00020\u0003HÖ\u0001J\t\u0010t\u001a\u00020\bHÖ\u0001R\u001a\u0010\u0005\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010*\u001a\u0004\b(\u0010)R\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010*\u001a\u0004\b+\u0010)R\u0018\u0010\u0007\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b,\u0010-R\u0018\u0010\t\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b.\u0010-R\u001a\u0010\n\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010*\u001a\u0004\b/\u0010)R\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010*\u001a\u0004\b0\u0010)R\u0018\u0010\u000b\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b1\u0010-R\u0018\u0010\f\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b2\u0010-R\u001a\u0010\r\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010*\u001a\u0004\b3\u0010)R\u0018\u0010\u000e\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b4\u0010-R\u0018\u0010\u000f\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b5\u0010-R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010*\u001a\u0004\b6\u0010)R\u0018\u0010\u0010\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b7\u0010-R\u0018\u0010\u0011\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b8\u0010-R\u0018\u0010\u0012\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b9\u0010:R\u0018\u0010\u0014\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b;\u0010-R\u0018\u0010\u0015\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b<\u0010-R\u0018\u0010\u0016\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b=\u0010-R\u0018\u0010\u0017\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b>\u0010-R\u001a\u0010\u0018\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010*\u001a\u0004\b?\u0010)R\u001a\u0010\u0019\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010*\u001a\u0004\b@\u0010)R\u0018\u0010\u001a\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bA\u0010-R\u0018\u0010\u001b\u001a\u0004\u0018\u00010\u001c8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bB\u0010CR\u0018\u0010\u001d\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bD\u0010-R\u0018\u0010\u001e\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bE\u0010-R\u0018\u0010\u001f\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bF\u0010-R\u0018\u0010 \u001a\u0004\u0018\u00010!8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bG\u0010HR\u001a\u0010\"\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010*\u001a\u0004\bI\u0010)R\u001a\u0010#\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010*\u001a\u0004\bJ\u0010)R\u0018\u0010$\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bK\u0010-R\u0018\u0010%\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bL\u0010-R\u0018\u0010&\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bM\u0010-¨\u0006u"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsTargSettings;", "", "id", "", "campaignId", "ageFrom", "ageTo", "apps", "", "appsNot", "birthday", "cities", "citiesNot", "country", "districts", "groups", "interestCategories", "interests", "paying", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "positions", "religions", "retargetingGroups", "retargetingGroupsNot", "schoolFrom", "schoolTo", "schools", "sex", "Lcom/vk/sdk/api/ads/dto/AdsCriteriaSex;", "stations", "statuses", "streets", "travellers", "Lcom/vk/sdk/api/base/dto/BasePropertyExists;", "uniFrom", "uniTo", "userBrowsers", "userDevices", "userOs", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Lcom/vk/sdk/api/ads/dto/AdsCriteriaSex;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BasePropertyExists;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V", "getAgeFrom", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getAgeTo", "getApps", "()Ljava/lang/String;", "getAppsNot", "getBirthday", "getCampaignId", "getCities", "getCitiesNot", "getCountry", "getDistricts", "getGroups", "getId", "getInterestCategories", "getInterests", "getPaying", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getPositions", "getReligions", "getRetargetingGroups", "getRetargetingGroupsNot", "getSchoolFrom", "getSchoolTo", "getSchools", "getSex", "()Lcom/vk/sdk/api/ads/dto/AdsCriteriaSex;", "getStations", "getStatuses", "getStreets", "getTravellers", "()Lcom/vk/sdk/api/base/dto/BasePropertyExists;", "getUniFrom", "getUniTo", "getUserBrowsers", "getUserDevices", "getUserOs", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component16", "component17", "component18", "component19", "component2", "component20", "component21", "component22", "component23", "component24", "component25", "component26", "component27", "component28", "component29", "component3", "component30", "component31", "component32", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Lcom/vk/sdk/api/ads/dto/AdsCriteriaSex;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BasePropertyExists;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/vk/sdk/api/ads/dto/AdsTargSettings;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsTargSettings {

    @SerializedName("age_from")
    private final Integer ageFrom;

    @SerializedName("age_to")
    private final Integer ageTo;

    @SerializedName("apps")
    private final String apps;

    @SerializedName("apps_not")
    private final String appsNot;

    @SerializedName("birthday")
    private final Integer birthday;

    @SerializedName("campaign_id")
    private final Integer campaignId;

    @SerializedName("cities")
    private final String cities;

    @SerializedName("cities_not")
    private final String citiesNot;

    @SerializedName("country")
    private final Integer country;

    @SerializedName("districts")
    private final String districts;

    @SerializedName("groups")
    private final String groups;

    @SerializedName("id")
    private final Integer id;

    @SerializedName("interest_categories")
    private final String interestCategories;

    @SerializedName("interests")
    private final String interests;

    @SerializedName("paying")
    private final BaseBoolInt paying;

    @SerializedName("positions")
    private final String positions;

    @SerializedName("religions")
    private final String religions;

    @SerializedName("retargeting_groups")
    private final String retargetingGroups;

    @SerializedName("retargeting_groups_not")
    private final String retargetingGroupsNot;

    @SerializedName("school_from")
    private final Integer schoolFrom;

    @SerializedName("school_to")
    private final Integer schoolTo;

    @SerializedName("schools")
    private final String schools;

    @SerializedName("sex")
    private final AdsCriteriaSex sex;

    @SerializedName("stations")
    private final String stations;

    @SerializedName("statuses")
    private final String statuses;

    @SerializedName("streets")
    private final String streets;

    @SerializedName("travellers")
    private final BasePropertyExists travellers;

    @SerializedName("uni_from")
    private final Integer uniFrom;

    @SerializedName("uni_to")
    private final Integer uniTo;

    @SerializedName("user_browsers")
    private final String userBrowsers;

    @SerializedName("user_devices")
    private final String userDevices;

    @SerializedName("user_os")
    private final String userOs;

    public AdsTargSettings() {
        this(null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, -1, null);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final Integer getCountry() {
        return this.country;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final String getDistricts() {
        return this.districts;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final String getGroups() {
        return this.groups;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final String getInterestCategories() {
        return this.interestCategories;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final String getInterests() {
        return this.interests;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final BaseBoolInt getPaying() {
        return this.paying;
    }

    /* JADX INFO: renamed from: component16, reason: from getter */
    public final String getPositions() {
        return this.positions;
    }

    /* JADX INFO: renamed from: component17, reason: from getter */
    public final String getReligions() {
        return this.religions;
    }

    /* JADX INFO: renamed from: component18, reason: from getter */
    public final String getRetargetingGroups() {
        return this.retargetingGroups;
    }

    /* JADX INFO: renamed from: component19, reason: from getter */
    public final String getRetargetingGroupsNot() {
        return this.retargetingGroupsNot;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getCampaignId() {
        return this.campaignId;
    }

    /* JADX INFO: renamed from: component20, reason: from getter */
    public final Integer getSchoolFrom() {
        return this.schoolFrom;
    }

    /* JADX INFO: renamed from: component21, reason: from getter */
    public final Integer getSchoolTo() {
        return this.schoolTo;
    }

    /* JADX INFO: renamed from: component22, reason: from getter */
    public final String getSchools() {
        return this.schools;
    }

    /* JADX INFO: renamed from: component23, reason: from getter */
    public final AdsCriteriaSex getSex() {
        return this.sex;
    }

    /* JADX INFO: renamed from: component24, reason: from getter */
    public final String getStations() {
        return this.stations;
    }

    /* JADX INFO: renamed from: component25, reason: from getter */
    public final String getStatuses() {
        return this.statuses;
    }

    /* JADX INFO: renamed from: component26, reason: from getter */
    public final String getStreets() {
        return this.streets;
    }

    /* JADX INFO: renamed from: component27, reason: from getter */
    public final BasePropertyExists getTravellers() {
        return this.travellers;
    }

    /* JADX INFO: renamed from: component28, reason: from getter */
    public final Integer getUniFrom() {
        return this.uniFrom;
    }

    /* JADX INFO: renamed from: component29, reason: from getter */
    public final Integer getUniTo() {
        return this.uniTo;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getAgeFrom() {
        return this.ageFrom;
    }

    /* JADX INFO: renamed from: component30, reason: from getter */
    public final String getUserBrowsers() {
        return this.userBrowsers;
    }

    /* JADX INFO: renamed from: component31, reason: from getter */
    public final String getUserDevices() {
        return this.userDevices;
    }

    /* JADX INFO: renamed from: component32, reason: from getter */
    public final String getUserOs() {
        return this.userOs;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getAgeTo() {
        return this.ageTo;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getApps() {
        return this.apps;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final String getAppsNot() {
        return this.appsNot;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Integer getBirthday() {
        return this.birthday;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final String getCities() {
        return this.cities;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final String getCitiesNot() {
        return this.citiesNot;
    }

    public final AdsTargSettings copy(Integer id, Integer campaignId, Integer ageFrom, Integer ageTo, String apps, String appsNot, Integer birthday, String cities, String citiesNot, Integer country, String districts, String groups, String interestCategories, String interests, BaseBoolInt paying, String positions, String religions, String retargetingGroups, String retargetingGroupsNot, Integer schoolFrom, Integer schoolTo, String schools, AdsCriteriaSex sex, String stations, String statuses, String streets, BasePropertyExists travellers, Integer uniFrom, Integer uniTo, String userBrowsers, String userDevices, String userOs) {
        return new AdsTargSettings(id, campaignId, ageFrom, ageTo, apps, appsNot, birthday, cities, citiesNot, country, districts, groups, interestCategories, interests, paying, positions, religions, retargetingGroups, retargetingGroupsNot, schoolFrom, schoolTo, schools, sex, stations, statuses, streets, travellers, uniFrom, uniTo, userBrowsers, userDevices, userOs);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AdsTargSettings)) {
            return false;
        }
        AdsTargSettings adsTargSettings = (AdsTargSettings) other;
        return Intrinsics.areEqual(this.id, adsTargSettings.id) && Intrinsics.areEqual(this.campaignId, adsTargSettings.campaignId) && Intrinsics.areEqual(this.ageFrom, adsTargSettings.ageFrom) && Intrinsics.areEqual(this.ageTo, adsTargSettings.ageTo) && Intrinsics.areEqual(this.apps, adsTargSettings.apps) && Intrinsics.areEqual(this.appsNot, adsTargSettings.appsNot) && Intrinsics.areEqual(this.birthday, adsTargSettings.birthday) && Intrinsics.areEqual(this.cities, adsTargSettings.cities) && Intrinsics.areEqual(this.citiesNot, adsTargSettings.citiesNot) && Intrinsics.areEqual(this.country, adsTargSettings.country) && Intrinsics.areEqual(this.districts, adsTargSettings.districts) && Intrinsics.areEqual(this.groups, adsTargSettings.groups) && Intrinsics.areEqual(this.interestCategories, adsTargSettings.interestCategories) && Intrinsics.areEqual(this.interests, adsTargSettings.interests) && this.paying == adsTargSettings.paying && Intrinsics.areEqual(this.positions, adsTargSettings.positions) && Intrinsics.areEqual(this.religions, adsTargSettings.religions) && Intrinsics.areEqual(this.retargetingGroups, adsTargSettings.retargetingGroups) && Intrinsics.areEqual(this.retargetingGroupsNot, adsTargSettings.retargetingGroupsNot) && Intrinsics.areEqual(this.schoolFrom, adsTargSettings.schoolFrom) && Intrinsics.areEqual(this.schoolTo, adsTargSettings.schoolTo) && Intrinsics.areEqual(this.schools, adsTargSettings.schools) && this.sex == adsTargSettings.sex && Intrinsics.areEqual(this.stations, adsTargSettings.stations) && Intrinsics.areEqual(this.statuses, adsTargSettings.statuses) && Intrinsics.areEqual(this.streets, adsTargSettings.streets) && this.travellers == adsTargSettings.travellers && Intrinsics.areEqual(this.uniFrom, adsTargSettings.uniFrom) && Intrinsics.areEqual(this.uniTo, adsTargSettings.uniTo) && Intrinsics.areEqual(this.userBrowsers, adsTargSettings.userBrowsers) && Intrinsics.areEqual(this.userDevices, adsTargSettings.userDevices) && Intrinsics.areEqual(this.userOs, adsTargSettings.userOs);
    }

    public int hashCode() {
        Integer num = this.id;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        Integer num2 = this.campaignId;
        int iHashCode2 = (iHashCode + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.ageFrom;
        int iHashCode3 = (iHashCode2 + (num3 == null ? 0 : num3.hashCode())) * 31;
        Integer num4 = this.ageTo;
        int iHashCode4 = (iHashCode3 + (num4 == null ? 0 : num4.hashCode())) * 31;
        String str = this.apps;
        int iHashCode5 = (iHashCode4 + (str == null ? 0 : str.hashCode())) * 31;
        String str2 = this.appsNot;
        int iHashCode6 = (iHashCode5 + (str2 == null ? 0 : str2.hashCode())) * 31;
        Integer num5 = this.birthday;
        int iHashCode7 = (iHashCode6 + (num5 == null ? 0 : num5.hashCode())) * 31;
        String str3 = this.cities;
        int iHashCode8 = (iHashCode7 + (str3 == null ? 0 : str3.hashCode())) * 31;
        String str4 = this.citiesNot;
        int iHashCode9 = (iHashCode8 + (str4 == null ? 0 : str4.hashCode())) * 31;
        Integer num6 = this.country;
        int iHashCode10 = (iHashCode9 + (num6 == null ? 0 : num6.hashCode())) * 31;
        String str5 = this.districts;
        int iHashCode11 = (iHashCode10 + (str5 == null ? 0 : str5.hashCode())) * 31;
        String str6 = this.groups;
        int iHashCode12 = (iHashCode11 + (str6 == null ? 0 : str6.hashCode())) * 31;
        String str7 = this.interestCategories;
        int iHashCode13 = (iHashCode12 + (str7 == null ? 0 : str7.hashCode())) * 31;
        String str8 = this.interests;
        int iHashCode14 = (iHashCode13 + (str8 == null ? 0 : str8.hashCode())) * 31;
        BaseBoolInt baseBoolInt = this.paying;
        int iHashCode15 = (iHashCode14 + (baseBoolInt == null ? 0 : baseBoolInt.hashCode())) * 31;
        String str9 = this.positions;
        int iHashCode16 = (iHashCode15 + (str9 == null ? 0 : str9.hashCode())) * 31;
        String str10 = this.religions;
        int iHashCode17 = (iHashCode16 + (str10 == null ? 0 : str10.hashCode())) * 31;
        String str11 = this.retargetingGroups;
        int iHashCode18 = (iHashCode17 + (str11 == null ? 0 : str11.hashCode())) * 31;
        String str12 = this.retargetingGroupsNot;
        int iHashCode19 = (iHashCode18 + (str12 == null ? 0 : str12.hashCode())) * 31;
        Integer num7 = this.schoolFrom;
        int iHashCode20 = (iHashCode19 + (num7 == null ? 0 : num7.hashCode())) * 31;
        Integer num8 = this.schoolTo;
        int iHashCode21 = (iHashCode20 + (num8 == null ? 0 : num8.hashCode())) * 31;
        String str13 = this.schools;
        int iHashCode22 = (iHashCode21 + (str13 == null ? 0 : str13.hashCode())) * 31;
        AdsCriteriaSex adsCriteriaSex = this.sex;
        int iHashCode23 = (iHashCode22 + (adsCriteriaSex == null ? 0 : adsCriteriaSex.hashCode())) * 31;
        String str14 = this.stations;
        int iHashCode24 = (iHashCode23 + (str14 == null ? 0 : str14.hashCode())) * 31;
        String str15 = this.statuses;
        int iHashCode25 = (iHashCode24 + (str15 == null ? 0 : str15.hashCode())) * 31;
        String str16 = this.streets;
        int iHashCode26 = (iHashCode25 + (str16 == null ? 0 : str16.hashCode())) * 31;
        BasePropertyExists basePropertyExists = this.travellers;
        int iHashCode27 = (iHashCode26 + (basePropertyExists == null ? 0 : basePropertyExists.hashCode())) * 31;
        Integer num9 = this.uniFrom;
        int iHashCode28 = (iHashCode27 + (num9 == null ? 0 : num9.hashCode())) * 31;
        Integer num10 = this.uniTo;
        int iHashCode29 = (iHashCode28 + (num10 == null ? 0 : num10.hashCode())) * 31;
        String str17 = this.userBrowsers;
        int iHashCode30 = (iHashCode29 + (str17 == null ? 0 : str17.hashCode())) * 31;
        String str18 = this.userDevices;
        int iHashCode31 = (iHashCode30 + (str18 == null ? 0 : str18.hashCode())) * 31;
        String str19 = this.userOs;
        return iHashCode31 + (str19 != null ? str19.hashCode() : 0);
    }

    public String toString() {
        return "AdsTargSettings(id=" + this.id + ", campaignId=" + this.campaignId + ", ageFrom=" + this.ageFrom + ", ageTo=" + this.ageTo + ", apps=" + this.apps + ", appsNot=" + this.appsNot + ", birthday=" + this.birthday + ", cities=" + this.cities + ", citiesNot=" + this.citiesNot + ", country=" + this.country + ", districts=" + this.districts + ", groups=" + this.groups + ", interestCategories=" + this.interestCategories + ", interests=" + this.interests + ", paying=" + this.paying + ", positions=" + this.positions + ", religions=" + this.religions + ", retargetingGroups=" + this.retargetingGroups + ", retargetingGroupsNot=" + this.retargetingGroupsNot + ", schoolFrom=" + this.schoolFrom + ", schoolTo=" + this.schoolTo + ", schools=" + this.schools + ", sex=" + this.sex + ", stations=" + this.stations + ", statuses=" + this.statuses + ", streets=" + this.streets + ", travellers=" + this.travellers + ", uniFrom=" + this.uniFrom + ", uniTo=" + this.uniTo + ", userBrowsers=" + this.userBrowsers + ", userDevices=" + this.userDevices + ", userOs=" + this.userOs + ')';
    }

    public AdsTargSettings(Integer num, Integer num2, Integer num3, Integer num4, String str, String str2, Integer num5, String str3, String str4, Integer num6, String str5, String str6, String str7, String str8, BaseBoolInt baseBoolInt, String str9, String str10, String str11, String str12, Integer num7, Integer num8, String str13, AdsCriteriaSex adsCriteriaSex, String str14, String str15, String str16, BasePropertyExists basePropertyExists, Integer num9, Integer num10, String str17, String str18, String str19) {
        this.id = num;
        this.campaignId = num2;
        this.ageFrom = num3;
        this.ageTo = num4;
        this.apps = str;
        this.appsNot = str2;
        this.birthday = num5;
        this.cities = str3;
        this.citiesNot = str4;
        this.country = num6;
        this.districts = str5;
        this.groups = str6;
        this.interestCategories = str7;
        this.interests = str8;
        this.paying = baseBoolInt;
        this.positions = str9;
        this.religions = str10;
        this.retargetingGroups = str11;
        this.retargetingGroupsNot = str12;
        this.schoolFrom = num7;
        this.schoolTo = num8;
        this.schools = str13;
        this.sex = adsCriteriaSex;
        this.stations = str14;
        this.statuses = str15;
        this.streets = str16;
        this.travellers = basePropertyExists;
        this.uniFrom = num9;
        this.uniTo = num10;
        this.userBrowsers = str17;
        this.userDevices = str18;
        this.userOs = str19;
    }

    public /* synthetic */ AdsTargSettings(Integer num, Integer num2, Integer num3, Integer num4, String str, String str2, Integer num5, String str3, String str4, Integer num6, String str5, String str6, String str7, String str8, BaseBoolInt baseBoolInt, String str9, String str10, String str11, String str12, Integer num7, Integer num8, String str13, AdsCriteriaSex adsCriteriaSex, String str14, String str15, String str16, BasePropertyExists basePropertyExists, Integer num9, Integer num10, String str17, String str18, String str19, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : num2, (i & 4) != 0 ? null : num3, (i & 8) != 0 ? null : num4, (i & 16) != 0 ? null : str, (i & 32) != 0 ? null : str2, (i & 64) != 0 ? null : num5, (i & 128) != 0 ? null : str3, (i & 256) != 0 ? null : str4, (i & 512) != 0 ? null : num6, (i & 1024) != 0 ? null : str5, (i & 2048) != 0 ? null : str6, (i & 4096) != 0 ? null : str7, (i & 8192) != 0 ? null : str8, (i & 16384) != 0 ? null : baseBoolInt, (i & 32768) != 0 ? null : str9, (i & 65536) != 0 ? null : str10, (i & 131072) != 0 ? null : str11, (i & 262144) != 0 ? null : str12, (i & 524288) != 0 ? null : num7, (i & 1048576) != 0 ? null : num8, (i & 2097152) != 0 ? null : str13, (i & 4194304) != 0 ? null : adsCriteriaSex, (i & 8388608) != 0 ? null : str14, (i & 16777216) != 0 ? null : str15, (i & 33554432) != 0 ? null : str16, (i & 67108864) != 0 ? null : basePropertyExists, (i & 134217728) != 0 ? null : num9, (i & DriveFile.MODE_READ_ONLY) != 0 ? null : num10, (i & DriveFile.MODE_WRITE_ONLY) != 0 ? null : str17, (i & 1073741824) != 0 ? null : str18, (i & Integer.MIN_VALUE) != 0 ? null : str19);
    }

    public final Integer getId() {
        return this.id;
    }

    public final Integer getCampaignId() {
        return this.campaignId;
    }

    public final Integer getAgeFrom() {
        return this.ageFrom;
    }

    public final Integer getAgeTo() {
        return this.ageTo;
    }

    public final String getApps() {
        return this.apps;
    }

    public final String getAppsNot() {
        return this.appsNot;
    }

    public final Integer getBirthday() {
        return this.birthday;
    }

    public final String getCities() {
        return this.cities;
    }

    public final String getCitiesNot() {
        return this.citiesNot;
    }

    public final Integer getCountry() {
        return this.country;
    }

    public final String getDistricts() {
        return this.districts;
    }

    public final String getGroups() {
        return this.groups;
    }

    public final String getInterestCategories() {
        return this.interestCategories;
    }

    public final String getInterests() {
        return this.interests;
    }

    public final BaseBoolInt getPaying() {
        return this.paying;
    }

    public final String getPositions() {
        return this.positions;
    }

    public final String getReligions() {
        return this.religions;
    }

    public final String getRetargetingGroups() {
        return this.retargetingGroups;
    }

    public final String getRetargetingGroupsNot() {
        return this.retargetingGroupsNot;
    }

    public final Integer getSchoolFrom() {
        return this.schoolFrom;
    }

    public final Integer getSchoolTo() {
        return this.schoolTo;
    }

    public final String getSchools() {
        return this.schools;
    }

    public final AdsCriteriaSex getSex() {
        return this.sex;
    }

    public final String getStations() {
        return this.stations;
    }

    public final String getStatuses() {
        return this.statuses;
    }

    public final String getStreets() {
        return this.streets;
    }

    public final BasePropertyExists getTravellers() {
        return this.travellers;
    }

    public final Integer getUniFrom() {
        return this.uniFrom;
    }

    public final Integer getUniTo() {
        return this.uniTo;
    }

    public final String getUserBrowsers() {
        return this.userBrowsers;
    }

    public final String getUserDevices() {
        return this.userDevices;
    }

    public final String getUserOs() {
        return this.userOs;
    }
}
