package com.vk.sdk.api.discover.dto;

import com.facebook.internal.AnalyticsEvents;
import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: DiscoverCarouselButton.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000.\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0002\b\f\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B!\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010\bJ\t\u0010\u000f\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0010\u001a\u00020\u0005HÆ\u0003J\u000b\u0010\u0011\u001a\u0004\u0018\u00010\u0007HÆ\u0003J)\u0010\u0012\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007HÆ\u0001J\u0013\u0010\u0013\u001a\u00020\u00142\b\u0010\u0015\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0016\u001a\u00020\u0017HÖ\u0001J\t\u0010\u0018\u001a\u00020\u0005HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\nR\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\u000e¨\u0006\u0019"}, d2 = {"Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButton;", "", "action", "Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButtonAction;", "title", "", AnalyticsEvents.PARAMETER_LIKE_VIEW_STYLE, "Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButtonType;", "(Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButtonAction;Ljava/lang/String;Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButtonType;)V", "getAction", "()Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButtonAction;", "getStyle", "()Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButtonType;", "getTitle", "()Ljava/lang/String;", "component1", "component2", "component3", "copy", "equals", "", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class DiscoverCarouselButton {

    @SerializedName("action")
    private final DiscoverCarouselButtonAction action;

    @SerializedName(AnalyticsEvents.PARAMETER_LIKE_VIEW_STYLE)
    private final DiscoverCarouselButtonType style;

    @SerializedName("title")
    private final String title;

    public static /* synthetic */ DiscoverCarouselButton copy$default(DiscoverCarouselButton discoverCarouselButton, DiscoverCarouselButtonAction discoverCarouselButtonAction, String str, DiscoverCarouselButtonType discoverCarouselButtonType, int i, Object obj) {
        if ((i & 1) != 0) {
            discoverCarouselButtonAction = discoverCarouselButton.action;
        }
        if ((i & 2) != 0) {
            str = discoverCarouselButton.title;
        }
        if ((i & 4) != 0) {
            discoverCarouselButtonType = discoverCarouselButton.style;
        }
        return discoverCarouselButton.copy(discoverCarouselButtonAction, str, discoverCarouselButtonType);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final DiscoverCarouselButtonAction getAction() {
        return this.action;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final DiscoverCarouselButtonType getStyle() {
        return this.style;
    }

    public final DiscoverCarouselButton copy(DiscoverCarouselButtonAction action, String title, DiscoverCarouselButtonType style) {
        Intrinsics.checkNotNullParameter(action, "action");
        Intrinsics.checkNotNullParameter(title, "title");
        return new DiscoverCarouselButton(action, title, style);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof DiscoverCarouselButton)) {
            return false;
        }
        DiscoverCarouselButton discoverCarouselButton = (DiscoverCarouselButton) other;
        return Intrinsics.areEqual(this.action, discoverCarouselButton.action) && Intrinsics.areEqual(this.title, discoverCarouselButton.title) && this.style == discoverCarouselButton.style;
    }

    public int hashCode() {
        int iHashCode = ((this.action.hashCode() * 31) + this.title.hashCode()) * 31;
        DiscoverCarouselButtonType discoverCarouselButtonType = this.style;
        return iHashCode + (discoverCarouselButtonType == null ? 0 : discoverCarouselButtonType.hashCode());
    }

    public String toString() {
        return "DiscoverCarouselButton(action=" + this.action + ", title=" + this.title + ", style=" + this.style + ')';
    }

    public DiscoverCarouselButton(DiscoverCarouselButtonAction action, String title, DiscoverCarouselButtonType discoverCarouselButtonType) {
        Intrinsics.checkNotNullParameter(action, "action");
        Intrinsics.checkNotNullParameter(title, "title");
        this.action = action;
        this.title = title;
        this.style = discoverCarouselButtonType;
    }

    public /* synthetic */ DiscoverCarouselButton(DiscoverCarouselButtonAction discoverCarouselButtonAction, String str, DiscoverCarouselButtonType discoverCarouselButtonType, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(discoverCarouselButtonAction, str, (i & 4) != 0 ? null : discoverCarouselButtonType);
    }

    public final DiscoverCarouselButtonAction getAction() {
        return this.action;
    }

    public final String getTitle() {
        return this.title;
    }

    public final DiscoverCarouselButtonType getStyle() {
        return this.style;
    }
}
