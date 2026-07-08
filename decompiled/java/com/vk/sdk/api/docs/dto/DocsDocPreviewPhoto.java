package com.vk.sdk.api.docs.dto;

import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: DocsDocPreviewPhoto.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000*\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u0006\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u0017\u0012\u0010\b\u0002\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u0005J\u0011\u0010\b\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003HÆ\u0003J\u001b\u0010\t\u001a\u00020\u00002\u0010\b\u0002\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u0003HÆ\u0001J\u0013\u0010\n\u001a\u00020\u000b2\b\u0010\f\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\r\u001a\u00020\u000eHÖ\u0001J\t\u0010\u000f\u001a\u00020\u0010HÖ\u0001R\u001e\u0010\u0002\u001a\n\u0012\u0004\u0012\u00020\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0006\u0010\u0007¨\u0006\u0011"}, d2 = {"Lcom/vk/sdk/api/docs/dto/DocsDocPreviewPhoto;", "", "sizes", "", "Lcom/vk/sdk/api/docs/dto/DocsDocPreviewPhotoSizes;", "(Ljava/util/List;)V", "getSizes", "()Ljava/util/List;", "component1", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class DocsDocPreviewPhoto {

    @SerializedName("sizes")
    private final List<DocsDocPreviewPhotoSizes> sizes;

    /* JADX WARN: Multi-variable type inference failed */
    public DocsDocPreviewPhoto() {
        this(null, 1, 0 == true ? 1 : 0);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ DocsDocPreviewPhoto copy$default(DocsDocPreviewPhoto docsDocPreviewPhoto, List list, int i, Object obj) {
        if ((i & 1) != 0) {
            list = docsDocPreviewPhoto.sizes;
        }
        return docsDocPreviewPhoto.copy(list);
    }

    public final List<DocsDocPreviewPhotoSizes> component1() {
        return this.sizes;
    }

    public final DocsDocPreviewPhoto copy(List<DocsDocPreviewPhotoSizes> sizes) {
        return new DocsDocPreviewPhoto(sizes);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        return (other instanceof DocsDocPreviewPhoto) && Intrinsics.areEqual(this.sizes, ((DocsDocPreviewPhoto) other).sizes);
    }

    public int hashCode() {
        List<DocsDocPreviewPhotoSizes> list = this.sizes;
        if (list == null) {
            return 0;
        }
        return list.hashCode();
    }

    public String toString() {
        return "DocsDocPreviewPhoto(sizes=" + this.sizes + ')';
    }

    public DocsDocPreviewPhoto(List<DocsDocPreviewPhotoSizes> list) {
        this.sizes = list;
    }

    public /* synthetic */ DocsDocPreviewPhoto(List list, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : list);
    }

    public final List<DocsDocPreviewPhotoSizes> getSizes() {
        return this.sizes;
    }
}
