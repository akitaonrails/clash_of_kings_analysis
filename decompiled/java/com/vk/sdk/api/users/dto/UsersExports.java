package com.vk.sdk.api.users.dto;

import com.facebook.AccessToken;
import com.google.gson.annotations.SerializedName;
import com.twitter.sdk.android.BuildConfig;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: UsersExports.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u000e\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B)\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u0006J\u0010\u0010\f\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\bJ\u0010\u0010\r\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\bJ\u0010\u0010\u000e\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\bJ2\u0010\u000f\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010\u0010J\u0013\u0010\u0011\u001a\u00020\u00122\b\u0010\u0013\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0014\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0015\u001a\u00020\u0016HÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\t\u001a\u0004\b\u0007\u0010\bR\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\t\u001a\u0004\b\n\u0010\bR\u001a\u0010\u0005\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\t\u001a\u0004\b\u000b\u0010\b¨\u0006\u0017"}, d2 = {"Lcom/vk/sdk/api/users/dto/UsersExports;", "", AccessToken.DEFAULT_GRAPH_DOMAIN, "", "livejournal", BuildConfig.ARTIFACT_ID, "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)V", "getFacebook", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getLivejournal", "getTwitter", "component1", "component2", "component3", "copy", "(Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/sdk/api/users/dto/UsersExports;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class UsersExports {

    @SerializedName(AccessToken.DEFAULT_GRAPH_DOMAIN)
    private final Integer facebook;

    @SerializedName("livejournal")
    private final Integer livejournal;

    @SerializedName(BuildConfig.ARTIFACT_ID)
    private final Integer twitter;

    public UsersExports() {
        this(null, null, null, 7, null);
    }

    public static /* synthetic */ UsersExports copy$default(UsersExports usersExports, Integer num, Integer num2, Integer num3, int i, Object obj) {
        if ((i & 1) != 0) {
            num = usersExports.facebook;
        }
        if ((i & 2) != 0) {
            num2 = usersExports.livejournal;
        }
        if ((i & 4) != 0) {
            num3 = usersExports.twitter;
        }
        return usersExports.copy(num, num2, num3);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getFacebook() {
        return this.facebook;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getLivejournal() {
        return this.livejournal;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getTwitter() {
        return this.twitter;
    }

    public final UsersExports copy(Integer facebook, Integer livejournal, Integer twitter) {
        return new UsersExports(facebook, livejournal, twitter);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof UsersExports)) {
            return false;
        }
        UsersExports usersExports = (UsersExports) other;
        return Intrinsics.areEqual(this.facebook, usersExports.facebook) && Intrinsics.areEqual(this.livejournal, usersExports.livejournal) && Intrinsics.areEqual(this.twitter, usersExports.twitter);
    }

    public int hashCode() {
        Integer num = this.facebook;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        Integer num2 = this.livejournal;
        int iHashCode2 = (iHashCode + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.twitter;
        return iHashCode2 + (num3 != null ? num3.hashCode() : 0);
    }

    public String toString() {
        return "UsersExports(facebook=" + this.facebook + ", livejournal=" + this.livejournal + ", twitter=" + this.twitter + ')';
    }

    public UsersExports(Integer num, Integer num2, Integer num3) {
        this.facebook = num;
        this.livejournal = num2;
        this.twitter = num3;
    }

    public /* synthetic */ UsersExports(Integer num, Integer num2, Integer num3, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : num2, (i & 4) != 0 ? null : num3);
    }

    public final Integer getFacebook() {
        return this.facebook;
    }

    public final Integer getLivejournal() {
        return this.livejournal;
    }

    public final Integer getTwitter() {
        return this.twitter;
    }
}
