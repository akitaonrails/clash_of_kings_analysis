package com.vk.sdk.api.base.dto;

import com.elex.timeline.view.ImagePagerActivity;
import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: BaseGradientPoint.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\u0007\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B\u0015\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005¢\u0006\u0002\u0010\u0006J\t\u0010\u000b\u001a\u00020\u0003HÆ\u0003J\t\u0010\f\u001a\u00020\u0005HÆ\u0003J\u001d\u0010\r\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u0005HÆ\u0001J\u0013\u0010\u000e\u001a\u00020\u000f2\b\u0010\u0010\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0011\u001a\u00020\u0012HÖ\u0001J\t\u0010\u0013\u001a\u00020\u0003HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0007\u0010\bR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\n¨\u0006\u0014"}, d2 = {"Lcom/vk/sdk/api/base/dto/BaseGradientPoint;", "", "color", "", ImagePagerActivity.INTENT_POSITION, "", "(Ljava/lang/String;F)V", "getColor", "()Ljava/lang/String;", "getPosition", "()F", "component1", "component2", "copy", "equals", "", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class BaseGradientPoint {

    @SerializedName("color")
    private final String color;

    @SerializedName(ImagePagerActivity.INTENT_POSITION)
    private final float position;

    public static /* synthetic */ BaseGradientPoint copy$default(BaseGradientPoint baseGradientPoint, String str, float f, int i, Object obj) {
        if ((i & 1) != 0) {
            str = baseGradientPoint.color;
        }
        if ((i & 2) != 0) {
            f = baseGradientPoint.position;
        }
        return baseGradientPoint.copy(str, f);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getColor() {
        return this.color;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final float getPosition() {
        return this.position;
    }

    public final BaseGradientPoint copy(String color, float position) {
        Intrinsics.checkNotNullParameter(color, "color");
        return new BaseGradientPoint(color, position);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof BaseGradientPoint)) {
            return false;
        }
        BaseGradientPoint baseGradientPoint = (BaseGradientPoint) other;
        return Intrinsics.areEqual(this.color, baseGradientPoint.color) && Float.compare(this.position, baseGradientPoint.position) == 0;
    }

    public int hashCode() {
        return (this.color.hashCode() * 31) + Float.floatToIntBits(this.position);
    }

    public String toString() {
        return "BaseGradientPoint(color=" + this.color + ", position=" + this.position + ')';
    }

    public BaseGradientPoint(String color, float f) {
        Intrinsics.checkNotNullParameter(color, "color");
        this.color = color;
        this.position = f;
    }

    public final String getColor() {
        return this.color;
    }

    public final float getPosition() {
        return this.position;
    }
}
