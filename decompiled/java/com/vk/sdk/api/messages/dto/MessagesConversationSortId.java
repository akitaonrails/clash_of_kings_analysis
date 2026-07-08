package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;

/* JADX INFO: compiled from: MessagesConversationSortId.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u0015\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003¢\u0006\u0002\u0010\u0005J\t\u0010\t\u001a\u00020\u0003HÆ\u0003J\t\u0010\n\u001a\u00020\u0003HÆ\u0003J\u001d\u0010\u000b\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u0003HÆ\u0001J\u0013\u0010\f\u001a\u00020\r2\b\u0010\u000e\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u000f\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0010\u001a\u00020\u0011HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0006\u0010\u0007R\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\b\u0010\u0007¨\u0006\u0012"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesConversationSortId;", "", "majorId", "", "minorId", "(II)V", "getMajorId", "()I", "getMinorId", "component1", "component2", "copy", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesConversationSortId {

    @SerializedName("major_id")
    private final int majorId;

    @SerializedName("minor_id")
    private final int minorId;

    public static /* synthetic */ MessagesConversationSortId copy$default(MessagesConversationSortId messagesConversationSortId, int i, int i2, int i3, Object obj) {
        if ((i3 & 1) != 0) {
            i = messagesConversationSortId.majorId;
        }
        if ((i3 & 2) != 0) {
            i2 = messagesConversationSortId.minorId;
        }
        return messagesConversationSortId.copy(i, i2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getMajorId() {
        return this.majorId;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getMinorId() {
        return this.minorId;
    }

    public final MessagesConversationSortId copy(int majorId, int minorId) {
        return new MessagesConversationSortId(majorId, minorId);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesConversationSortId)) {
            return false;
        }
        MessagesConversationSortId messagesConversationSortId = (MessagesConversationSortId) other;
        return this.majorId == messagesConversationSortId.majorId && this.minorId == messagesConversationSortId.minorId;
    }

    public int hashCode() {
        return (this.majorId * 31) + this.minorId;
    }

    public String toString() {
        return "MessagesConversationSortId(majorId=" + this.majorId + ", minorId=" + this.minorId + ')';
    }

    public MessagesConversationSortId(int i, int i2) {
        this.majorId = i;
        this.minorId = i2;
    }

    public final int getMajorId() {
        return this.majorId;
    }

    public final int getMinorId() {
        return this.minorId;
    }
}
