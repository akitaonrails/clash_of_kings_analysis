package com.vk.sdk.api.discover.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseImage;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: DiscoverCarouselItem.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00008\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u000f\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B/\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0007\u0012\u0010\b\u0002\u0010\b\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\t¢\u0006\u0002\u0010\u000bJ\t\u0010\u0014\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0015\u001a\u00020\u0005HÆ\u0003J\t\u0010\u0016\u001a\u00020\u0007HÆ\u0003J\u0011\u0010\u0017\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\tHÆ\u0003J9\u0010\u0018\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00072\u0010\b\u0002\u0010\b\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\tHÆ\u0001J\u0013\u0010\u0019\u001a\u00020\u001a2\b\u0010\u001b\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001c\u001a\u00020\u001dHÖ\u0001J\t\u0010\u001e\u001a\u00020\u0007HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000fR\u001e\u0010\b\u001a\n\u0012\u0004\u0012\u00020\n\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u0011R\u0016\u0010\u0006\u001a\u00020\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u0013¨\u0006\u001f"}, d2 = {"Lcom/vk/sdk/api/discover/dto/DiscoverCarouselItem;", "", "button", "Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButton;", "description", "Lcom/vk/sdk/api/discover/dto/DiscoverCarouselItemDescription;", "title", "", "images", "", "Lcom/vk/sdk/api/base/dto/BaseImage;", "(Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButton;Lcom/vk/sdk/api/discover/dto/DiscoverCarouselItemDescription;Ljava/lang/String;Ljava/util/List;)V", "getButton", "()Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButton;", "getDescription", "()Lcom/vk/sdk/api/discover/dto/DiscoverCarouselItemDescription;", "getImages", "()Ljava/util/List;", "getTitle", "()Ljava/lang/String;", "component1", "component2", "component3", "component4", "copy", "equals", "", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class DiscoverCarouselItem {

    @SerializedName("button")
    private final DiscoverCarouselButton button;

    @SerializedName("description")
    private final DiscoverCarouselItemDescription description;

    @SerializedName("images")
    private final List<BaseImage> images;

    @SerializedName("title")
    private final String title;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ DiscoverCarouselItem copy$default(DiscoverCarouselItem discoverCarouselItem, DiscoverCarouselButton discoverCarouselButton, DiscoverCarouselItemDescription discoverCarouselItemDescription, String str, List list, int i, Object obj) {
        if ((i & 1) != 0) {
            discoverCarouselButton = discoverCarouselItem.button;
        }
        if ((i & 2) != 0) {
            discoverCarouselItemDescription = discoverCarouselItem.description;
        }
        if ((i & 4) != 0) {
            str = discoverCarouselItem.title;
        }
        if ((i & 8) != 0) {
            list = discoverCarouselItem.images;
        }
        return discoverCarouselItem.copy(discoverCarouselButton, discoverCarouselItemDescription, str, list);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final DiscoverCarouselButton getButton() {
        return this.button;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final DiscoverCarouselItemDescription getDescription() {
        return this.description;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    public final List<BaseImage> component4() {
        return this.images;
    }

    public final DiscoverCarouselItem copy(DiscoverCarouselButton button, DiscoverCarouselItemDescription description, String title, List<BaseImage> images) {
        Intrinsics.checkNotNullParameter(button, "button");
        Intrinsics.checkNotNullParameter(description, "description");
        Intrinsics.checkNotNullParameter(title, "title");
        return new DiscoverCarouselItem(button, description, title, images);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof DiscoverCarouselItem)) {
            return false;
        }
        DiscoverCarouselItem discoverCarouselItem = (DiscoverCarouselItem) other;
        return Intrinsics.areEqual(this.button, discoverCarouselItem.button) && Intrinsics.areEqual(this.description, discoverCarouselItem.description) && Intrinsics.areEqual(this.title, discoverCarouselItem.title) && Intrinsics.areEqual(this.images, discoverCarouselItem.images);
    }

    public int hashCode() {
        int iHashCode = ((((this.button.hashCode() * 31) + this.description.hashCode()) * 31) + this.title.hashCode()) * 31;
        List<BaseImage> list = this.images;
        return iHashCode + (list == null ? 0 : list.hashCode());
    }

    public String toString() {
        return "DiscoverCarouselItem(button=" + this.button + ", description=" + this.description + ", title=" + this.title + ", images=" + this.images + ')';
    }

    public DiscoverCarouselItem(DiscoverCarouselButton button, DiscoverCarouselItemDescription description, String title, List<BaseImage> list) {
        Intrinsics.checkNotNullParameter(button, "button");
        Intrinsics.checkNotNullParameter(description, "description");
        Intrinsics.checkNotNullParameter(title, "title");
        this.button = button;
        this.description = description;
        this.title = title;
        this.images = list;
    }

    public /* synthetic */ DiscoverCarouselItem(DiscoverCarouselButton discoverCarouselButton, DiscoverCarouselItemDescription discoverCarouselItemDescription, String str, List list, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(discoverCarouselButton, discoverCarouselItemDescription, str, (i & 8) != 0 ? null : list);
    }

    public final DiscoverCarouselButton getButton() {
        return this.button;
    }

    public final DiscoverCarouselItemDescription getDescription() {
        return this.description;
    }

    public final String getTitle() {
        return this.title;
    }

    public final List<BaseImage> getImages() {
        return this.images;
    }
}
