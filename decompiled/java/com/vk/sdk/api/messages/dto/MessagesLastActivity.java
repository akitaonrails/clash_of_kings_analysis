package com.vk.sdk.api.messages.dto;

import androidx.browser.customtabs.CustomTabsCallback;
import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;

/* JADX INFO: compiled from: MessagesLastActivity.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u0015\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005¢\u0006\u0002\u0010\u0006J\t\u0010\u000b\u001a\u00020\u0003HÆ\u0003J\t\u0010\f\u001a\u00020\u0005HÆ\u0003J\u001d\u0010\r\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u0005HÆ\u0001J\u0013\u0010\u000e\u001a\u00020\u000f2\b\u0010\u0010\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0011\u001a\u00020\u0005HÖ\u0001J\t\u0010\u0012\u001a\u00020\u0013HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0007\u0010\bR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\n¨\u0006\u0014"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesLastActivity;", "", CustomTabsCallback.ONLINE_EXTRAS_KEY, "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", RtspHeaders.Values.TIME, "", "(Lcom/vk/sdk/api/base/dto/BaseBoolInt;I)V", "getOnline", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getTime", "()I", "component1", "component2", "copy", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesLastActivity {

    @SerializedName(CustomTabsCallback.ONLINE_EXTRAS_KEY)
    private final BaseBoolInt online;

    @SerializedName(RtspHeaders.Values.TIME)
    private final int time;

    public static /* synthetic */ MessagesLastActivity copy$default(MessagesLastActivity messagesLastActivity, BaseBoolInt baseBoolInt, int i, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            baseBoolInt = messagesLastActivity.online;
        }
        if ((i2 & 2) != 0) {
            i = messagesLastActivity.time;
        }
        return messagesLastActivity.copy(baseBoolInt, i);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final BaseBoolInt getOnline() {
        return this.online;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getTime() {
        return this.time;
    }

    public final MessagesLastActivity copy(BaseBoolInt online, int time) {
        Intrinsics.checkNotNullParameter(online, "online");
        return new MessagesLastActivity(online, time);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesLastActivity)) {
            return false;
        }
        MessagesLastActivity messagesLastActivity = (MessagesLastActivity) other;
        return this.online == messagesLastActivity.online && this.time == messagesLastActivity.time;
    }

    public int hashCode() {
        return (this.online.hashCode() * 31) + this.time;
    }

    public String toString() {
        return "MessagesLastActivity(online=" + this.online + ", time=" + this.time + ')';
    }

    public MessagesLastActivity(BaseBoolInt online, int i) {
        Intrinsics.checkNotNullParameter(online, "online");
        this.online = online;
        this.time = i;
    }

    public final BaseBoolInt getOnline() {
        return this.online;
    }

    public final int getTime() {
        return this.time;
    }
}
