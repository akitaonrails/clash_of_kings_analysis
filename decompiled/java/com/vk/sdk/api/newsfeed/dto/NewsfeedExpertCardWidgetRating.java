package com.vk.sdk.api.newsfeed.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: NewsfeedExpertCardWidgetRating.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000$\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u0007\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u000e\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u001d\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0006J\u0010\u0010\r\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u000bJ\u0010\u0010\u000e\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\bJ&\u0010\u000f\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\u0010J\u0013\u0010\u0011\u001a\u00020\u00052\b\u0010\u0012\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0013\u001a\u00020\u0014HÖ\u0001J\t\u0010\u0015\u001a\u00020\u0016HÖ\u0001R\u001a\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\t\u001a\u0004\b\u0007\u0010\bR\u001a\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\f\u001a\u0004\b\n\u0010\u000b¨\u0006\u0017"}, d2 = {"Lcom/vk/sdk/api/newsfeed/dto/NewsfeedExpertCardWidgetRating;", "", "value", "", "highlighted", "", "(Ljava/lang/Float;Ljava/lang/Boolean;)V", "getHighlighted", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getValue", "()Ljava/lang/Float;", "Ljava/lang/Float;", "component1", "component2", "copy", "(Ljava/lang/Float;Ljava/lang/Boolean;)Lcom/vk/sdk/api/newsfeed/dto/NewsfeedExpertCardWidgetRating;", "equals", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class NewsfeedExpertCardWidgetRating {

    @SerializedName("highlighted")
    private final Boolean highlighted;

    @SerializedName("value")
    private final Float value;

    /* JADX WARN: Multi-variable type inference failed */
    public NewsfeedExpertCardWidgetRating() {
        this(null, 0 == true ? 1 : 0, 3, 0 == true ? 1 : 0);
    }

    public static /* synthetic */ NewsfeedExpertCardWidgetRating copy$default(NewsfeedExpertCardWidgetRating newsfeedExpertCardWidgetRating, Float f, Boolean bool, int i, Object obj) {
        if ((i & 1) != 0) {
            f = newsfeedExpertCardWidgetRating.value;
        }
        if ((i & 2) != 0) {
            bool = newsfeedExpertCardWidgetRating.highlighted;
        }
        return newsfeedExpertCardWidgetRating.copy(f, bool);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Float getValue() {
        return this.value;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Boolean getHighlighted() {
        return this.highlighted;
    }

    public final NewsfeedExpertCardWidgetRating copy(Float value, Boolean highlighted) {
        return new NewsfeedExpertCardWidgetRating(value, highlighted);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof NewsfeedExpertCardWidgetRating)) {
            return false;
        }
        NewsfeedExpertCardWidgetRating newsfeedExpertCardWidgetRating = (NewsfeedExpertCardWidgetRating) other;
        return Intrinsics.areEqual((Object) this.value, (Object) newsfeedExpertCardWidgetRating.value) && Intrinsics.areEqual(this.highlighted, newsfeedExpertCardWidgetRating.highlighted);
    }

    public int hashCode() {
        Float f = this.value;
        int iHashCode = (f == null ? 0 : f.hashCode()) * 31;
        Boolean bool = this.highlighted;
        return iHashCode + (bool != null ? bool.hashCode() : 0);
    }

    public String toString() {
        return "NewsfeedExpertCardWidgetRating(value=" + this.value + ", highlighted=" + this.highlighted + ')';
    }

    public NewsfeedExpertCardWidgetRating(Float f, Boolean bool) {
        this.value = f;
        this.highlighted = bool;
    }

    public /* synthetic */ NewsfeedExpertCardWidgetRating(Float f, Boolean bool, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : f, (i & 2) != 0 ? null : bool);
    }

    public final Float getValue() {
        return this.value;
    }

    public final Boolean getHighlighted() {
        return this.highlighted;
    }
}
