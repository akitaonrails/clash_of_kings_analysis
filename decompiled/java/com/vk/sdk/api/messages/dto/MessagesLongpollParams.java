package com.vk.sdk.api.messages.dto;

import com.google.android.gms.cast.HlsSegmentFormat;
import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesLongpollParams.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\"\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0011\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B)\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0006\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0006¢\u0006\u0002\u0010\bJ\t\u0010\u0011\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0012\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0013\u001a\u00020\u0006HÆ\u0003J\u0010\u0010\u0014\u001a\u0004\u0018\u00010\u0006HÆ\u0003¢\u0006\u0002\u0010\fJ8\u0010\u0015\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00062\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0006HÆ\u0001¢\u0006\u0002\u0010\u0016J\u0013\u0010\u0017\u001a\u00020\u00182\b\u0010\u0019\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001a\u001a\u00020\u0006HÖ\u0001J\t\u0010\u001b\u001a\u00020\u0003HÖ\u0001R\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\nR\u001a\u0010\u0007\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\r\u001a\u0004\b\u000b\u0010\fR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\nR\u0016\u0010\u0005\u001a\u00020\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010¨\u0006\u001c"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesLongpollParams;", "", "server", "", "key", HlsSegmentFormat.TS, "", "pts", "(Ljava/lang/String;Ljava/lang/String;ILjava/lang/Integer;)V", "getKey", "()Ljava/lang/String;", "getPts", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getServer", "getTs", "()I", "component1", "component2", "component3", "component4", "copy", "(Ljava/lang/String;Ljava/lang/String;ILjava/lang/Integer;)Lcom/vk/sdk/api/messages/dto/MessagesLongpollParams;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesLongpollParams {

    @SerializedName("key")
    private final String key;

    @SerializedName("pts")
    private final Integer pts;

    @SerializedName("server")
    private final String server;

    @SerializedName(HlsSegmentFormat.TS)
    private final int ts;

    public static /* synthetic */ MessagesLongpollParams copy$default(MessagesLongpollParams messagesLongpollParams, String str, String str2, int i, Integer num, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            str = messagesLongpollParams.server;
        }
        if ((i2 & 2) != 0) {
            str2 = messagesLongpollParams.key;
        }
        if ((i2 & 4) != 0) {
            i = messagesLongpollParams.ts;
        }
        if ((i2 & 8) != 0) {
            num = messagesLongpollParams.pts;
        }
        return messagesLongpollParams.copy(str, str2, i, num);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getServer() {
        return this.server;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getKey() {
        return this.key;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final int getTs() {
        return this.ts;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final Integer getPts() {
        return this.pts;
    }

    public final MessagesLongpollParams copy(String server, String key, int ts, Integer pts) {
        Intrinsics.checkNotNullParameter(server, "server");
        Intrinsics.checkNotNullParameter(key, "key");
        return new MessagesLongpollParams(server, key, ts, pts);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesLongpollParams)) {
            return false;
        }
        MessagesLongpollParams messagesLongpollParams = (MessagesLongpollParams) other;
        return Intrinsics.areEqual(this.server, messagesLongpollParams.server) && Intrinsics.areEqual(this.key, messagesLongpollParams.key) && this.ts == messagesLongpollParams.ts && Intrinsics.areEqual(this.pts, messagesLongpollParams.pts);
    }

    public int hashCode() {
        int iHashCode = ((((this.server.hashCode() * 31) + this.key.hashCode()) * 31) + this.ts) * 31;
        Integer num = this.pts;
        return iHashCode + (num == null ? 0 : num.hashCode());
    }

    public String toString() {
        return "MessagesLongpollParams(server=" + this.server + ", key=" + this.key + ", ts=" + this.ts + ", pts=" + this.pts + ')';
    }

    public MessagesLongpollParams(String server, String key, int i, Integer num) {
        Intrinsics.checkNotNullParameter(server, "server");
        Intrinsics.checkNotNullParameter(key, "key");
        this.server = server;
        this.key = key;
        this.ts = i;
        this.pts = num;
    }

    public /* synthetic */ MessagesLongpollParams(String str, String str2, int i, Integer num, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(str, str2, i, (i2 & 8) != 0 ? null : num);
    }

    public final String getServer() {
        return this.server;
    }

    public final String getKey() {
        return this.key;
    }

    public final int getTs() {
        return this.ts;
    }

    public final Integer getPts() {
        return this.pts;
    }
}
