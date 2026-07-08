package com.vk.sdk.api.messages.dto;

import com.facebook.share.internal.MessengerShareContentUtility;
import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesKeyboard.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000b\n\u0000\n\u0002\u0010\b\n\u0002\b\u0016\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B9\u0012\u0012\u0010\u0002\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u00040\u00030\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0006\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b\u0012\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0006¢\u0006\u0002\u0010\nJ\u0015\u0010\u0015\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u00040\u00030\u0003HÆ\u0003J\t\u0010\u0016\u001a\u00020\u0006HÆ\u0003J\u0010\u0010\u0017\u001a\u0004\u0018\u00010\bHÆ\u0003¢\u0006\u0002\u0010\fJ\u0010\u0010\u0018\u001a\u0004\u0018\u00010\u0006HÆ\u0003¢\u0006\u0002\u0010\u0011JF\u0010\u0019\u001a\u00020\u00002\u0014\b\u0002\u0010\u0002\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u00040\u00030\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00062\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\b2\n\b\u0002\u0010\t\u001a\u0004\u0018\u00010\u0006HÆ\u0001¢\u0006\u0002\u0010\u001aJ\u0013\u0010\u001b\u001a\u00020\u00062\b\u0010\u001c\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001d\u001a\u00020\bHÖ\u0001J\t\u0010\u001e\u001a\u00020\u001fHÖ\u0001R\u001a\u0010\u0007\u001a\u0004\u0018\u00010\b8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\r\u001a\u0004\b\u000b\u0010\fR\"\u0010\u0002\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u00040\u00030\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000fR\u001a\u0010\t\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0012\u001a\u0004\b\u0010\u0010\u0011R\u0016\u0010\u0005\u001a\u00020\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\u0014¨\u0006 "}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesKeyboard;", "", MessengerShareContentUtility.BUTTONS, "", "Lcom/vk/sdk/api/messages/dto/MessagesKeyboardButton;", "oneTime", "", "authorId", "", "inline", "(Ljava/util/List;ZLjava/lang/Integer;Ljava/lang/Boolean;)V", "getAuthorId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getButtons", "()Ljava/util/List;", "getInline", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getOneTime", "()Z", "component1", "component2", "component3", "component4", "copy", "(Ljava/util/List;ZLjava/lang/Integer;Ljava/lang/Boolean;)Lcom/vk/sdk/api/messages/dto/MessagesKeyboard;", "equals", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesKeyboard {

    @SerializedName("author_id")
    private final Integer authorId;

    @SerializedName(MessengerShareContentUtility.BUTTONS)
    private final List<List<MessagesKeyboardButton>> buttons;

    @SerializedName("inline")
    private final Boolean inline;

    @SerializedName("one_time")
    private final boolean oneTime;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ MessagesKeyboard copy$default(MessagesKeyboard messagesKeyboard, List list, boolean z, Integer num, Boolean bool, int i, Object obj) {
        if ((i & 1) != 0) {
            list = messagesKeyboard.buttons;
        }
        if ((i & 2) != 0) {
            z = messagesKeyboard.oneTime;
        }
        if ((i & 4) != 0) {
            num = messagesKeyboard.authorId;
        }
        if ((i & 8) != 0) {
            bool = messagesKeyboard.inline;
        }
        return messagesKeyboard.copy(list, z, num, bool);
    }

    public final List<List<MessagesKeyboardButton>> component1() {
        return this.buttons;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final boolean getOneTime() {
        return this.oneTime;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getAuthorId() {
        return this.authorId;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Boolean getInline() {
        return this.inline;
    }

    public final MessagesKeyboard copy(List<? extends List<MessagesKeyboardButton>> buttons, boolean oneTime, Integer authorId, Boolean inline) {
        Intrinsics.checkNotNullParameter(buttons, "buttons");
        return new MessagesKeyboard(buttons, oneTime, authorId, inline);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesKeyboard)) {
            return false;
        }
        MessagesKeyboard messagesKeyboard = (MessagesKeyboard) other;
        return Intrinsics.areEqual(this.buttons, messagesKeyboard.buttons) && this.oneTime == messagesKeyboard.oneTime && Intrinsics.areEqual(this.authorId, messagesKeyboard.authorId) && Intrinsics.areEqual(this.inline, messagesKeyboard.inline);
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r1v1, types: [int] */
    /* JADX WARN: Type inference failed for: r1v7 */
    /* JADX WARN: Type inference failed for: r1v8 */
    public int hashCode() {
        int iHashCode = this.buttons.hashCode() * 31;
        boolean z = this.oneTime;
        ?? r1 = z;
        if (z) {
            r1 = 1;
        }
        int i = (iHashCode + r1) * 31;
        Integer num = this.authorId;
        int iHashCode2 = (i + (num == null ? 0 : num.hashCode())) * 31;
        Boolean bool = this.inline;
        return iHashCode2 + (bool != null ? bool.hashCode() : 0);
    }

    public String toString() {
        return "MessagesKeyboard(buttons=" + this.buttons + ", oneTime=" + this.oneTime + ", authorId=" + this.authorId + ", inline=" + this.inline + ')';
    }

    /* JADX WARN: Multi-variable type inference failed */
    public MessagesKeyboard(List<? extends List<MessagesKeyboardButton>> buttons, boolean z, Integer num, Boolean bool) {
        Intrinsics.checkNotNullParameter(buttons, "buttons");
        this.buttons = buttons;
        this.oneTime = z;
        this.authorId = num;
        this.inline = bool;
    }

    public /* synthetic */ MessagesKeyboard(List list, boolean z, Integer num, Boolean bool, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(list, z, (i & 4) != 0 ? null : num, (i & 8) != 0 ? null : bool);
    }

    public final List<List<MessagesKeyboardButton>> getButtons() {
        return this.buttons;
    }

    public final boolean getOneTime() {
        return this.oneTime;
    }

    public final Integer getAuthorId() {
        return this.authorId;
    }

    public final Boolean getInline() {
        return this.inline;
    }
}
