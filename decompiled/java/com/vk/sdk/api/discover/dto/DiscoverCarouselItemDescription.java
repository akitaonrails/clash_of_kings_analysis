package com.vk.sdk.api.discover.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: DiscoverCarouselItemDescription.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B\u001d\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0006J\u000b\u0010\u000b\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\f\u001a\u0004\u0018\u00010\u0005HÆ\u0003J!\u0010\r\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005HÆ\u0001J\u0013\u0010\u000e\u001a\u00020\u000f2\b\u0010\u0010\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0011\u001a\u00020\u0012HÖ\u0001J\t\u0010\u0013\u001a\u00020\u0003HÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0007\u0010\bR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\n¨\u0006\u0014"}, d2 = {"Lcom/vk/sdk/api/discover/dto/DiscoverCarouselItemDescription;", "", "text", "", "type", "Lcom/vk/sdk/api/discover/dto/DiscoverCarouselItemDescriptionType;", "(Ljava/lang/String;Lcom/vk/sdk/api/discover/dto/DiscoverCarouselItemDescriptionType;)V", "getText", "()Ljava/lang/String;", "getType", "()Lcom/vk/sdk/api/discover/dto/DiscoverCarouselItemDescriptionType;", "component1", "component2", "copy", "equals", "", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class DiscoverCarouselItemDescription {

    @SerializedName("text")
    private final String text;

    @SerializedName("type")
    private final DiscoverCarouselItemDescriptionType type;

    /* JADX WARN: Multi-variable type inference failed */
    public DiscoverCarouselItemDescription() {
        this(null, 0 == true ? 1 : 0, 3, 0 == true ? 1 : 0);
    }

    public static /* synthetic */ DiscoverCarouselItemDescription copy$default(DiscoverCarouselItemDescription discoverCarouselItemDescription, String str, DiscoverCarouselItemDescriptionType discoverCarouselItemDescriptionType, int i, Object obj) {
        if ((i & 1) != 0) {
            str = discoverCarouselItemDescription.text;
        }
        if ((i & 2) != 0) {
            discoverCarouselItemDescriptionType = discoverCarouselItemDescription.type;
        }
        return discoverCarouselItemDescription.copy(str, discoverCarouselItemDescriptionType);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getText() {
        return this.text;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final DiscoverCarouselItemDescriptionType getType() {
        return this.type;
    }

    public final DiscoverCarouselItemDescription copy(String text, DiscoverCarouselItemDescriptionType type) {
        return new DiscoverCarouselItemDescription(text, type);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof DiscoverCarouselItemDescription)) {
            return false;
        }
        DiscoverCarouselItemDescription discoverCarouselItemDescription = (DiscoverCarouselItemDescription) other;
        return Intrinsics.areEqual(this.text, discoverCarouselItemDescription.text) && this.type == discoverCarouselItemDescription.type;
    }

    public int hashCode() {
        String str = this.text;
        int iHashCode = (str == null ? 0 : str.hashCode()) * 31;
        DiscoverCarouselItemDescriptionType discoverCarouselItemDescriptionType = this.type;
        return iHashCode + (discoverCarouselItemDescriptionType != null ? discoverCarouselItemDescriptionType.hashCode() : 0);
    }

    public String toString() {
        return "DiscoverCarouselItemDescription(text=" + this.text + ", type=" + this.type + ')';
    }

    public DiscoverCarouselItemDescription(String str, DiscoverCarouselItemDescriptionType discoverCarouselItemDescriptionType) {
        this.text = str;
        this.type = discoverCarouselItemDescriptionType;
    }

    public /* synthetic */ DiscoverCarouselItemDescription(String str, DiscoverCarouselItemDescriptionType discoverCarouselItemDescriptionType, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : str, (i & 2) != 0 ? null : discoverCarouselItemDescriptionType);
    }

    public final String getText() {
        return this.text;
    }

    public final DiscoverCarouselItemDescriptionType getType() {
        return this.type;
    }
}
