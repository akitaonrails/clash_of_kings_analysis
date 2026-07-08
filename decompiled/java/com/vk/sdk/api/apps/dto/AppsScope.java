package com.vk.sdk.api.apps.dto;

import com.amazon.identity.auth.map.device.token.MAPCookie;
import com.facebook.internal.NativeProtocol;
import com.facebook.share.internal.ShareConstants;
import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AppsScope.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0003\b\u0086\b\u0018\u00002\u00020\u0001:\u0001\u0014B\u0019\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0006J\t\u0010\u000b\u001a\u00020\u0003HÆ\u0003J\u000b\u0010\f\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u001f\u0010\r\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005HÆ\u0001J\u0013\u0010\u000e\u001a\u00020\u000f2\b\u0010\u0010\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0011\u001a\u00020\u0012HÖ\u0001J\t\u0010\u0013\u001a\u00020\u0005HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0007\u0010\bR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\n¨\u0006\u0015"}, d2 = {"Lcom/vk/sdk/api/apps/dto/AppsScope;", "", "name", "Lcom/vk/sdk/api/apps/dto/AppsScope$Name;", "title", "", "(Lcom/vk/sdk/api/apps/dto/AppsScope$Name;Ljava/lang/String;)V", "getName", "()Lcom/vk/sdk/api/apps/dto/AppsScope$Name;", "getTitle", "()Ljava/lang/String;", "component1", "component2", "copy", "equals", "", "other", "hashCode", "", "toString", MAPCookie.KEY_NAME, "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AppsScope {

    @SerializedName("name")
    private final Name name;

    @SerializedName("title")
    private final String title;

    public static /* synthetic */ AppsScope copy$default(AppsScope appsScope, Name name, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            name = appsScope.name;
        }
        if ((i & 2) != 0) {
            str = appsScope.title;
        }
        return appsScope.copy(name, str);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Name getName() {
        return this.name;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    public final AppsScope copy(Name name, String title) {
        Intrinsics.checkNotNullParameter(name, "name");
        return new AppsScope(name, title);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AppsScope)) {
            return false;
        }
        AppsScope appsScope = (AppsScope) other;
        return this.name == appsScope.name && Intrinsics.areEqual(this.title, appsScope.title);
    }

    public int hashCode() {
        int iHashCode = this.name.hashCode() * 31;
        String str = this.title;
        return iHashCode + (str == null ? 0 : str.hashCode());
    }

    public String toString() {
        return "AppsScope(name=" + this.name + ", title=" + this.title + ')';
    }

    public AppsScope(Name name, String str) {
        Intrinsics.checkNotNullParameter(name, "name");
        this.name = name;
        this.title = str;
    }

    public /* synthetic */ AppsScope(Name name, String str, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(name, (i & 2) != 0 ? null : str);
    }

    public final Name getName() {
        return this.name;
    }

    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: compiled from: AppsScope.kt */
    @Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u000f\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007j\u0002\b\bj\u0002\b\tj\u0002\b\nj\u0002\b\u000bj\u0002\b\fj\u0002\b\rj\u0002\b\u000ej\u0002\b\u000fj\u0002\b\u0010j\u0002\b\u0011¨\u0006\u0012"}, d2 = {"Lcom/vk/sdk/api/apps/dto/AppsScope$Name;", "", "value", "", "(Ljava/lang/String;ILjava/lang/String;)V", "getValue", "()Ljava/lang/String;", ShareConstants.PEOPLE_IDS, ShareConstants.PHOTOS, ShareConstants.VIDEO_URL, "PAGES", "STATUS", "NOTES", "WALL", "DOCS", "GROUPS", "STATS", "MARKET", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public enum Name {
        FRIENDS(NativeProtocol.AUDIENCE_FRIENDS),
        PHOTOS("photos"),
        VIDEO("video"),
        PAGES("pages"),
        STATUS("status"),
        NOTES("notes"),
        WALL("wall"),
        DOCS("docs"),
        GROUPS("groups"),
        STATS("stats"),
        MARKET("market");

        private final String value;

        Name(String str) {
            this.value = str;
        }

        public final String getValue() {
            return this.value;
        }
    }
}
