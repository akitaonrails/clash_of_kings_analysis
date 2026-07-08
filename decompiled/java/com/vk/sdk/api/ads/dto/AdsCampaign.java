package com.vk.sdk.api.ads.dto;

import com.elex.timeline.view.fragment.TimelineFragment;
import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsCampaign.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00002\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0010\u000b\n\u0002\b/\b\u0086\b\u0018\u00002\u00020\u0001B\u0099\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0006\u0012\u0006\u0010\u0007\u001a\u00020\u0003\u0012\u0006\u0010\b\u001a\u00020\u0006\u0012\u0006\u0010\t\u001a\u00020\n\u0012\u0006\u0010\u000b\u001a\u00020\u0006\u0012\u0006\u0010\f\u001a\u00020\r\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0013\u0012\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u0006¢\u0006\u0002\u0010\u0016J\t\u0010-\u001a\u00020\u0003HÆ\u0003J\u0010\u0010.\u001a\u0004\u0018\u00010\u0006HÆ\u0003¢\u0006\u0002\u0010\u0018J\u0010\u0010/\u001a\u0004\u0018\u00010\u0006HÆ\u0003¢\u0006\u0002\u0010\u0018J\u0010\u00100\u001a\u0004\u0018\u00010\u0006HÆ\u0003¢\u0006\u0002\u0010\u0018J\u0010\u00101\u001a\u0004\u0018\u00010\u0013HÆ\u0003¢\u0006\u0002\u0010!J\u0010\u00102\u001a\u0004\u0018\u00010\u0006HÆ\u0003¢\u0006\u0002\u0010\u0018J\u0010\u00103\u001a\u0004\u0018\u00010\u0006HÆ\u0003¢\u0006\u0002\u0010\u0018J\t\u00104\u001a\u00020\u0003HÆ\u0003J\t\u00105\u001a\u00020\u0006HÆ\u0003J\t\u00106\u001a\u00020\u0003HÆ\u0003J\t\u00107\u001a\u00020\u0006HÆ\u0003J\t\u00108\u001a\u00020\nHÆ\u0003J\t\u00109\u001a\u00020\u0006HÆ\u0003J\t\u0010:\u001a\u00020\rHÆ\u0003J\u0010\u0010;\u001a\u0004\u0018\u00010\u0006HÆ\u0003¢\u0006\u0002\u0010\u0018J²\u0001\u0010<\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00062\b\b\u0002\u0010\u0007\u001a\u00020\u00032\b\b\u0002\u0010\b\u001a\u00020\u00062\b\b\u0002\u0010\t\u001a\u00020\n2\b\b\u0002\u0010\u000b\u001a\u00020\u00062\b\b\u0002\u0010\f\u001a\u00020\r2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u00132\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u0006HÆ\u0001¢\u0006\u0002\u0010=J\u0013\u0010>\u001a\u00020\u00132\b\u0010?\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010@\u001a\u00020\u0006HÖ\u0001J\t\u0010A\u001a\u00020\u0003HÖ\u0001R\u001a\u0010\u000e\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0019\u001a\u0004\b\u0017\u0010\u0018R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001a\u0010\u001bR\u001a\u0010\u000f\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0019\u001a\u0004\b\u001c\u0010\u0018R\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001d\u0010\u001bR\u001a\u0010\u0010\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0019\u001a\u0004\b\u001e\u0010\u0018R\u0016\u0010\u0005\u001a\u00020\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001f\u0010 R\u001a\u0010\u0012\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\"\u001a\u0004\b\u0012\u0010!R\u0016\u0010\u0007\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b#\u0010\u001bR\u0016\u0010\b\u001a\u00020\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b$\u0010 R\u0016\u0010\t\u001a\u00020\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b%\u0010&R\u0016\u0010\u000b\u001a\u00020\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b'\u0010 R\u0016\u0010\f\u001a\u00020\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b(\u0010)R\u001a\u0010\u0014\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0019\u001a\u0004\b*\u0010\u0018R\u001a\u0010\u0011\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0019\u001a\u0004\b+\u0010\u0018R\u001a\u0010\u0015\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0019\u001a\u0004\b,\u0010\u0018¨\u0006B"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsCampaign;", "", "allLimit", "", "dayLimit", "id", "", "name", "startTime", "status", "Lcom/vk/sdk/api/ads/dto/AdsCampaignStatus;", "stopTime", "type", "Lcom/vk/sdk/api/ads/dto/AdsCampaignType;", "adsCount", TimelineFragment.SORT_TYPE_LATEST, "goalType", "userGoalType", "isCboEnabled", "", "updateTime", "viewsLimit", "(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;ILcom/vk/sdk/api/ads/dto/AdsCampaignStatus;ILcom/vk/sdk/api/ads/dto/AdsCampaignType;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Integer;)V", "getAdsCount", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getAllLimit", "()Ljava/lang/String;", "getCreateTime", "getDayLimit", "getGoalType", "getId", "()I", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getName", "getStartTime", "getStatus", "()Lcom/vk/sdk/api/ads/dto/AdsCampaignStatus;", "getStopTime", "getType", "()Lcom/vk/sdk/api/ads/dto/AdsCampaignType;", "getUpdateTime", "getUserGoalType", "getViewsLimit", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;ILcom/vk/sdk/api/ads/dto/AdsCampaignStatus;ILcom/vk/sdk/api/ads/dto/AdsCampaignType;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/sdk/api/ads/dto/AdsCampaign;", "equals", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsCampaign {

    @SerializedName("ads_count")
    private final Integer adsCount;

    @SerializedName("all_limit")
    private final String allLimit;

    @SerializedName("create_time")
    private final Integer createTime;

    @SerializedName("day_limit")
    private final String dayLimit;

    @SerializedName("goal_type")
    private final Integer goalType;

    @SerializedName("id")
    private final int id;

    @SerializedName("is_cbo_enabled")
    private final Boolean isCboEnabled;

    @SerializedName("name")
    private final String name;

    @SerializedName("start_time")
    private final int startTime;

    @SerializedName("status")
    private final AdsCampaignStatus status;

    @SerializedName("stop_time")
    private final int stopTime;

    @SerializedName("type")
    private final AdsCampaignType type;

    @SerializedName("update_time")
    private final Integer updateTime;

    @SerializedName("user_goal_type")
    private final Integer userGoalType;

    @SerializedName("views_limit")
    private final Integer viewsLimit;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getAllLimit() {
        return this.allLimit;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final Integer getCreateTime() {
        return this.createTime;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final Integer getGoalType() {
        return this.goalType;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final Integer getUserGoalType() {
        return this.userGoalType;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final Boolean getIsCboEnabled() {
        return this.isCboEnabled;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final Integer getUpdateTime() {
        return this.updateTime;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final Integer getViewsLimit() {
        return this.viewsLimit;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getDayLimit() {
        return this.dayLimit;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getName() {
        return this.name;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final int getStartTime() {
        return this.startTime;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final AdsCampaignStatus getStatus() {
        return this.status;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final int getStopTime() {
        return this.stopTime;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final AdsCampaignType getType() {
        return this.type;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final Integer getAdsCount() {
        return this.adsCount;
    }

    public final AdsCampaign copy(String allLimit, String dayLimit, int id, String name, int startTime, AdsCampaignStatus status, int stopTime, AdsCampaignType type, Integer adsCount, Integer createTime, Integer goalType, Integer userGoalType, Boolean isCboEnabled, Integer updateTime, Integer viewsLimit) {
        Intrinsics.checkNotNullParameter(allLimit, "allLimit");
        Intrinsics.checkNotNullParameter(dayLimit, "dayLimit");
        Intrinsics.checkNotNullParameter(name, "name");
        Intrinsics.checkNotNullParameter(status, "status");
        Intrinsics.checkNotNullParameter(type, "type");
        return new AdsCampaign(allLimit, dayLimit, id, name, startTime, status, stopTime, type, adsCount, createTime, goalType, userGoalType, isCboEnabled, updateTime, viewsLimit);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AdsCampaign)) {
            return false;
        }
        AdsCampaign adsCampaign = (AdsCampaign) other;
        return Intrinsics.areEqual(this.allLimit, adsCampaign.allLimit) && Intrinsics.areEqual(this.dayLimit, adsCampaign.dayLimit) && this.id == adsCampaign.id && Intrinsics.areEqual(this.name, adsCampaign.name) && this.startTime == adsCampaign.startTime && this.status == adsCampaign.status && this.stopTime == adsCampaign.stopTime && this.type == adsCampaign.type && Intrinsics.areEqual(this.adsCount, adsCampaign.adsCount) && Intrinsics.areEqual(this.createTime, adsCampaign.createTime) && Intrinsics.areEqual(this.goalType, adsCampaign.goalType) && Intrinsics.areEqual(this.userGoalType, adsCampaign.userGoalType) && Intrinsics.areEqual(this.isCboEnabled, adsCampaign.isCboEnabled) && Intrinsics.areEqual(this.updateTime, adsCampaign.updateTime) && Intrinsics.areEqual(this.viewsLimit, adsCampaign.viewsLimit);
    }

    public int hashCode() {
        int iHashCode = ((((((((((((((this.allLimit.hashCode() * 31) + this.dayLimit.hashCode()) * 31) + this.id) * 31) + this.name.hashCode()) * 31) + this.startTime) * 31) + this.status.hashCode()) * 31) + this.stopTime) * 31) + this.type.hashCode()) * 31;
        Integer num = this.adsCount;
        int iHashCode2 = (iHashCode + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.createTime;
        int iHashCode3 = (iHashCode2 + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.goalType;
        int iHashCode4 = (iHashCode3 + (num3 == null ? 0 : num3.hashCode())) * 31;
        Integer num4 = this.userGoalType;
        int iHashCode5 = (iHashCode4 + (num4 == null ? 0 : num4.hashCode())) * 31;
        Boolean bool = this.isCboEnabled;
        int iHashCode6 = (iHashCode5 + (bool == null ? 0 : bool.hashCode())) * 31;
        Integer num5 = this.updateTime;
        int iHashCode7 = (iHashCode6 + (num5 == null ? 0 : num5.hashCode())) * 31;
        Integer num6 = this.viewsLimit;
        return iHashCode7 + (num6 != null ? num6.hashCode() : 0);
    }

    public String toString() {
        return "AdsCampaign(allLimit=" + this.allLimit + ", dayLimit=" + this.dayLimit + ", id=" + this.id + ", name=" + this.name + ", startTime=" + this.startTime + ", status=" + this.status + ", stopTime=" + this.stopTime + ", type=" + this.type + ", adsCount=" + this.adsCount + ", createTime=" + this.createTime + ", goalType=" + this.goalType + ", userGoalType=" + this.userGoalType + ", isCboEnabled=" + this.isCboEnabled + ", updateTime=" + this.updateTime + ", viewsLimit=" + this.viewsLimit + ')';
    }

    public AdsCampaign(String allLimit, String dayLimit, int i, String name, int i2, AdsCampaignStatus status, int i3, AdsCampaignType type, Integer num, Integer num2, Integer num3, Integer num4, Boolean bool, Integer num5, Integer num6) {
        Intrinsics.checkNotNullParameter(allLimit, "allLimit");
        Intrinsics.checkNotNullParameter(dayLimit, "dayLimit");
        Intrinsics.checkNotNullParameter(name, "name");
        Intrinsics.checkNotNullParameter(status, "status");
        Intrinsics.checkNotNullParameter(type, "type");
        this.allLimit = allLimit;
        this.dayLimit = dayLimit;
        this.id = i;
        this.name = name;
        this.startTime = i2;
        this.status = status;
        this.stopTime = i3;
        this.type = type;
        this.adsCount = num;
        this.createTime = num2;
        this.goalType = num3;
        this.userGoalType = num4;
        this.isCboEnabled = bool;
        this.updateTime = num5;
        this.viewsLimit = num6;
    }

    public /* synthetic */ AdsCampaign(String str, String str2, int i, String str3, int i2, AdsCampaignStatus adsCampaignStatus, int i3, AdsCampaignType adsCampaignType, Integer num, Integer num2, Integer num3, Integer num4, Boolean bool, Integer num5, Integer num6, int i4, DefaultConstructorMarker defaultConstructorMarker) {
        this(str, str2, i, str3, i2, adsCampaignStatus, i3, adsCampaignType, (i4 & 256) != 0 ? null : num, (i4 & 512) != 0 ? null : num2, (i4 & 1024) != 0 ? null : num3, (i4 & 2048) != 0 ? null : num4, (i4 & 4096) != 0 ? null : bool, (i4 & 8192) != 0 ? null : num5, (i4 & 16384) != 0 ? null : num6);
    }

    public final String getAllLimit() {
        return this.allLimit;
    }

    public final String getDayLimit() {
        return this.dayLimit;
    }

    public final int getId() {
        return this.id;
    }

    public final String getName() {
        return this.name;
    }

    public final int getStartTime() {
        return this.startTime;
    }

    public final AdsCampaignStatus getStatus() {
        return this.status;
    }

    public final int getStopTime() {
        return this.stopTime;
    }

    public final AdsCampaignType getType() {
        return this.type;
    }

    public final Integer getAdsCount() {
        return this.adsCount;
    }

    public final Integer getCreateTime() {
        return this.createTime;
    }

    public final Integer getGoalType() {
        return this.goalType;
    }

    public final Integer getUserGoalType() {
        return this.userGoalType;
    }

    public final Boolean isCboEnabled() {
        return this.isCboEnabled;
    }

    public final Integer getUpdateTime() {
        return this.updateTime;
    }

    public final Integer getViewsLimit() {
        return this.viewsLimit;
    }
}
