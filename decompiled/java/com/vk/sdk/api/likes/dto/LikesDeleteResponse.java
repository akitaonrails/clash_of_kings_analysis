package com.vk.sdk.api.likes.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;

/* JADX INFO: compiled from: LikesDeleteResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0006\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\r\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004J\t\u0010\u0007\u001a\u00020\u0003HÆ\u0003J\u0013\u0010\b\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u0003HÆ\u0001J\u0013\u0010\t\u001a\u00020\n2\b\u0010\u000b\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\f\u001a\u00020\u0003HÖ\u0001J\t\u0010\r\u001a\u00020\u000eHÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006¨\u0006\u000f"}, d2 = {"Lcom/vk/sdk/api/likes/dto/LikesDeleteResponse;", "", "likes", "", "(I)V", "getLikes", "()I", "component1", "copy", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class LikesDeleteResponse {

    @SerializedName("likes")
    private final int likes;

    public static /* synthetic */ LikesDeleteResponse copy$default(LikesDeleteResponse likesDeleteResponse, int i, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = likesDeleteResponse.likes;
        }
        return likesDeleteResponse.copy(i);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getLikes() {
        return this.likes;
    }

    public final LikesDeleteResponse copy(int likes) {
        return new LikesDeleteResponse(likes);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        return (other instanceof LikesDeleteResponse) && this.likes == ((LikesDeleteResponse) other).likes;
    }

    public int hashCode() {
        return this.likes;
    }

    public String toString() {
        return "LikesDeleteResponse(likes=" + this.likes + ')';
    }

    public LikesDeleteResponse(int i) {
        this.likes = i;
    }

    public final int getLikes() {
        return this.likes;
    }
}
