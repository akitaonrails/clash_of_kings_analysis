package com.vk.sdk.api.messages.dto;

import com.facebook.appevents.internal.ViewHierarchyConstants;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesChat.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00006\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010 \n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u000b\n\u0002\b&\b\u0086\b\u0018\u00002\u00020\u0001B\u008b\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0006\u0012\f\u0010\u0007\u001a\b\u0012\u0004\u0012\u00020\u00030\b\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\n\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\n\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0010\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0013¢\u0006\u0002\u0010\u0014J\t\u0010'\u001a\u00020\u0003HÆ\u0003J\u000b\u0010(\u001a\u0004\u0018\u00010\u0010HÆ\u0003J\u000b\u0010)\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u0010\u0010*\u001a\u0004\u0018\u00010\u0013HÆ\u0003¢\u0006\u0002\u0010\u0018J\t\u0010+\u001a\u00020\u0003HÆ\u0003J\t\u0010,\u001a\u00020\u0006HÆ\u0003J\u000f\u0010-\u001a\b\u0012\u0004\u0012\u00020\u00030\bHÆ\u0003J\u000b\u0010.\u001a\u0004\u0018\u00010\nHÆ\u0003J\u000b\u0010/\u001a\u0004\u0018\u00010\nHÆ\u0003J\u000b\u00100\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u000b\u00101\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u000b\u00102\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u009c\u0001\u00103\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00062\u000e\b\u0002\u0010\u0007\u001a\b\u0012\u0004\u0012\u00020\u00030\b2\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\n2\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\n2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00102\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\u0013HÆ\u0001¢\u0006\u0002\u00104J\u0013\u00105\u001a\u00020\u00132\b\u00106\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u00107\u001a\u00020\u0003HÖ\u0001J\t\u00108\u001a\u00020\u0006HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0015\u0010\u0016R\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0017\u0010\u0016R\u001a\u0010\u0012\u001a\u0004\u0018\u00010\u00138\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0019\u001a\u0004\b\u0012\u0010\u0018R\u0018\u0010\t\u001a\u0004\u0018\u00010\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001a\u0010\u001bR\u0018\u0010\u000b\u001a\u0004\u0018\u00010\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001c\u0010\u001bR\u0018\u0010\f\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001d\u0010\u001eR\u0018\u0010\r\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001f\u0010\u001eR\u0018\u0010\u000e\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b \u0010\u001eR\u0018\u0010\u000f\u001a\u0004\u0018\u00010\u00108\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b!\u0010\"R\u0018\u0010\u0011\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b#\u0010\u001eR\u0016\u0010\u0005\u001a\u00020\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b$\u0010\u001eR\u001c\u0010\u0007\u001a\b\u0012\u0004\u0012\u00020\u00030\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b%\u0010&¨\u00069"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesChat;", "", "adminId", "", "id", "type", "", "users", "", "kicked", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", ViewHierarchyConstants.DIMENSION_LEFT_KEY, "photo100", "photo200", "photo50", "pushSettings", "Lcom/vk/sdk/api/messages/dto/MessagesChatPushSettings;", "title", "isDefaultPhoto", "", "(IILjava/lang/String;Ljava/util/List;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/messages/dto/MessagesChatPushSettings;Ljava/lang/String;Ljava/lang/Boolean;)V", "getAdminId", "()I", "getId", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getKicked", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getLeft", "getPhoto100", "()Ljava/lang/String;", "getPhoto200", "getPhoto50", "getPushSettings", "()Lcom/vk/sdk/api/messages/dto/MessagesChatPushSettings;", "getTitle", "getType", "getUsers", "()Ljava/util/List;", "component1", "component10", "component11", "component12", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(IILjava/lang/String;Ljava/util/List;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/messages/dto/MessagesChatPushSettings;Ljava/lang/String;Ljava/lang/Boolean;)Lcom/vk/sdk/api/messages/dto/MessagesChat;", "equals", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesChat {

    @SerializedName("admin_id")
    private final int adminId;

    @SerializedName("id")
    private final int id;

    @SerializedName("is_default_photo")
    private final Boolean isDefaultPhoto;

    @SerializedName("kicked")
    private final BaseBoolInt kicked;

    @SerializedName(ViewHierarchyConstants.DIMENSION_LEFT_KEY)
    private final BaseBoolInt left;

    @SerializedName("photo_100")
    private final String photo100;

    @SerializedName("photo_200")
    private final String photo200;

    @SerializedName("photo_50")
    private final String photo50;

    @SerializedName("push_settings")
    private final MessagesChatPushSettings pushSettings;

    @SerializedName("title")
    private final String title;

    @SerializedName("type")
    private final String type;

    @SerializedName("users")
    private final List<Integer> users;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getAdminId() {
        return this.adminId;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final MessagesChatPushSettings getPushSettings() {
        return this.pushSettings;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final Boolean getIsDefaultPhoto() {
        return this.isDefaultPhoto;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getType() {
        return this.type;
    }

    public final List<Integer> component4() {
        return this.users;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final BaseBoolInt getKicked() {
        return this.kicked;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final BaseBoolInt getLeft() {
        return this.left;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final String getPhoto100() {
        return this.photo100;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final String getPhoto200() {
        return this.photo200;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final String getPhoto50() {
        return this.photo50;
    }

    public final MessagesChat copy(int adminId, int id, String type, List<Integer> users, BaseBoolInt kicked, BaseBoolInt left, String photo100, String photo200, String photo50, MessagesChatPushSettings pushSettings, String title, Boolean isDefaultPhoto) {
        Intrinsics.checkNotNullParameter(type, "type");
        Intrinsics.checkNotNullParameter(users, "users");
        return new MessagesChat(adminId, id, type, users, kicked, left, photo100, photo200, photo50, pushSettings, title, isDefaultPhoto);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesChat)) {
            return false;
        }
        MessagesChat messagesChat = (MessagesChat) other;
        return this.adminId == messagesChat.adminId && this.id == messagesChat.id && Intrinsics.areEqual(this.type, messagesChat.type) && Intrinsics.areEqual(this.users, messagesChat.users) && this.kicked == messagesChat.kicked && this.left == messagesChat.left && Intrinsics.areEqual(this.photo100, messagesChat.photo100) && Intrinsics.areEqual(this.photo200, messagesChat.photo200) && Intrinsics.areEqual(this.photo50, messagesChat.photo50) && Intrinsics.areEqual(this.pushSettings, messagesChat.pushSettings) && Intrinsics.areEqual(this.title, messagesChat.title) && Intrinsics.areEqual(this.isDefaultPhoto, messagesChat.isDefaultPhoto);
    }

    public int hashCode() {
        int iHashCode = ((((((this.adminId * 31) + this.id) * 31) + this.type.hashCode()) * 31) + this.users.hashCode()) * 31;
        BaseBoolInt baseBoolInt = this.kicked;
        int iHashCode2 = (iHashCode + (baseBoolInt == null ? 0 : baseBoolInt.hashCode())) * 31;
        BaseBoolInt baseBoolInt2 = this.left;
        int iHashCode3 = (iHashCode2 + (baseBoolInt2 == null ? 0 : baseBoolInt2.hashCode())) * 31;
        String str = this.photo100;
        int iHashCode4 = (iHashCode3 + (str == null ? 0 : str.hashCode())) * 31;
        String str2 = this.photo200;
        int iHashCode5 = (iHashCode4 + (str2 == null ? 0 : str2.hashCode())) * 31;
        String str3 = this.photo50;
        int iHashCode6 = (iHashCode5 + (str3 == null ? 0 : str3.hashCode())) * 31;
        MessagesChatPushSettings messagesChatPushSettings = this.pushSettings;
        int iHashCode7 = (iHashCode6 + (messagesChatPushSettings == null ? 0 : messagesChatPushSettings.hashCode())) * 31;
        String str4 = this.title;
        int iHashCode8 = (iHashCode7 + (str4 == null ? 0 : str4.hashCode())) * 31;
        Boolean bool = this.isDefaultPhoto;
        return iHashCode8 + (bool != null ? bool.hashCode() : 0);
    }

    public String toString() {
        return "MessagesChat(adminId=" + this.adminId + ", id=" + this.id + ", type=" + this.type + ", users=" + this.users + ", kicked=" + this.kicked + ", left=" + this.left + ", photo100=" + this.photo100 + ", photo200=" + this.photo200 + ", photo50=" + this.photo50 + ", pushSettings=" + this.pushSettings + ", title=" + this.title + ", isDefaultPhoto=" + this.isDefaultPhoto + ')';
    }

    public MessagesChat(int i, int i2, String type, List<Integer> users, BaseBoolInt baseBoolInt, BaseBoolInt baseBoolInt2, String str, String str2, String str3, MessagesChatPushSettings messagesChatPushSettings, String str4, Boolean bool) {
        Intrinsics.checkNotNullParameter(type, "type");
        Intrinsics.checkNotNullParameter(users, "users");
        this.adminId = i;
        this.id = i2;
        this.type = type;
        this.users = users;
        this.kicked = baseBoolInt;
        this.left = baseBoolInt2;
        this.photo100 = str;
        this.photo200 = str2;
        this.photo50 = str3;
        this.pushSettings = messagesChatPushSettings;
        this.title = str4;
        this.isDefaultPhoto = bool;
    }

    public /* synthetic */ MessagesChat(int i, int i2, String str, List list, BaseBoolInt baseBoolInt, BaseBoolInt baseBoolInt2, String str2, String str3, String str4, MessagesChatPushSettings messagesChatPushSettings, String str5, Boolean bool, int i3, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, i2, str, list, (i3 & 16) != 0 ? null : baseBoolInt, (i3 & 32) != 0 ? null : baseBoolInt2, (i3 & 64) != 0 ? null : str2, (i3 & 128) != 0 ? null : str3, (i3 & 256) != 0 ? null : str4, (i3 & 512) != 0 ? null : messagesChatPushSettings, (i3 & 1024) != 0 ? null : str5, (i3 & 2048) != 0 ? null : bool);
    }

    public final int getAdminId() {
        return this.adminId;
    }

    public final int getId() {
        return this.id;
    }

    public final String getType() {
        return this.type;
    }

    public final List<Integer> getUsers() {
        return this.users;
    }

    public final BaseBoolInt getKicked() {
        return this.kicked;
    }

    public final BaseBoolInt getLeft() {
        return this.left;
    }

    public final String getPhoto100() {
        return this.photo100;
    }

    public final String getPhoto200() {
        return this.photo200;
    }

    public final String getPhoto50() {
        return this.photo50;
    }

    public final MessagesChatPushSettings getPushSettings() {
        return this.pushSettings;
    }

    public final String getTitle() {
        return this.title;
    }

    public final Boolean isDefaultPhoto() {
        return this.isDefaultPhoto;
    }
}
