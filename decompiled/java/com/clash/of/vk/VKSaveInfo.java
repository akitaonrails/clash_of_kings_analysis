package com.clash.of.vk;

import kotlin.Metadata;

/* JADX INFO: compiled from: UploadModels.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000\u0018\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\b\n\u0002\u0010\u000e\n\u0000\u0018\u00002\u00020\u0001B\u001d\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0003¢\u0006\u0002\u0010\u0006J\u0006\u0010\u000b\u001a\u00020\fR\u0011\u0010\u0004\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0007\u0010\bR\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\bR\u0011\u0010\u0005\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\b¨\u0006\r"}, d2 = {"Lcom/clash/of/vk/VKSaveInfo;", "", "id", "", "albumId", "ownerId", "(III)V", "getAlbumId", "()I", "getId", "getOwnerId", "getAttachment", "", "proj.android_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class VKSaveInfo {
    private final int albumId;
    private final int id;
    private final int ownerId;

    public VKSaveInfo(int i, int i2, int i3) {
        this.id = i;
        this.albumId = i2;
        this.ownerId = i3;
    }

    public final int getId() {
        return this.id;
    }

    public final int getAlbumId() {
        return this.albumId;
    }

    public final int getOwnerId() {
        return this.ownerId;
    }

    public final String getAttachment() {
        return "photo" + this.ownerId + '_' + this.id;
    }
}
