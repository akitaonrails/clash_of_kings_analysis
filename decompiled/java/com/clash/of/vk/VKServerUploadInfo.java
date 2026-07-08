package com.clash.of.vk;

import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: UploadModels.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u0000\u0018\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\b\n\u0002\b\b\u0018\u00002\u00020\u0001B\u001d\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0005¢\u0006\u0002\u0010\u0007R\u0011\u0010\u0004\u001a\u00020\u0005¢\u0006\b\n\u0000\u001a\u0004\b\b\u0010\tR\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000bR\u0011\u0010\u0006\u001a\u00020\u0005¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\t¨\u0006\r"}, d2 = {"Lcom/clash/of/vk/VKServerUploadInfo;", "", "uploadUrl", "", "albumId", "", "userId", "(Ljava/lang/String;II)V", "getAlbumId", "()I", "getUploadUrl", "()Ljava/lang/String;", "getUserId", "proj.android_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class VKServerUploadInfo {
    private final int albumId;
    private final String uploadUrl;
    private final int userId;

    public VKServerUploadInfo(String uploadUrl, int i, int i2) {
        Intrinsics.checkNotNullParameter(uploadUrl, "uploadUrl");
        this.uploadUrl = uploadUrl;
        this.albumId = i;
        this.userId = i2;
    }

    public final int getAlbumId() {
        return this.albumId;
    }

    public final String getUploadUrl() {
        return this.uploadUrl;
    }

    public final int getUserId() {
        return this.userId;
    }
}
