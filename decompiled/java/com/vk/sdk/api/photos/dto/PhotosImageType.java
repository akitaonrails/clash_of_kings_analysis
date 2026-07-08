package com.vk.sdk.api.photos.dto;

import androidx.exifinterface.media.ExifInterface;
import com.naver.glink.android.sdk.ui.profile.b;
import kotlin.Metadata;
import sfs2x.client.requests.ChangeRoomCapacityRequest;
import sfs2x.client.requests.buddylist.GoOnlineRequest;
import sfs2x.client.requests.mmo.SetUserPositionRequest;

/* JADX INFO: compiled from: PhotosImageType.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u000f\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007j\u0002\b\bj\u0002\b\tj\u0002\b\nj\u0002\b\u000bj\u0002\b\fj\u0002\b\rj\u0002\b\u000ej\u0002\b\u000fj\u0002\b\u0010j\u0002\b\u0011¨\u0006\u0012"}, d2 = {"Lcom/vk/sdk/api/photos/dto/PhotosImageType;", "", "value", "", "(Ljava/lang/String;ILjava/lang/String;)V", "getValue", "()Ljava/lang/String;", ExifInterface.LATITUDE_SOUTH, "M", "X", b.f, "O", "P", "Q", "R", "Y", "Z", "W", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public enum PhotosImageType {
    S(ChangeRoomCapacityRequest.KEY_SPEC_SIZE),
    M("m"),
    X("x"),
    L("l"),
    O(GoOnlineRequest.KEY_ONLINE),
    P("p"),
    Q(SetUserPositionRequest.KEY_PLUS_ITEM_LIST),
    R("r"),
    Y("y"),
    Z("z"),
    W("w");

    private final String value;

    PhotosImageType(String str) {
        this.value = str;
    }

    public final String getValue() {
        return this.value;
    }
}
