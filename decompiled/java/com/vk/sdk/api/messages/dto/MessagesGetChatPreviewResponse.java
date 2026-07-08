package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.users.dto.UsersUserFull;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesGetChatPreviewResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00000\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B#\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005¢\u0006\u0002\u0010\u0007J\u000b\u0010\f\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0011\u0010\r\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005HÆ\u0003J'\u0010\u000e\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005HÆ\u0001J\u0013\u0010\u000f\u001a\u00020\u00102\b\u0010\u0011\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0012\u001a\u00020\u0013HÖ\u0001J\t\u0010\u0014\u001a\u00020\u0015HÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\b\u0010\tR\u001e\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000b¨\u0006\u0016"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesGetChatPreviewResponse;", "", "preview", "Lcom/vk/sdk/api/messages/dto/MessagesChatPreview;", "profiles", "", "Lcom/vk/sdk/api/users/dto/UsersUserFull;", "(Lcom/vk/sdk/api/messages/dto/MessagesChatPreview;Ljava/util/List;)V", "getPreview", "()Lcom/vk/sdk/api/messages/dto/MessagesChatPreview;", "getProfiles", "()Ljava/util/List;", "component1", "component2", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesGetChatPreviewResponse {

    @SerializedName("preview")
    private final MessagesChatPreview preview;

    @SerializedName("profiles")
    private final List<UsersUserFull> profiles;

    /* JADX WARN: Multi-variable type inference failed */
    public MessagesGetChatPreviewResponse() {
        this(null, 0 == true ? 1 : 0, 3, 0 == true ? 1 : 0);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ MessagesGetChatPreviewResponse copy$default(MessagesGetChatPreviewResponse messagesGetChatPreviewResponse, MessagesChatPreview messagesChatPreview, List list, int i, Object obj) {
        if ((i & 1) != 0) {
            messagesChatPreview = messagesGetChatPreviewResponse.preview;
        }
        if ((i & 2) != 0) {
            list = messagesGetChatPreviewResponse.profiles;
        }
        return messagesGetChatPreviewResponse.copy(messagesChatPreview, list);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final MessagesChatPreview getPreview() {
        return this.preview;
    }

    public final List<UsersUserFull> component2() {
        return this.profiles;
    }

    public final MessagesGetChatPreviewResponse copy(MessagesChatPreview preview, List<UsersUserFull> profiles) {
        return new MessagesGetChatPreviewResponse(preview, profiles);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesGetChatPreviewResponse)) {
            return false;
        }
        MessagesGetChatPreviewResponse messagesGetChatPreviewResponse = (MessagesGetChatPreviewResponse) other;
        return Intrinsics.areEqual(this.preview, messagesGetChatPreviewResponse.preview) && Intrinsics.areEqual(this.profiles, messagesGetChatPreviewResponse.profiles);
    }

    public int hashCode() {
        MessagesChatPreview messagesChatPreview = this.preview;
        int iHashCode = (messagesChatPreview == null ? 0 : messagesChatPreview.hashCode()) * 31;
        List<UsersUserFull> list = this.profiles;
        return iHashCode + (list != null ? list.hashCode() : 0);
    }

    public String toString() {
        return "MessagesGetChatPreviewResponse(preview=" + this.preview + ", profiles=" + this.profiles + ')';
    }

    public MessagesGetChatPreviewResponse(MessagesChatPreview messagesChatPreview, List<UsersUserFull> list) {
        this.preview = messagesChatPreview;
        this.profiles = list;
    }

    public /* synthetic */ MessagesGetChatPreviewResponse(MessagesChatPreview messagesChatPreview, List list, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : messagesChatPreview, (i & 2) != 0 ? null : list);
    }

    public final MessagesChatPreview getPreview() {
        return this.preview;
    }

    public final List<UsersUserFull> getProfiles() {
        return this.profiles;
    }
}
