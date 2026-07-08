package com.vk.sdk.api.newsfeed.dto;

import com.facebook.share.internal.ShareConstants;
import kotlin.Metadata;

/* JADX INFO: compiled from: NewsfeedFilters.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0011\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007j\u0002\b\bj\u0002\b\tj\u0002\b\nj\u0002\b\u000bj\u0002\b\fj\u0002\b\rj\u0002\b\u000ej\u0002\b\u000fj\u0002\b\u0010j\u0002\b\u0011j\u0002\b\u0012j\u0002\b\u0013¨\u0006\u0014"}, d2 = {"Lcom/vk/sdk/api/newsfeed/dto/NewsfeedFilters;", "", "value", "", "(Ljava/lang/String;ILjava/lang/String;)V", "getValue", "()Ljava/lang/String;", "POST", "PHOTO", "PHOTO_TAG", "WALL_PHOTO", "FRIEND", "RECOMMENDED_GROUPS", "NOTE", "AUDIO", ShareConstants.VIDEO_URL, "AUDIO_PLAYLIST", "GAMES_CAROUSEL", "CLIP", "RECOMMENDED_GAME", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public enum NewsfeedFilters {
    POST("post"),
    PHOTO("photo"),
    PHOTO_TAG("photo_tag"),
    WALL_PHOTO("wall_photo"),
    FRIEND("friend"),
    RECOMMENDED_GROUPS("recommended_groups"),
    NOTE("note"),
    AUDIO("audio"),
    VIDEO("video"),
    AUDIO_PLAYLIST("audio_playlist"),
    GAMES_CAROUSEL("games_carousel"),
    CLIP("clip"),
    RECOMMENDED_GAME("recommended_game");

    private final String value;

    NewsfeedFilters(String str) {
        this.value = str;
    }

    public final String getValue() {
        return this.value;
    }
}
