package com.vk.sdk.api.messages.dto;

import com.facebook.appevents.internal.ViewHierarchyConstants;
import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesGraffiti.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0014\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B9\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0006\u0012\u0006\u0010\u0007\u001a\u00020\b\u0012\u0006\u0010\t\u001a\u00020\u0003\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\b¢\u0006\u0002\u0010\u000bJ\t\u0010\u0015\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0016\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0017\u001a\u00020\u0006HÆ\u0003J\t\u0010\u0018\u001a\u00020\bHÆ\u0003J\t\u0010\u0019\u001a\u00020\u0003HÆ\u0003J\u000b\u0010\u001a\u001a\u0004\u0018\u00010\bHÆ\u0003JG\u0010\u001b\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00062\b\b\u0002\u0010\u0007\u001a\u00020\b2\b\b\u0002\u0010\t\u001a\u00020\u00032\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\bHÆ\u0001J\u0013\u0010\u001c\u001a\u00020\u001d2\b\u0010\u001e\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001f\u001a\u00020\u0003HÖ\u0001J\t\u0010 \u001a\u00020\bHÖ\u0001R\u0018\u0010\n\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000fR\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u000fR\u0016\u0010\u0005\u001a\u00020\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u0012R\u0016\u0010\u0007\u001a\u00020\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\rR\u0016\u0010\t\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\u000f¨\u0006!"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesGraffiti;", "", ViewHierarchyConstants.DIMENSION_HEIGHT_KEY, "", "id", "ownerId", "Lcom/vk/dto/common/id/UserId;", "url", "", ViewHierarchyConstants.DIMENSION_WIDTH_KEY, "accessKey", "(IILcom/vk/dto/common/id/UserId;Ljava/lang/String;ILjava/lang/String;)V", "getAccessKey", "()Ljava/lang/String;", "getHeight", "()I", "getId", "getOwnerId", "()Lcom/vk/dto/common/id/UserId;", "getUrl", "getWidth", "component1", "component2", "component3", "component4", "component5", "component6", "copy", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesGraffiti {

    @SerializedName("access_key")
    private final String accessKey;

    @SerializedName(ViewHierarchyConstants.DIMENSION_HEIGHT_KEY)
    private final int height;

    @SerializedName("id")
    private final int id;

    @SerializedName("owner_id")
    private final UserId ownerId;

    @SerializedName("url")
    private final String url;

    @SerializedName(ViewHierarchyConstants.DIMENSION_WIDTH_KEY)
    private final int width;

    public static /* synthetic */ MessagesGraffiti copy$default(MessagesGraffiti messagesGraffiti, int i, int i2, UserId userId, String str, int i3, String str2, int i4, Object obj) {
        if ((i4 & 1) != 0) {
            i = messagesGraffiti.height;
        }
        if ((i4 & 2) != 0) {
            i2 = messagesGraffiti.id;
        }
        int i5 = i2;
        if ((i4 & 4) != 0) {
            userId = messagesGraffiti.ownerId;
        }
        UserId userId2 = userId;
        if ((i4 & 8) != 0) {
            str = messagesGraffiti.url;
        }
        String str3 = str;
        if ((i4 & 16) != 0) {
            i3 = messagesGraffiti.width;
        }
        int i6 = i3;
        if ((i4 & 32) != 0) {
            str2 = messagesGraffiti.accessKey;
        }
        return messagesGraffiti.copy(i, i5, userId2, str3, i6, str2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getHeight() {
        return this.height;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final UserId getOwnerId() {
        return this.ownerId;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getUrl() {
        return this.url;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final int getWidth() {
        return this.width;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final String getAccessKey() {
        return this.accessKey;
    }

    public final MessagesGraffiti copy(int height, int id, UserId ownerId, String url, int width, String accessKey) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        Intrinsics.checkNotNullParameter(url, "url");
        return new MessagesGraffiti(height, id, ownerId, url, width, accessKey);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesGraffiti)) {
            return false;
        }
        MessagesGraffiti messagesGraffiti = (MessagesGraffiti) other;
        return this.height == messagesGraffiti.height && this.id == messagesGraffiti.id && Intrinsics.areEqual(this.ownerId, messagesGraffiti.ownerId) && Intrinsics.areEqual(this.url, messagesGraffiti.url) && this.width == messagesGraffiti.width && Intrinsics.areEqual(this.accessKey, messagesGraffiti.accessKey);
    }

    public int hashCode() {
        int iHashCode = ((((((((this.height * 31) + this.id) * 31) + this.ownerId.hashCode()) * 31) + this.url.hashCode()) * 31) + this.width) * 31;
        String str = this.accessKey;
        return iHashCode + (str == null ? 0 : str.hashCode());
    }

    public String toString() {
        return "MessagesGraffiti(height=" + this.height + ", id=" + this.id + ", ownerId=" + this.ownerId + ", url=" + this.url + ", width=" + this.width + ", accessKey=" + this.accessKey + ')';
    }

    public MessagesGraffiti(int i, int i2, UserId ownerId, String url, int i3, String str) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        Intrinsics.checkNotNullParameter(url, "url");
        this.height = i;
        this.id = i2;
        this.ownerId = ownerId;
        this.url = url;
        this.width = i3;
        this.accessKey = str;
    }

    public /* synthetic */ MessagesGraffiti(int i, int i2, UserId userId, String str, int i3, String str2, int i4, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, i2, userId, str, i3, (i4 & 32) != 0 ? null : str2);
    }

    public final int getHeight() {
        return this.height;
    }

    public final int getId() {
        return this.id;
    }

    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final String getUrl() {
        return this.url;
    }

    public final int getWidth() {
        return this.width;
    }

    public final String getAccessKey() {
        return this.accessKey;
    }
}
