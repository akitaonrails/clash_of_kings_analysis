package com.vk.sdk.api.store.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;

/* JADX INFO: compiled from: StoreStickersKeywordSticker.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000 \n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u0015\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003¢\u0006\u0002\u0010\u0005J\t\u0010\t\u001a\u00020\u0003HÆ\u0003J\t\u0010\n\u001a\u00020\u0003HÆ\u0003J\u001d\u0010\u000b\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u0003HÆ\u0001J\u0013\u0010\f\u001a\u00020\r2\b\u0010\u000e\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u000f\u001a\u00020\u0003HÖ\u0001J\t\u0010\u0010\u001a\u00020\u0011HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0006\u0010\u0007R\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\b\u0010\u0007¨\u0006\u0012"}, d2 = {"Lcom/vk/sdk/api/store/dto/StoreStickersKeywordSticker;", "", "packId", "", "stickerId", "(II)V", "getPackId", "()I", "getStickerId", "component1", "component2", "copy", "equals", "", "other", "hashCode", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class StoreStickersKeywordSticker {

    @SerializedName("pack_id")
    private final int packId;

    @SerializedName("sticker_id")
    private final int stickerId;

    public static /* synthetic */ StoreStickersKeywordSticker copy$default(StoreStickersKeywordSticker storeStickersKeywordSticker, int i, int i2, int i3, Object obj) {
        if ((i3 & 1) != 0) {
            i = storeStickersKeywordSticker.packId;
        }
        if ((i3 & 2) != 0) {
            i2 = storeStickersKeywordSticker.stickerId;
        }
        return storeStickersKeywordSticker.copy(i, i2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getPackId() {
        return this.packId;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getStickerId() {
        return this.stickerId;
    }

    public final StoreStickersKeywordSticker copy(int packId, int stickerId) {
        return new StoreStickersKeywordSticker(packId, stickerId);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof StoreStickersKeywordSticker)) {
            return false;
        }
        StoreStickersKeywordSticker storeStickersKeywordSticker = (StoreStickersKeywordSticker) other;
        return this.packId == storeStickersKeywordSticker.packId && this.stickerId == storeStickersKeywordSticker.stickerId;
    }

    public int hashCode() {
        return (this.packId * 31) + this.stickerId;
    }

    public String toString() {
        return "StoreStickersKeywordSticker(packId=" + this.packId + ", stickerId=" + this.stickerId + ')';
    }

    public StoreStickersKeywordSticker(int i, int i2) {
        this.packId = i;
        this.stickerId = i2;
    }

    public final int getPackId() {
        return this.packId;
    }

    public final int getStickerId() {
        return this.stickerId;
    }
}
