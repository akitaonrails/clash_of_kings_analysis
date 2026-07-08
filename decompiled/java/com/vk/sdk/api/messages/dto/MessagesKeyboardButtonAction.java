package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesKeyboardButtonAction.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000.\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0018\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001BU\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010\rJ\t\u0010\u001a\u001a\u00020\u0003HÆ\u0003J\u0010\u0010\u001b\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u000fJ\u000b\u0010\u001c\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u0010\u001d\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u0010\u001e\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u0010\u001f\u001a\u0004\u0018\u00010\u000bHÆ\u0003J\u000b\u0010 \u001a\u0004\u0018\u00010\u0007HÆ\u0003J`\u0010!\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u0007HÆ\u0001¢\u0006\u0002\u0010\"J\u0013\u0010#\u001a\u00020$2\b\u0010%\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010&\u001a\u00020\u0005HÖ\u0001J\t\u0010'\u001a\u00020\u0007HÖ\u0001R\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0010\u001a\u0004\b\u000e\u0010\u000fR\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u0012R\u0018\u0010\b\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\u0012R\u0018\u0010\t\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\u0012R\u0018\u0010\n\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0015\u0010\u0016R\u0018\u0010\f\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0017\u0010\u0012R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0018\u0010\u0019¨\u0006("}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesKeyboardButtonAction;", "", "type", "Lcom/vk/sdk/api/messages/dto/MessagesTemplateActionTypeNames;", "appId", "", "hash", "", "label", "link", "ownerId", "Lcom/vk/dto/common/id/UserId;", "payload", "(Lcom/vk/sdk/api/messages/dto/MessagesTemplateActionTypeNames;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lcom/vk/dto/common/id/UserId;Ljava/lang/String;)V", "getAppId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getHash", "()Ljava/lang/String;", "getLabel", "getLink", "getOwnerId", "()Lcom/vk/dto/common/id/UserId;", "getPayload", "getType", "()Lcom/vk/sdk/api/messages/dto/MessagesTemplateActionTypeNames;", "component1", "component2", "component3", "component4", "component5", "component6", "component7", "copy", "(Lcom/vk/sdk/api/messages/dto/MessagesTemplateActionTypeNames;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Lcom/vk/dto/common/id/UserId;Ljava/lang/String;)Lcom/vk/sdk/api/messages/dto/MessagesKeyboardButtonAction;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesKeyboardButtonAction {

    @SerializedName("app_id")
    private final Integer appId;

    @SerializedName("hash")
    private final String hash;

    @SerializedName("label")
    private final String label;

    @SerializedName("link")
    private final String link;

    @SerializedName("owner_id")
    private final UserId ownerId;

    @SerializedName("payload")
    private final String payload;

    @SerializedName("type")
    private final MessagesTemplateActionTypeNames type;

    public static /* synthetic */ MessagesKeyboardButtonAction copy$default(MessagesKeyboardButtonAction messagesKeyboardButtonAction, MessagesTemplateActionTypeNames messagesTemplateActionTypeNames, Integer num, String str, String str2, String str3, UserId userId, String str4, int i, Object obj) {
        if ((i & 1) != 0) {
            messagesTemplateActionTypeNames = messagesKeyboardButtonAction.type;
        }
        if ((i & 2) != 0) {
            num = messagesKeyboardButtonAction.appId;
        }
        Integer num2 = num;
        if ((i & 4) != 0) {
            str = messagesKeyboardButtonAction.hash;
        }
        String str5 = str;
        if ((i & 8) != 0) {
            str2 = messagesKeyboardButtonAction.label;
        }
        String str6 = str2;
        if ((i & 16) != 0) {
            str3 = messagesKeyboardButtonAction.link;
        }
        String str7 = str3;
        if ((i & 32) != 0) {
            userId = messagesKeyboardButtonAction.ownerId;
        }
        UserId userId2 = userId;
        if ((i & 64) != 0) {
            str4 = messagesKeyboardButtonAction.payload;
        }
        return messagesKeyboardButtonAction.copy(messagesTemplateActionTypeNames, num2, str5, str6, str7, userId2, str4);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final MessagesTemplateActionTypeNames getType() {
        return this.type;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getAppId() {
        return this.appId;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getHash() {
        return this.hash;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getLabel() {
        return this.label;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getLink() {
        return this.link;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final UserId getOwnerId() {
        return this.ownerId;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final String getPayload() {
        return this.payload;
    }

    public final MessagesKeyboardButtonAction copy(MessagesTemplateActionTypeNames type, Integer appId, String hash, String label, String link, UserId ownerId, String payload) {
        Intrinsics.checkNotNullParameter(type, "type");
        return new MessagesKeyboardButtonAction(type, appId, hash, label, link, ownerId, payload);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesKeyboardButtonAction)) {
            return false;
        }
        MessagesKeyboardButtonAction messagesKeyboardButtonAction = (MessagesKeyboardButtonAction) other;
        return this.type == messagesKeyboardButtonAction.type && Intrinsics.areEqual(this.appId, messagesKeyboardButtonAction.appId) && Intrinsics.areEqual(this.hash, messagesKeyboardButtonAction.hash) && Intrinsics.areEqual(this.label, messagesKeyboardButtonAction.label) && Intrinsics.areEqual(this.link, messagesKeyboardButtonAction.link) && Intrinsics.areEqual(this.ownerId, messagesKeyboardButtonAction.ownerId) && Intrinsics.areEqual(this.payload, messagesKeyboardButtonAction.payload);
    }

    public int hashCode() {
        int iHashCode = this.type.hashCode() * 31;
        Integer num = this.appId;
        int iHashCode2 = (iHashCode + (num == null ? 0 : num.hashCode())) * 31;
        String str = this.hash;
        int iHashCode3 = (iHashCode2 + (str == null ? 0 : str.hashCode())) * 31;
        String str2 = this.label;
        int iHashCode4 = (iHashCode3 + (str2 == null ? 0 : str2.hashCode())) * 31;
        String str3 = this.link;
        int iHashCode5 = (iHashCode4 + (str3 == null ? 0 : str3.hashCode())) * 31;
        UserId userId = this.ownerId;
        int iHashCode6 = (iHashCode5 + (userId == null ? 0 : userId.hashCode())) * 31;
        String str4 = this.payload;
        return iHashCode6 + (str4 != null ? str4.hashCode() : 0);
    }

    public String toString() {
        return "MessagesKeyboardButtonAction(type=" + this.type + ", appId=" + this.appId + ", hash=" + this.hash + ", label=" + this.label + ", link=" + this.link + ", ownerId=" + this.ownerId + ", payload=" + this.payload + ')';
    }

    public MessagesKeyboardButtonAction(MessagesTemplateActionTypeNames type, Integer num, String str, String str2, String str3, UserId userId, String str4) {
        Intrinsics.checkNotNullParameter(type, "type");
        this.type = type;
        this.appId = num;
        this.hash = str;
        this.label = str2;
        this.link = str3;
        this.ownerId = userId;
        this.payload = str4;
    }

    public /* synthetic */ MessagesKeyboardButtonAction(MessagesTemplateActionTypeNames messagesTemplateActionTypeNames, Integer num, String str, String str2, String str3, UserId userId, String str4, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(messagesTemplateActionTypeNames, (i & 2) != 0 ? null : num, (i & 4) != 0 ? null : str, (i & 8) != 0 ? null : str2, (i & 16) != 0 ? null : str3, (i & 32) != 0 ? null : userId, (i & 64) == 0 ? str4 : null);
    }

    public final MessagesTemplateActionTypeNames getType() {
        return this.type;
    }

    public final Integer getAppId() {
        return this.appId;
    }

    public final String getHash() {
        return this.hash;
    }

    public final String getLabel() {
        return this.label;
    }

    public final String getLink() {
        return this.link;
    }

    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final String getPayload() {
        return this.payload;
    }
}
