package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesMessageRequestData.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\b\n\u0002\b\u000e\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B)\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0007J\u000b\u0010\u000e\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0010\u0010\u000f\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\tJ\u0010\u0010\u0010\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\tJ2\u0010\u0011\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\u0012J\u0013\u0010\u0013\u001a\u00020\u00142\b\u0010\u0015\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0016\u001a\u00020\u0005HÖ\u0001J\t\u0010\u0017\u001a\u00020\u0003HÖ\u0001R\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\n\u001a\u0004\b\b\u0010\tR\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\n\u001a\u0004\b\u000b\u0010\tR\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\r¨\u0006\u0018"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesMessageRequestData;", "", "status", "", "inviterId", "", "requestDate", "(Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;)V", "getInviterId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getRequestDate", "getStatus", "()Ljava/lang/String;", "component1", "component2", "component3", "copy", "(Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/sdk/api/messages/dto/MessagesMessageRequestData;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesMessageRequestData {

    @SerializedName("inviter_id")
    private final Integer inviterId;

    @SerializedName("request_date")
    private final Integer requestDate;

    @SerializedName("status")
    private final String status;

    public MessagesMessageRequestData() {
        this(null, null, null, 7, null);
    }

    public static /* synthetic */ MessagesMessageRequestData copy$default(MessagesMessageRequestData messagesMessageRequestData, String str, Integer num, Integer num2, int i, Object obj) {
        if ((i & 1) != 0) {
            str = messagesMessageRequestData.status;
        }
        if ((i & 2) != 0) {
            num = messagesMessageRequestData.inviterId;
        }
        if ((i & 4) != 0) {
            num2 = messagesMessageRequestData.requestDate;
        }
        return messagesMessageRequestData.copy(str, num, num2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getStatus() {
        return this.status;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Integer getInviterId() {
        return this.inviterId;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getRequestDate() {
        return this.requestDate;
    }

    public final MessagesMessageRequestData copy(String status, Integer inviterId, Integer requestDate) {
        return new MessagesMessageRequestData(status, inviterId, requestDate);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesMessageRequestData)) {
            return false;
        }
        MessagesMessageRequestData messagesMessageRequestData = (MessagesMessageRequestData) other;
        return Intrinsics.areEqual(this.status, messagesMessageRequestData.status) && Intrinsics.areEqual(this.inviterId, messagesMessageRequestData.inviterId) && Intrinsics.areEqual(this.requestDate, messagesMessageRequestData.requestDate);
    }

    public int hashCode() {
        String str = this.status;
        int iHashCode = (str == null ? 0 : str.hashCode()) * 31;
        Integer num = this.inviterId;
        int iHashCode2 = (iHashCode + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.requestDate;
        return iHashCode2 + (num2 != null ? num2.hashCode() : 0);
    }

    public String toString() {
        return "MessagesMessageRequestData(status=" + this.status + ", inviterId=" + this.inviterId + ", requestDate=" + this.requestDate + ')';
    }

    public MessagesMessageRequestData(String str, Integer num, Integer num2) {
        this.status = str;
        this.inviterId = num;
        this.requestDate = num2;
    }

    public /* synthetic */ MessagesMessageRequestData(String str, Integer num, Integer num2, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : str, (i & 2) != 0 ? null : num, (i & 4) != 0 ? null : num2);
    }

    public final String getStatus() {
        return this.status;
    }

    public final Integer getInviterId() {
        return this.inviterId;
    }

    public final Integer getRequestDate() {
        return this.requestDate;
    }
}
