package com.vk.sdk.api.wall.dto;

import com.facebook.share.internal.ShareConstants;
import com.google.android.gcm.GCMConstants;
import kotlin.Metadata;

/* JADX INFO: compiled from: WallWallpostAttachmentType.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u001a\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007j\u0002\b\bj\u0002\b\tj\u0002\b\nj\u0002\b\u000bj\u0002\b\fj\u0002\b\rj\u0002\b\u000ej\u0002\b\u000fj\u0002\b\u0010j\u0002\b\u0011j\u0002\b\u0012j\u0002\b\u0013j\u0002\b\u0014j\u0002\b\u0015j\u0002\b\u0016j\u0002\b\u0017j\u0002\b\u0018j\u0002\b\u0019j\u0002\b\u001aj\u0002\b\u001bj\u0002\b\u001c¨\u0006\u001d"}, d2 = {"Lcom/vk/sdk/api/wall/dto/WallWallpostAttachmentType;", "", "value", "", "(Ljava/lang/String;ILjava/lang/String;)V", "getValue", "()Ljava/lang/String;", "PHOTO", "POSTED_PHOTO", "AUDIO", ShareConstants.VIDEO_URL, "DOC", ShareConstants.CONTENT_URL, "GRAFFITI", "NOTE", "APP", "POLL", ShareConstants.PAGE_ID, "ALBUM", "PHOTOS_LIST", "MARKET_MARKET_ALBUM", "MARKET", "EVENT", "MINI_APP", "DONUT_LINK", "ARTICLE", "TEXTLIVE", "TEXTPOST", "SITUATIONAL_THEME", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public enum WallWallpostAttachmentType {
    PHOTO("photo"),
    POSTED_PHOTO("posted_photo"),
    AUDIO("audio"),
    VIDEO("video"),
    DOC("doc"),
    LINK("link"),
    GRAFFITI("graffiti"),
    NOTE("note"),
    APP(GCMConstants.EXTRA_APPLICATION_PENDING_INTENT),
    POLL("poll"),
    PAGE("page"),
    ALBUM("album"),
    PHOTOS_LIST("photos_list"),
    MARKET_MARKET_ALBUM("market_market_album"),
    MARKET("market"),
    EVENT("event"),
    MINI_APP("mini_app"),
    DONUT_LINK("donut_link"),
    ARTICLE("article"),
    TEXTLIVE("textlive"),
    TEXTPOST("textpost"),
    SITUATIONAL_THEME("situational_theme");

    private final String value;

    WallWallpostAttachmentType(String str) {
        this.value = str;
    }

    public final String getValue() {
        return this.value;
    }
}
