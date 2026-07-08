package com.vk.sdk.api.messages.dto;

import com.facebook.share.internal.ShareConstants;
import kotlin.Metadata;

/* JADX INFO: compiled from: MessagesGetHistoryAttachmentsMediaType.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u000e\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007j\u0002\b\bj\u0002\b\tj\u0002\b\nj\u0002\b\u000bj\u0002\b\fj\u0002\b\rj\u0002\b\u000ej\u0002\b\u000fj\u0002\b\u0010¨\u0006\u0011"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesGetHistoryAttachmentsMediaType;", "", "value", "", "(Ljava/lang/String;ILjava/lang/String;)V", "getValue", "()Ljava/lang/String;", "AUDIO", "AUDIO_MESSAGE", "DOC", "GRAFFITI", ShareConstants.CONTENT_URL, "MARKET", "PHOTO", "SHARE", ShareConstants.VIDEO_URL, "WALL", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public enum MessagesGetHistoryAttachmentsMediaType {
    AUDIO("audio"),
    AUDIO_MESSAGE("audio_message"),
    DOC("doc"),
    GRAFFITI("graffiti"),
    LINK("link"),
    MARKET("market"),
    PHOTO("photo"),
    SHARE("share"),
    VIDEO("video"),
    WALL("wall");

    private final String value;

    MessagesGetHistoryAttachmentsMediaType(String str) {
        this.value = str;
    }

    public final String getValue() {
        return this.value;
    }
}
