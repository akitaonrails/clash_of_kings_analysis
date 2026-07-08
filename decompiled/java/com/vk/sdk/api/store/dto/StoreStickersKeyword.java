package com.vk.sdk.api.store.dto;

import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: StoreStickersKeyword.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000.\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010 \n\u0002\u0010\u000e\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\r\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B=\u0012\f\u0010\u0002\u001a\b\u0012\u0004\u0012\u00020\u00040\u0003\u0012\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u0001\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0001\u0012\u0010\b\u0002\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0003¢\u0006\u0002\u0010\tJ\u000f\u0010\u0010\u001a\b\u0012\u0004\u0012\u00020\u00040\u0003HÆ\u0003J\u000b\u0010\u0011\u001a\u0004\u0018\u00010\u0001HÆ\u0003J\u000b\u0010\u0012\u001a\u0004\u0018\u00010\u0001HÆ\u0003J\u0011\u0010\u0013\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0003HÆ\u0003JC\u0010\u0014\u001a\u00020\u00002\u000e\b\u0002\u0010\u0002\u001a\b\u0012\u0004\u0012\u00020\u00040\u00032\n\b\u0002\u0010\u0005\u001a\u0004\u0018\u00010\u00012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00012\u0010\b\u0002\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u0003HÆ\u0001J\u0013\u0010\u0015\u001a\u00020\u00162\b\u0010\u0017\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0018\u001a\u00020\u0019HÖ\u0001J\t\u0010\u001a\u001a\u00020\u0004HÖ\u0001R\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00018\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000bR\u001e\u0010\u0007\u001a\n\u0012\u0004\u0012\u00020\b\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u0018\u0010\u0005\u001a\u0004\u0018\u00010\u00018\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000bR\u001c\u0010\u0002\u001a\b\u0012\u0004\u0012\u00020\u00040\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\r¨\u0006\u001b"}, d2 = {"Lcom/vk/sdk/api/store/dto/StoreStickersKeyword;", "", "words", "", "", "userStickers", "promotedStickers", "stickers", "Lcom/vk/sdk/api/store/dto/StoreStickersKeywordSticker;", "(Ljava/util/List;Ljava/lang/Object;Ljava/lang/Object;Ljava/util/List;)V", "getPromotedStickers", "()Ljava/lang/Object;", "getStickers", "()Ljava/util/List;", "getUserStickers", "getWords", "component1", "component2", "component3", "component4", "copy", "equals", "", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class StoreStickersKeyword {

    @SerializedName("promoted_stickers")
    private final Object promotedStickers;

    @SerializedName("stickers")
    private final List<StoreStickersKeywordSticker> stickers;

    @SerializedName("user_stickers")
    private final Object userStickers;

    @SerializedName("words")
    private final List<String> words;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ StoreStickersKeyword copy$default(StoreStickersKeyword storeStickersKeyword, List list, Object obj, Object obj2, List list2, int i, Object obj3) {
        if ((i & 1) != 0) {
            list = storeStickersKeyword.words;
        }
        if ((i & 2) != 0) {
            obj = storeStickersKeyword.userStickers;
        }
        if ((i & 4) != 0) {
            obj2 = storeStickersKeyword.promotedStickers;
        }
        if ((i & 8) != 0) {
            list2 = storeStickersKeyword.stickers;
        }
        return storeStickersKeyword.copy(list, obj, obj2, list2);
    }

    public final List<String> component1() {
        return this.words;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Object getUserStickers() {
        return this.userStickers;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Object getPromotedStickers() {
        return this.promotedStickers;
    }

    public final List<StoreStickersKeywordSticker> component4() {
        return this.stickers;
    }

    public final StoreStickersKeyword copy(List<String> words, Object userStickers, Object promotedStickers, List<StoreStickersKeywordSticker> stickers) {
        Intrinsics.checkNotNullParameter(words, "words");
        return new StoreStickersKeyword(words, userStickers, promotedStickers, stickers);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof StoreStickersKeyword)) {
            return false;
        }
        StoreStickersKeyword storeStickersKeyword = (StoreStickersKeyword) other;
        return Intrinsics.areEqual(this.words, storeStickersKeyword.words) && Intrinsics.areEqual(this.userStickers, storeStickersKeyword.userStickers) && Intrinsics.areEqual(this.promotedStickers, storeStickersKeyword.promotedStickers) && Intrinsics.areEqual(this.stickers, storeStickersKeyword.stickers);
    }

    public int hashCode() {
        int iHashCode = this.words.hashCode() * 31;
        Object obj = this.userStickers;
        int iHashCode2 = (iHashCode + (obj == null ? 0 : obj.hashCode())) * 31;
        Object obj2 = this.promotedStickers;
        int iHashCode3 = (iHashCode2 + (obj2 == null ? 0 : obj2.hashCode())) * 31;
        List<StoreStickersKeywordSticker> list = this.stickers;
        return iHashCode3 + (list != null ? list.hashCode() : 0);
    }

    public String toString() {
        return "StoreStickersKeyword(words=" + this.words + ", userStickers=" + this.userStickers + ", promotedStickers=" + this.promotedStickers + ", stickers=" + this.stickers + ')';
    }

    public StoreStickersKeyword(List<String> words, Object obj, Object obj2, List<StoreStickersKeywordSticker> list) {
        Intrinsics.checkNotNullParameter(words, "words");
        this.words = words;
        this.userStickers = obj;
        this.promotedStickers = obj2;
        this.stickers = list;
    }

    public /* synthetic */ StoreStickersKeyword(List list, Object obj, Object obj2, List list2, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(list, (i & 2) != 0 ? null : obj, (i & 4) != 0 ? null : obj2, (i & 8) != 0 ? null : list2);
    }

    public final List<String> getWords() {
        return this.words;
    }

    public final Object getUserStickers() {
        return this.userStickers;
    }

    public final Object getPromotedStickers() {
        return this.promotedStickers;
    }

    public final List<StoreStickersKeywordSticker> getStickers() {
        return this.stickers;
    }
}
