package com.vk.sdk.api.notes.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: NotesNoteComment.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\"\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u001a\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001BA\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0006\u0012\u0006\u0010\u0007\u001a\u00020\u0003\u0012\u0006\u0010\b\u001a\u00020\u0003\u0012\u0006\u0010\t\u001a\u00020\u0003\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u000bJ\t\u0010\u0017\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0018\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0019\u001a\u00020\u0006HÆ\u0003J\t\u0010\u001a\u001a\u00020\u0003HÆ\u0003J\t\u0010\u001b\u001a\u00020\u0003HÆ\u0003J\t\u0010\u001c\u001a\u00020\u0003HÆ\u0003J\u0010\u0010\u001d\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0014JV\u0010\u001e\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00062\b\b\u0002\u0010\u0007\u001a\u00020\u00032\b\b\u0002\u0010\b\u001a\u00020\u00032\b\b\u0002\u0010\t\u001a\u00020\u00032\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010\u001fJ\u0013\u0010 \u001a\u00020!2\b\u0010\"\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010#\u001a\u00020\u0003HÖ\u0001J\t\u0010$\u001a\u00020\u0006HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\rR\u0016\u0010\u0005\u001a\u00020\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010R\u0016\u0010\u0007\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\rR\u0016\u0010\b\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\rR\u001a\u0010\n\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0015\u001a\u0004\b\u0013\u0010\u0014R\u0016\u0010\t\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0016\u0010\r¨\u0006%"}, d2 = {"Lcom/vk/sdk/api/notes/dto/NotesNoteComment;", "", "date", "", "id", "message", "", "nid", "oid", "uid", "replyTo", "(IILjava/lang/String;IIILjava/lang/Integer;)V", "getDate", "()I", "getId", "getMessage", "()Ljava/lang/String;", "getNid", "getOid", "getReplyTo", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getUid", "component1", "component2", "component3", "component4", "component5", "component6", "component7", "copy", "(IILjava/lang/String;IIILjava/lang/Integer;)Lcom/vk/sdk/api/notes/dto/NotesNoteComment;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class NotesNoteComment {

    @SerializedName("date")
    private final int date;

    @SerializedName("id")
    private final int id;

    @SerializedName("message")
    private final String message;

    @SerializedName("nid")
    private final int nid;

    @SerializedName("oid")
    private final int oid;

    @SerializedName("reply_to")
    private final Integer replyTo;

    @SerializedName("uid")
    private final int uid;

    public static /* synthetic */ NotesNoteComment copy$default(NotesNoteComment notesNoteComment, int i, int i2, String str, int i3, int i4, int i5, Integer num, int i6, Object obj) {
        if ((i6 & 1) != 0) {
            i = notesNoteComment.date;
        }
        if ((i6 & 2) != 0) {
            i2 = notesNoteComment.id;
        }
        int i7 = i2;
        if ((i6 & 4) != 0) {
            str = notesNoteComment.message;
        }
        String str2 = str;
        if ((i6 & 8) != 0) {
            i3 = notesNoteComment.nid;
        }
        int i8 = i3;
        if ((i6 & 16) != 0) {
            i4 = notesNoteComment.oid;
        }
        int i9 = i4;
        if ((i6 & 32) != 0) {
            i5 = notesNoteComment.uid;
        }
        int i10 = i5;
        if ((i6 & 64) != 0) {
            num = notesNoteComment.replyTo;
        }
        return notesNoteComment.copy(i, i7, str2, i8, i9, i10, num);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getDate() {
        return this.date;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getMessage() {
        return this.message;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final int getNid() {
        return this.nid;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final int getOid() {
        return this.oid;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final int getUid() {
        return this.uid;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Integer getReplyTo() {
        return this.replyTo;
    }

    public final NotesNoteComment copy(int date, int id, String message, int nid, int oid, int uid, Integer replyTo) {
        Intrinsics.checkNotNullParameter(message, "message");
        return new NotesNoteComment(date, id, message, nid, oid, uid, replyTo);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof NotesNoteComment)) {
            return false;
        }
        NotesNoteComment notesNoteComment = (NotesNoteComment) other;
        return this.date == notesNoteComment.date && this.id == notesNoteComment.id && Intrinsics.areEqual(this.message, notesNoteComment.message) && this.nid == notesNoteComment.nid && this.oid == notesNoteComment.oid && this.uid == notesNoteComment.uid && Intrinsics.areEqual(this.replyTo, notesNoteComment.replyTo);
    }

    public int hashCode() {
        int iHashCode = ((((((((((this.date * 31) + this.id) * 31) + this.message.hashCode()) * 31) + this.nid) * 31) + this.oid) * 31) + this.uid) * 31;
        Integer num = this.replyTo;
        return iHashCode + (num == null ? 0 : num.hashCode());
    }

    public String toString() {
        return "NotesNoteComment(date=" + this.date + ", id=" + this.id + ", message=" + this.message + ", nid=" + this.nid + ", oid=" + this.oid + ", uid=" + this.uid + ", replyTo=" + this.replyTo + ')';
    }

    public NotesNoteComment(int i, int i2, String message, int i3, int i4, int i5, Integer num) {
        Intrinsics.checkNotNullParameter(message, "message");
        this.date = i;
        this.id = i2;
        this.message = message;
        this.nid = i3;
        this.oid = i4;
        this.uid = i5;
        this.replyTo = num;
    }

    public /* synthetic */ NotesNoteComment(int i, int i2, String str, int i3, int i4, int i5, Integer num, int i6, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, i2, str, i3, i4, i5, (i6 & 64) != 0 ? null : num);
    }

    public final int getDate() {
        return this.date;
    }

    public final int getId() {
        return this.id;
    }

    public final String getMessage() {
        return this.message;
    }

    public final int getNid() {
        return this.nid;
    }

    public final int getOid() {
        return this.oid;
    }

    public final int getUid() {
        return this.uid;
    }

    public final Integer getReplyTo() {
        return this.replyTo;
    }
}
