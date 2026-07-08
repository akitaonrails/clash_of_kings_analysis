package com.vk.sdk.api.notifications.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: NotificationsNotificationItem.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00002\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0014\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001BA\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000b¢\u0006\u0002\u0010\fJ\u0010\u0010\u0018\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000eJ\u000b\u0010\u0019\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u000b\u0010\u001a\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u0010\u001b\u001a\u0004\u0018\u00010\tHÆ\u0003J\u000b\u0010\u001c\u001a\u0004\u0018\u00010\u000bHÆ\u0003JJ\u0010\u001d\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u000bHÆ\u0001¢\u0006\u0002\u0010\u001eJ\u0013\u0010\u001f\u001a\u00020 2\b\u0010!\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\"\u001a\u00020\u0003HÖ\u0001J\t\u0010#\u001a\u00020\u000bHÖ\u0001R\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000f\u001a\u0004\b\r\u0010\u000eR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u0011R\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u0013R\u0018\u0010\b\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\u0015R\u0018\u0010\n\u001a\u0004\u0018\u00010\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0016\u0010\u0017¨\u0006$"}, d2 = {"Lcom/vk/sdk/api/notifications/dto/NotificationsNotificationItem;", "", "date", "", "feedback", "Lcom/vk/sdk/api/notifications/dto/NotificationsFeedback;", "parent", "Lcom/vk/sdk/api/notifications/dto/NotificationsNotificationParent;", "reply", "Lcom/vk/sdk/api/notifications/dto/NotificationsReply;", "type", "", "(Ljava/lang/Integer;Lcom/vk/sdk/api/notifications/dto/NotificationsFeedback;Lcom/vk/sdk/api/notifications/dto/NotificationsNotificationParent;Lcom/vk/sdk/api/notifications/dto/NotificationsReply;Ljava/lang/String;)V", "getDate", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getFeedback", "()Lcom/vk/sdk/api/notifications/dto/NotificationsFeedback;", "getParent", "()Lcom/vk/sdk/api/notifications/dto/NotificationsNotificationParent;", "getReply", "()Lcom/vk/sdk/api/notifications/dto/NotificationsReply;", "getType", "()Ljava/lang/String;", "component1", "component2", "component3", "component4", "component5", "copy", "(Ljava/lang/Integer;Lcom/vk/sdk/api/notifications/dto/NotificationsFeedback;Lcom/vk/sdk/api/notifications/dto/NotificationsNotificationParent;Lcom/vk/sdk/api/notifications/dto/NotificationsReply;Ljava/lang/String;)Lcom/vk/sdk/api/notifications/dto/NotificationsNotificationItem;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class NotificationsNotificationItem {

    @SerializedName("date")
    private final Integer date;

    @SerializedName("feedback")
    private final NotificationsFeedback feedback;

    @SerializedName("parent")
    private final NotificationsNotificationParent parent;

    @SerializedName("reply")
    private final NotificationsReply reply;

    @SerializedName("type")
    private final String type;

    public NotificationsNotificationItem() {
        this(null, null, null, null, null, 31, null);
    }

    public static /* synthetic */ NotificationsNotificationItem copy$default(NotificationsNotificationItem notificationsNotificationItem, Integer num, NotificationsFeedback notificationsFeedback, NotificationsNotificationParent notificationsNotificationParent, NotificationsReply notificationsReply, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            num = notificationsNotificationItem.date;
        }
        if ((i & 2) != 0) {
            notificationsFeedback = notificationsNotificationItem.feedback;
        }
        NotificationsFeedback notificationsFeedback2 = notificationsFeedback;
        if ((i & 4) != 0) {
            notificationsNotificationParent = notificationsNotificationItem.parent;
        }
        NotificationsNotificationParent notificationsNotificationParent2 = notificationsNotificationParent;
        if ((i & 8) != 0) {
            notificationsReply = notificationsNotificationItem.reply;
        }
        NotificationsReply notificationsReply2 = notificationsReply;
        if ((i & 16) != 0) {
            str = notificationsNotificationItem.type;
        }
        return notificationsNotificationItem.copy(num, notificationsFeedback2, notificationsNotificationParent2, notificationsReply2, str);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Integer getDate() {
        return this.date;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final NotificationsFeedback getFeedback() {
        return this.feedback;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final NotificationsNotificationParent getParent() {
        return this.parent;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final NotificationsReply getReply() {
        return this.reply;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getType() {
        return this.type;
    }

    public final NotificationsNotificationItem copy(Integer date, NotificationsFeedback feedback, NotificationsNotificationParent parent, NotificationsReply reply, String type) {
        return new NotificationsNotificationItem(date, feedback, parent, reply, type);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof NotificationsNotificationItem)) {
            return false;
        }
        NotificationsNotificationItem notificationsNotificationItem = (NotificationsNotificationItem) other;
        return Intrinsics.areEqual(this.date, notificationsNotificationItem.date) && Intrinsics.areEqual(this.feedback, notificationsNotificationItem.feedback) && Intrinsics.areEqual(this.parent, notificationsNotificationItem.parent) && Intrinsics.areEqual(this.reply, notificationsNotificationItem.reply) && Intrinsics.areEqual(this.type, notificationsNotificationItem.type);
    }

    public int hashCode() {
        Integer num = this.date;
        int iHashCode = (num == null ? 0 : num.hashCode()) * 31;
        NotificationsFeedback notificationsFeedback = this.feedback;
        int iHashCode2 = (iHashCode + (notificationsFeedback == null ? 0 : notificationsFeedback.hashCode())) * 31;
        NotificationsNotificationParent notificationsNotificationParent = this.parent;
        int iHashCode3 = (iHashCode2 + (notificationsNotificationParent == null ? 0 : notificationsNotificationParent.hashCode())) * 31;
        NotificationsReply notificationsReply = this.reply;
        int iHashCode4 = (iHashCode3 + (notificationsReply == null ? 0 : notificationsReply.hashCode())) * 31;
        String str = this.type;
        return iHashCode4 + (str != null ? str.hashCode() : 0);
    }

    public String toString() {
        return "NotificationsNotificationItem(date=" + this.date + ", feedback=" + this.feedback + ", parent=" + this.parent + ", reply=" + this.reply + ", type=" + this.type + ')';
    }

    public NotificationsNotificationItem(Integer num, NotificationsFeedback notificationsFeedback, NotificationsNotificationParent notificationsNotificationParent, NotificationsReply notificationsReply, String str) {
        this.date = num;
        this.feedback = notificationsFeedback;
        this.parent = notificationsNotificationParent;
        this.reply = notificationsReply;
        this.type = str;
    }

    public /* synthetic */ NotificationsNotificationItem(Integer num, NotificationsFeedback notificationsFeedback, NotificationsNotificationParent notificationsNotificationParent, NotificationsReply notificationsReply, String str, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : num, (i & 2) != 0 ? null : notificationsFeedback, (i & 4) != 0 ? null : notificationsNotificationParent, (i & 8) != 0 ? null : notificationsReply, (i & 16) != 0 ? null : str);
    }

    public final Integer getDate() {
        return this.date;
    }

    public final NotificationsFeedback getFeedback() {
        return this.feedback;
    }

    public final NotificationsNotificationParent getParent() {
        return this.parent;
    }

    public final NotificationsReply getReply() {
        return this.reply;
    }

    public final String getType() {
        return this.type;
    }
}
