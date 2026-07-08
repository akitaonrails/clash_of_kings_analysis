package com.vk.sdk.api.groups.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: GroupsCallbackServer.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\b\u0012\n\u0002\u0010\u000b\n\u0002\b\u0005\b\u0086\b\u0018\u00002\u00020\u0001:\u0001!B5\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0003\u0012\u0006\u0010\u0007\u001a\u00020\u0005\u0012\u0006\u0010\b\u001a\u00020\u0005\u0012\u0006\u0010\t\u001a\u00020\n¢\u0006\u0002\u0010\u000bJ\t\u0010\u0015\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0016\u001a\u00020\u0005HÆ\u0003J\t\u0010\u0017\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0018\u001a\u00020\u0005HÆ\u0003J\t\u0010\u0019\u001a\u00020\u0005HÆ\u0003J\t\u0010\u001a\u001a\u00020\nHÆ\u0003JE\u0010\u001b\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00032\b\b\u0002\u0010\u0007\u001a\u00020\u00052\b\b\u0002\u0010\b\u001a\u00020\u00052\b\b\u0002\u0010\t\u001a\u00020\nHÆ\u0001J\u0013\u0010\u001c\u001a\u00020\u001d2\b\u0010\u001e\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001f\u001a\u00020\u0003HÖ\u0001J\t\u0010 \u001a\u00020\u0005HÖ\u0001R\u0016\u0010\u0006\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\rR\u0016\u0010\b\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010R\u0016\u0010\t\u001a\u00020\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u0012R\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\u0010R\u0016\u0010\u0007\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\u0010¨\u0006\""}, d2 = {"Lcom/vk/sdk/api/groups/dto/GroupsCallbackServer;", "", "id", "", "title", "", "creatorId", "url", "secretKey", "status", "Lcom/vk/sdk/api/groups/dto/GroupsCallbackServer$Status;", "(ILjava/lang/String;ILjava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/groups/dto/GroupsCallbackServer$Status;)V", "getCreatorId", "()I", "getId", "getSecretKey", "()Ljava/lang/String;", "getStatus", "()Lcom/vk/sdk/api/groups/dto/GroupsCallbackServer$Status;", "getTitle", "getUrl", "component1", "component2", "component3", "component4", "component5", "component6", "copy", "equals", "", "other", "hashCode", "toString", "Status", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class GroupsCallbackServer {

    @SerializedName("creator_id")
    private final int creatorId;

    @SerializedName("id")
    private final int id;

    @SerializedName("secret_key")
    private final String secretKey;

    @SerializedName("status")
    private final Status status;

    @SerializedName("title")
    private final String title;

    @SerializedName("url")
    private final String url;

    public static /* synthetic */ GroupsCallbackServer copy$default(GroupsCallbackServer groupsCallbackServer, int i, String str, int i2, String str2, String str3, Status status, int i3, Object obj) {
        if ((i3 & 1) != 0) {
            i = groupsCallbackServer.id;
        }
        if ((i3 & 2) != 0) {
            str = groupsCallbackServer.title;
        }
        String str4 = str;
        if ((i3 & 4) != 0) {
            i2 = groupsCallbackServer.creatorId;
        }
        int i4 = i2;
        if ((i3 & 8) != 0) {
            str2 = groupsCallbackServer.url;
        }
        String str5 = str2;
        if ((i3 & 16) != 0) {
            str3 = groupsCallbackServer.secretKey;
        }
        String str6 = str3;
        if ((i3 & 32) != 0) {
            status = groupsCallbackServer.status;
        }
        return groupsCallbackServer.copy(i, str4, i4, str5, str6, status);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final int getCreatorId() {
        return this.creatorId;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getUrl() {
        return this.url;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getSecretKey() {
        return this.secretKey;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final Status getStatus() {
        return this.status;
    }

    public final GroupsCallbackServer copy(int id, String title, int creatorId, String url, String secretKey, Status status) {
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(url, "url");
        Intrinsics.checkNotNullParameter(secretKey, "secretKey");
        Intrinsics.checkNotNullParameter(status, "status");
        return new GroupsCallbackServer(id, title, creatorId, url, secretKey, status);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof GroupsCallbackServer)) {
            return false;
        }
        GroupsCallbackServer groupsCallbackServer = (GroupsCallbackServer) other;
        return this.id == groupsCallbackServer.id && Intrinsics.areEqual(this.title, groupsCallbackServer.title) && this.creatorId == groupsCallbackServer.creatorId && Intrinsics.areEqual(this.url, groupsCallbackServer.url) && Intrinsics.areEqual(this.secretKey, groupsCallbackServer.secretKey) && this.status == groupsCallbackServer.status;
    }

    public int hashCode() {
        return (((((((((this.id * 31) + this.title.hashCode()) * 31) + this.creatorId) * 31) + this.url.hashCode()) * 31) + this.secretKey.hashCode()) * 31) + this.status.hashCode();
    }

    public String toString() {
        return "GroupsCallbackServer(id=" + this.id + ", title=" + this.title + ", creatorId=" + this.creatorId + ", url=" + this.url + ", secretKey=" + this.secretKey + ", status=" + this.status + ')';
    }

    public GroupsCallbackServer(int i, String title, int i2, String url, String secretKey, Status status) {
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(url, "url");
        Intrinsics.checkNotNullParameter(secretKey, "secretKey");
        Intrinsics.checkNotNullParameter(status, "status");
        this.id = i;
        this.title = title;
        this.creatorId = i2;
        this.url = url;
        this.secretKey = secretKey;
        this.status = status;
    }

    public final int getId() {
        return this.id;
    }

    public final String getTitle() {
        return this.title;
    }

    public final int getCreatorId() {
        return this.creatorId;
    }

    public final String getUrl() {
        return this.url;
    }

    public final String getSecretKey() {
        return this.secretKey;
    }

    public final Status getStatus() {
        return this.status;
    }

    /* JADX INFO: compiled from: GroupsCallbackServer.kt */
    @Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\u000e\n\u0002\b\b\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007j\u0002\b\bj\u0002\b\tj\u0002\b\n¨\u0006\u000b"}, d2 = {"Lcom/vk/sdk/api/groups/dto/GroupsCallbackServer$Status;", "", "value", "", "(Ljava/lang/String;ILjava/lang/String;)V", "getValue", "()Ljava/lang/String;", "UNCONFIGURED", "FAILED", "WAIT", "OK", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public enum Status {
        UNCONFIGURED("unconfigured"),
        FAILED("failed"),
        WAIT("wait"),
        OK("ok");

        private final String value;

        Status(String str) {
            this.value = str;
        }

        public final String getValue() {
            return this.value;
        }
    }
}
