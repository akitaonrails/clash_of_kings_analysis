package com.vk.sdk.api.discover.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: DiscoverCarouselButtonAction.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00004\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u000f\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B1\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t¢\u0006\u0002\u0010\nJ\t\u0010\u0013\u001a\u00020\u0003HÆ\u0003J\u000b\u0010\u0014\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u000b\u0010\u0015\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u0010\u0016\u001a\u0004\u0018\u00010\tHÆ\u0003J7\u0010\u0017\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\tHÆ\u0001J\u0013\u0010\u0018\u001a\u00020\u00192\b\u0010\u001a\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001b\u001a\u00020\u001cHÖ\u0001J\t\u0010\u001d\u001a\u00020\tHÖ\u0001R\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\u000eR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010R\u0018\u0010\b\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u0012¨\u0006\u001e"}, d2 = {"Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButtonAction;", "", "type", "Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButtonActionType;", "context", "Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButtonContext;", "target", "Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButtonActionTarget;", "url", "", "(Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButtonActionType;Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButtonContext;Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButtonActionTarget;Ljava/lang/String;)V", "getContext", "()Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButtonContext;", "getTarget", "()Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButtonActionTarget;", "getType", "()Lcom/vk/sdk/api/discover/dto/DiscoverCarouselButtonActionType;", "getUrl", "()Ljava/lang/String;", "component1", "component2", "component3", "component4", "copy", "equals", "", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class DiscoverCarouselButtonAction {

    @SerializedName("context")
    private final DiscoverCarouselButtonContext context;

    @SerializedName("target")
    private final DiscoverCarouselButtonActionTarget target;

    @SerializedName("type")
    private final DiscoverCarouselButtonActionType type;

    @SerializedName("url")
    private final String url;

    public static /* synthetic */ DiscoverCarouselButtonAction copy$default(DiscoverCarouselButtonAction discoverCarouselButtonAction, DiscoverCarouselButtonActionType discoverCarouselButtonActionType, DiscoverCarouselButtonContext discoverCarouselButtonContext, DiscoverCarouselButtonActionTarget discoverCarouselButtonActionTarget, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            discoverCarouselButtonActionType = discoverCarouselButtonAction.type;
        }
        if ((i & 2) != 0) {
            discoverCarouselButtonContext = discoverCarouselButtonAction.context;
        }
        if ((i & 4) != 0) {
            discoverCarouselButtonActionTarget = discoverCarouselButtonAction.target;
        }
        if ((i & 8) != 0) {
            str = discoverCarouselButtonAction.url;
        }
        return discoverCarouselButtonAction.copy(discoverCarouselButtonActionType, discoverCarouselButtonContext, discoverCarouselButtonActionTarget, str);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final DiscoverCarouselButtonActionType getType() {
        return this.type;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final DiscoverCarouselButtonContext getContext() {
        return this.context;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final DiscoverCarouselButtonActionTarget getTarget() {
        return this.target;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getUrl() {
        return this.url;
    }

    public final DiscoverCarouselButtonAction copy(DiscoverCarouselButtonActionType type, DiscoverCarouselButtonContext context, DiscoverCarouselButtonActionTarget target, String url) {
        Intrinsics.checkNotNullParameter(type, "type");
        return new DiscoverCarouselButtonAction(type, context, target, url);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof DiscoverCarouselButtonAction)) {
            return false;
        }
        DiscoverCarouselButtonAction discoverCarouselButtonAction = (DiscoverCarouselButtonAction) other;
        return this.type == discoverCarouselButtonAction.type && Intrinsics.areEqual(this.context, discoverCarouselButtonAction.context) && this.target == discoverCarouselButtonAction.target && Intrinsics.areEqual(this.url, discoverCarouselButtonAction.url);
    }

    public int hashCode() {
        int iHashCode = this.type.hashCode() * 31;
        DiscoverCarouselButtonContext discoverCarouselButtonContext = this.context;
        int iHashCode2 = (iHashCode + (discoverCarouselButtonContext == null ? 0 : discoverCarouselButtonContext.hashCode())) * 31;
        DiscoverCarouselButtonActionTarget discoverCarouselButtonActionTarget = this.target;
        int iHashCode3 = (iHashCode2 + (discoverCarouselButtonActionTarget == null ? 0 : discoverCarouselButtonActionTarget.hashCode())) * 31;
        String str = this.url;
        return iHashCode3 + (str != null ? str.hashCode() : 0);
    }

    public String toString() {
        return "DiscoverCarouselButtonAction(type=" + this.type + ", context=" + this.context + ", target=" + this.target + ", url=" + this.url + ')';
    }

    public DiscoverCarouselButtonAction(DiscoverCarouselButtonActionType type, DiscoverCarouselButtonContext discoverCarouselButtonContext, DiscoverCarouselButtonActionTarget discoverCarouselButtonActionTarget, String str) {
        Intrinsics.checkNotNullParameter(type, "type");
        this.type = type;
        this.context = discoverCarouselButtonContext;
        this.target = discoverCarouselButtonActionTarget;
        this.url = str;
    }

    public /* synthetic */ DiscoverCarouselButtonAction(DiscoverCarouselButtonActionType discoverCarouselButtonActionType, DiscoverCarouselButtonContext discoverCarouselButtonContext, DiscoverCarouselButtonActionTarget discoverCarouselButtonActionTarget, String str, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(discoverCarouselButtonActionType, (i & 2) != 0 ? null : discoverCarouselButtonContext, (i & 4) != 0 ? null : discoverCarouselButtonActionTarget, (i & 8) != 0 ? null : str);
    }

    public final DiscoverCarouselButtonActionType getType() {
        return this.type;
    }

    public final DiscoverCarouselButtonContext getContext() {
        return this.context;
    }

    public final DiscoverCarouselButtonActionTarget getTarget() {
        return this.target;
    }

    public final String getUrl() {
        return this.url;
    }
}
