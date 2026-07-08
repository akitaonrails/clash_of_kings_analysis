package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;

/* JADX INFO: compiled from: MessagesIsMessagesFromGroupAllowedResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u0011\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u0004J\u000b\u0010\u0006\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0015\u0010\u0007\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003HÆ\u0001J\u0013\u0010\b\u001a\u00020\t2\b\u0010\n\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u000b\u001a\u00020\fHÖ\u0001J\t\u0010\r\u001a\u00020\u000eHÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0002\u0010\u0005¨\u0006\u000f"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesIsMessagesFromGroupAllowedResponse;", "", "isAllowed", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "(Lcom/vk/sdk/api/base/dto/BaseBoolInt;)V", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "component1", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesIsMessagesFromGroupAllowedResponse {

    @SerializedName("is_allowed")
    private final BaseBoolInt isAllowed;

    /* JADX WARN: Multi-variable type inference failed */
    public MessagesIsMessagesFromGroupAllowedResponse() {
        this(null, 1, 0 == true ? 1 : 0);
    }

    public static /* synthetic */ MessagesIsMessagesFromGroupAllowedResponse copy$default(MessagesIsMessagesFromGroupAllowedResponse messagesIsMessagesFromGroupAllowedResponse, BaseBoolInt baseBoolInt, int i, Object obj) {
        if ((i & 1) != 0) {
            baseBoolInt = messagesIsMessagesFromGroupAllowedResponse.isAllowed;
        }
        return messagesIsMessagesFromGroupAllowedResponse.copy(baseBoolInt);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final BaseBoolInt getIsAllowed() {
        return this.isAllowed;
    }

    public final MessagesIsMessagesFromGroupAllowedResponse copy(BaseBoolInt isAllowed) {
        return new MessagesIsMessagesFromGroupAllowedResponse(isAllowed);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        return (other instanceof MessagesIsMessagesFromGroupAllowedResponse) && this.isAllowed == ((MessagesIsMessagesFromGroupAllowedResponse) other).isAllowed;
    }

    public int hashCode() {
        BaseBoolInt baseBoolInt = this.isAllowed;
        if (baseBoolInt == null) {
            return 0;
        }
        return baseBoolInt.hashCode();
    }

    public String toString() {
        return "MessagesIsMessagesFromGroupAllowedResponse(isAllowed=" + this.isAllowed + ')';
    }

    public MessagesIsMessagesFromGroupAllowedResponse(BaseBoolInt baseBoolInt) {
        this.isAllowed = baseBoolInt;
    }

    public /* synthetic */ MessagesIsMessagesFromGroupAllowedResponse(BaseBoolInt baseBoolInt, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : baseBoolInt);
    }

    public final BaseBoolInt isAllowed() {
        return this.isAllowed;
    }
}
