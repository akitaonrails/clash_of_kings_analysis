package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesChatSettingsPhoto.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\"\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0003\n\u0002\u0010\u000b\n\u0002\b\u0010\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B5\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010\bJ\u000b\u0010\u000f\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0010\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0011\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0010\u0010\u0012\u001a\u0004\u0018\u00010\u0007HÆ\u0003¢\u0006\u0002\u0010\tJ>\u0010\u0013\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007HÆ\u0001¢\u0006\u0002\u0010\u0014J\u0013\u0010\u0015\u001a\u00020\u00072\b\u0010\u0016\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0017\u001a\u00020\u0018HÖ\u0001J\t\u0010\u0019\u001a\u00020\u0003HÖ\u0001R\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\n\u001a\u0004\b\u0006\u0010\tR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u0018\u0010\u0005\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\fR\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\f¨\u0006\u001a"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsPhoto;", "", "photo50", "", "photo100", "photo200", "isDefaultPhoto", "", "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;)V", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getPhoto100", "()Ljava/lang/String;", "getPhoto200", "getPhoto50", "component1", "component2", "component3", "component4", "copy", "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;)Lcom/vk/sdk/api/messages/dto/MessagesChatSettingsPhoto;", "equals", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesChatSettingsPhoto {

    @SerializedName("is_default_photo")
    private final Boolean isDefaultPhoto;

    @SerializedName("photo_100")
    private final String photo100;

    @SerializedName("photo_200")
    private final String photo200;

    @SerializedName("photo_50")
    private final String photo50;

    public MessagesChatSettingsPhoto() {
        this(null, null, null, null, 15, null);
    }

    public static /* synthetic */ MessagesChatSettingsPhoto copy$default(MessagesChatSettingsPhoto messagesChatSettingsPhoto, String str, String str2, String str3, Boolean bool, int i, Object obj) {
        if ((i & 1) != 0) {
            str = messagesChatSettingsPhoto.photo50;
        }
        if ((i & 2) != 0) {
            str2 = messagesChatSettingsPhoto.photo100;
        }
        if ((i & 4) != 0) {
            str3 = messagesChatSettingsPhoto.photo200;
        }
        if ((i & 8) != 0) {
            bool = messagesChatSettingsPhoto.isDefaultPhoto;
        }
        return messagesChatSettingsPhoto.copy(str, str2, str3, bool);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getPhoto50() {
        return this.photo50;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getPhoto100() {
        return this.photo100;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getPhoto200() {
        return this.photo200;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Boolean getIsDefaultPhoto() {
        return this.isDefaultPhoto;
    }

    public final MessagesChatSettingsPhoto copy(String photo50, String photo100, String photo200, Boolean isDefaultPhoto) {
        return new MessagesChatSettingsPhoto(photo50, photo100, photo200, isDefaultPhoto);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesChatSettingsPhoto)) {
            return false;
        }
        MessagesChatSettingsPhoto messagesChatSettingsPhoto = (MessagesChatSettingsPhoto) other;
        return Intrinsics.areEqual(this.photo50, messagesChatSettingsPhoto.photo50) && Intrinsics.areEqual(this.photo100, messagesChatSettingsPhoto.photo100) && Intrinsics.areEqual(this.photo200, messagesChatSettingsPhoto.photo200) && Intrinsics.areEqual(this.isDefaultPhoto, messagesChatSettingsPhoto.isDefaultPhoto);
    }

    public int hashCode() {
        String str = this.photo50;
        int iHashCode = (str == null ? 0 : str.hashCode()) * 31;
        String str2 = this.photo100;
        int iHashCode2 = (iHashCode + (str2 == null ? 0 : str2.hashCode())) * 31;
        String str3 = this.photo200;
        int iHashCode3 = (iHashCode2 + (str3 == null ? 0 : str3.hashCode())) * 31;
        Boolean bool = this.isDefaultPhoto;
        return iHashCode3 + (bool != null ? bool.hashCode() : 0);
    }

    public String toString() {
        return "MessagesChatSettingsPhoto(photo50=" + this.photo50 + ", photo100=" + this.photo100 + ", photo200=" + this.photo200 + ", isDefaultPhoto=" + this.isDefaultPhoto + ')';
    }

    public MessagesChatSettingsPhoto(String str, String str2, String str3, Boolean bool) {
        this.photo50 = str;
        this.photo100 = str2;
        this.photo200 = str3;
        this.isDefaultPhoto = bool;
    }

    public /* synthetic */ MessagesChatSettingsPhoto(String str, String str2, String str3, Boolean bool, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : str, (i & 2) != 0 ? null : str2, (i & 4) != 0 ? null : str3, (i & 8) != 0 ? null : bool);
    }

    public final String getPhoto50() {
        return this.photo50;
    }

    public final String getPhoto100() {
        return this.photo100;
    }

    public final String getPhoto200() {
        return this.photo200;
    }

    public final Boolean isDefaultPhoto() {
        return this.isDefaultPhoto;
    }
}
