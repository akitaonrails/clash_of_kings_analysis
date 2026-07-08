package com.vk.sdk.api.utils.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: UtilsLastShortenedLink.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\"\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0003\n\u0002\u0010\b\n\u0002\b\u0015\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001BM\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010\nJ\u000b\u0010\u0014\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0015\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0016\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0010\u0010\u0017\u001a\u0004\u0018\u00010\u0007HÆ\u0003¢\u0006\u0002\u0010\u0010J\u000b\u0010\u0018\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0010\u0010\u0019\u001a\u0004\u0018\u00010\u0007HÆ\u0003¢\u0006\u0002\u0010\u0010JV\u0010\u001a\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0007HÆ\u0001¢\u0006\u0002\u0010\u001bJ\u0013\u0010\u001c\u001a\u00020\u001d2\b\u0010\u001e\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001f\u001a\u00020\u0007HÖ\u0001J\t\u0010 \u001a\u00020\u0003HÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\fR\u0018\u0010\u0005\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\fR\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0011\u001a\u0004\b\u000f\u0010\u0010R\u0018\u0010\b\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\fR\u001a\u0010\t\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0011\u001a\u0004\b\u0013\u0010\u0010¨\u0006!"}, d2 = {"Lcom/vk/sdk/api/utils/dto/UtilsLastShortenedLink;", "", "accessKey", "", "key", "shortUrl", "timestamp", "", "url", "views", "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;)V", "getAccessKey", "()Ljava/lang/String;", "getKey", "getShortUrl", "getTimestamp", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getUrl", "getViews", "component1", "component2", "component3", "component4", "component5", "component6", "copy", "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;)Lcom/vk/sdk/api/utils/dto/UtilsLastShortenedLink;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class UtilsLastShortenedLink {

    @SerializedName("access_key")
    private final String accessKey;

    @SerializedName("key")
    private final String key;

    @SerializedName("short_url")
    private final String shortUrl;

    @SerializedName("timestamp")
    private final Integer timestamp;

    @SerializedName("url")
    private final String url;

    @SerializedName("views")
    private final Integer views;

    public UtilsLastShortenedLink() {
        this(null, null, null, null, null, null, 63, null);
    }

    public static /* synthetic */ UtilsLastShortenedLink copy$default(UtilsLastShortenedLink utilsLastShortenedLink, String str, String str2, String str3, Integer num, String str4, Integer num2, int i, Object obj) {
        if ((i & 1) != 0) {
            str = utilsLastShortenedLink.accessKey;
        }
        if ((i & 2) != 0) {
            str2 = utilsLastShortenedLink.key;
        }
        String str5 = str2;
        if ((i & 4) != 0) {
            str3 = utilsLastShortenedLink.shortUrl;
        }
        String str6 = str3;
        if ((i & 8) != 0) {
            num = utilsLastShortenedLink.timestamp;
        }
        Integer num3 = num;
        if ((i & 16) != 0) {
            str4 = utilsLastShortenedLink.url;
        }
        String str7 = str4;
        if ((i & 32) != 0) {
            num2 = utilsLastShortenedLink.views;
        }
        return utilsLastShortenedLink.copy(str, str5, str6, num3, str7, num2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getAccessKey() {
        return this.accessKey;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getKey() {
        return this.key;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getShortUrl() {
        return this.shortUrl;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getTimestamp() {
        return this.timestamp;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getUrl() {
        return this.url;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Integer getViews() {
        return this.views;
    }

    public final UtilsLastShortenedLink copy(String accessKey, String key, String shortUrl, Integer timestamp, String url, Integer views) {
        return new UtilsLastShortenedLink(accessKey, key, shortUrl, timestamp, url, views);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof UtilsLastShortenedLink)) {
            return false;
        }
        UtilsLastShortenedLink utilsLastShortenedLink = (UtilsLastShortenedLink) other;
        return Intrinsics.areEqual(this.accessKey, utilsLastShortenedLink.accessKey) && Intrinsics.areEqual(this.key, utilsLastShortenedLink.key) && Intrinsics.areEqual(this.shortUrl, utilsLastShortenedLink.shortUrl) && Intrinsics.areEqual(this.timestamp, utilsLastShortenedLink.timestamp) && Intrinsics.areEqual(this.url, utilsLastShortenedLink.url) && Intrinsics.areEqual(this.views, utilsLastShortenedLink.views);
    }

    public int hashCode() {
        String str = this.accessKey;
        int iHashCode = (str == null ? 0 : str.hashCode()) * 31;
        String str2 = this.key;
        int iHashCode2 = (iHashCode + (str2 == null ? 0 : str2.hashCode())) * 31;
        String str3 = this.shortUrl;
        int iHashCode3 = (iHashCode2 + (str3 == null ? 0 : str3.hashCode())) * 31;
        Integer num = this.timestamp;
        int iHashCode4 = (iHashCode3 + (num == null ? 0 : num.hashCode())) * 31;
        String str4 = this.url;
        int iHashCode5 = (iHashCode4 + (str4 == null ? 0 : str4.hashCode())) * 31;
        Integer num2 = this.views;
        return iHashCode5 + (num2 != null ? num2.hashCode() : 0);
    }

    public String toString() {
        return "UtilsLastShortenedLink(accessKey=" + this.accessKey + ", key=" + this.key + ", shortUrl=" + this.shortUrl + ", timestamp=" + this.timestamp + ", url=" + this.url + ", views=" + this.views + ')';
    }

    public UtilsLastShortenedLink(String str, String str2, String str3, Integer num, String str4, Integer num2) {
        this.accessKey = str;
        this.key = str2;
        this.shortUrl = str3;
        this.timestamp = num;
        this.url = str4;
        this.views = num2;
    }

    public /* synthetic */ UtilsLastShortenedLink(String str, String str2, String str3, Integer num, String str4, Integer num2, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : str, (i & 2) != 0 ? null : str2, (i & 4) != 0 ? null : str3, (i & 8) != 0 ? null : num, (i & 16) != 0 ? null : str4, (i & 32) != 0 ? null : num2);
    }

    public final String getAccessKey() {
        return this.accessKey;
    }

    public final String getKey() {
        return this.key;
    }

    public final String getShortUrl() {
        return this.shortUrl;
    }

    public final Integer getTimestamp() {
        return this.timestamp;
    }

    public final String getUrl() {
        return this.url;
    }

    public final Integer getViews() {
        return this.views;
    }
}
