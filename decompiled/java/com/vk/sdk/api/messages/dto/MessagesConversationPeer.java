package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesConversationPeer.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u000f\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B!\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u0007J\t\u0010\u000f\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0010\u001a\u00020\u0005HÆ\u0003J\u0010\u0010\u0011\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000bJ.\u0010\u0012\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010\u0013J\u0013\u0010\u0014\u001a\u00020\u00152\b\u0010\u0016\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0017\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0018\u001a\u00020\u0019HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\b\u0010\tR\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\n\u0010\u000bR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\u000e¨\u0006\u001a"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesConversationPeer;", "", "id", "", "type", "Lcom/vk/sdk/api/messages/dto/MessagesConversationPeerType;", "localId", "(ILcom/vk/sdk/api/messages/dto/MessagesConversationPeerType;Ljava/lang/Integer;)V", "getId", "()I", "getLocalId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getType", "()Lcom/vk/sdk/api/messages/dto/MessagesConversationPeerType;", "component1", "component2", "component3", "copy", "(ILcom/vk/sdk/api/messages/dto/MessagesConversationPeerType;Ljava/lang/Integer;)Lcom/vk/sdk/api/messages/dto/MessagesConversationPeer;", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesConversationPeer {

    @SerializedName("id")
    private final int id;

    @SerializedName("local_id")
    private final Integer localId;

    @SerializedName("type")
    private final MessagesConversationPeerType type;

    public static /* synthetic */ MessagesConversationPeer copy$default(MessagesConversationPeer messagesConversationPeer, int i, MessagesConversationPeerType messagesConversationPeerType, Integer num, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = messagesConversationPeer.id;
        }
        if ((i2 & 2) != 0) {
            messagesConversationPeerType = messagesConversationPeer.type;
        }
        if ((i2 & 4) != 0) {
            num = messagesConversationPeer.localId;
        }
        return messagesConversationPeer.copy(i, messagesConversationPeerType, num);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final MessagesConversationPeerType getType() {
        return this.type;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getLocalId() {
        return this.localId;
    }

    public final MessagesConversationPeer copy(int id, MessagesConversationPeerType type, Integer localId) {
        Intrinsics.checkNotNullParameter(type, "type");
        return new MessagesConversationPeer(id, type, localId);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesConversationPeer)) {
            return false;
        }
        MessagesConversationPeer messagesConversationPeer = (MessagesConversationPeer) other;
        return this.id == messagesConversationPeer.id && this.type == messagesConversationPeer.type && Intrinsics.areEqual(this.localId, messagesConversationPeer.localId);
    }

    public int hashCode() {
        int iHashCode = ((this.id * 31) + this.type.hashCode()) * 31;
        Integer num = this.localId;
        return iHashCode + (num == null ? 0 : num.hashCode());
    }

    public String toString() {
        return "MessagesConversationPeer(id=" + this.id + ", type=" + this.type + ", localId=" + this.localId + ')';
    }

    public MessagesConversationPeer(int i, MessagesConversationPeerType type, Integer num) {
        Intrinsics.checkNotNullParameter(type, "type");
        this.id = i;
        this.type = type;
        this.localId = num;
    }

    public /* synthetic */ MessagesConversationPeer(int i, MessagesConversationPeerType messagesConversationPeerType, Integer num, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, messagesConversationPeerType, (i2 & 4) != 0 ? null : num);
    }

    public final int getId() {
        return this.id;
    }

    public final MessagesConversationPeerType getType() {
        return this.type;
    }

    public final Integer getLocalId() {
        return this.localId;
    }
}
