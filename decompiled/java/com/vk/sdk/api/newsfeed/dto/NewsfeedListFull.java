package com.vk.sdk.api.newsfeed.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: NewsfeedListFull.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000,\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010 \n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0011\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B;\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t¢\u0006\u0002\u0010\nJ\u000b\u0010\u0014\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0011\u0010\u0015\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u0005HÆ\u0003J\u0010\u0010\u0016\u001a\u0004\u0018\u00010\u0006HÆ\u0003¢\u0006\u0002\u0010\fJ\u000b\u0010\u0017\u001a\u0004\u0018\u00010\tHÆ\u0003JD\u0010\u0018\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u00052\n\b\u0002\u0010\u0007\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\tHÆ\u0001¢\u0006\u0002\u0010\u0019J\u0013\u0010\u001a\u001a\u00020\u001b2\b\u0010\u001c\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001d\u001a\u00020\u0006HÖ\u0001J\t\u0010\u001e\u001a\u00020\tHÖ\u0001R\u001a\u0010\u0007\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\r\u001a\u0004\b\u000b\u0010\fR\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000fR\u001e\u0010\u0004\u001a\n\u0012\u0004\u0012\u00020\u0006\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u0011R\u0018\u0010\b\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0012\u0010\u0013¨\u0006\u001f"}, d2 = {"Lcom/vk/sdk/api/newsfeed/dto/NewsfeedListFull;", "", "noReposts", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "sourceIds", "", "", "id", "title", "", "(Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/util/List;Ljava/lang/Integer;Ljava/lang/String;)V", "getId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getNoReposts", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getSourceIds", "()Ljava/util/List;", "getTitle", "()Ljava/lang/String;", "component1", "component2", "component3", "component4", "copy", "(Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/util/List;Ljava/lang/Integer;Ljava/lang/String;)Lcom/vk/sdk/api/newsfeed/dto/NewsfeedListFull;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class NewsfeedListFull {

    @SerializedName("id")
    private final Integer id;

    @SerializedName("no_reposts")
    private final BaseBoolInt noReposts;

    @SerializedName("source_ids")
    private final List<Integer> sourceIds;

    @SerializedName("title")
    private final String title;

    public NewsfeedListFull() {
        this(null, null, null, null, 15, null);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ NewsfeedListFull copy$default(NewsfeedListFull newsfeedListFull, BaseBoolInt baseBoolInt, List list, Integer num, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            baseBoolInt = newsfeedListFull.noReposts;
        }
        if ((i & 2) != 0) {
            list = newsfeedListFull.sourceIds;
        }
        if ((i & 4) != 0) {
            num = newsfeedListFull.id;
        }
        if ((i & 8) != 0) {
            str = newsfeedListFull.title;
        }
        return newsfeedListFull.copy(baseBoolInt, list, num, str);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final BaseBoolInt getNoReposts() {
        return this.noReposts;
    }

    public final List<Integer> component2() {
        return this.sourceIds;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    public final NewsfeedListFull copy(BaseBoolInt noReposts, List<Integer> sourceIds, Integer id, String title) {
        return new NewsfeedListFull(noReposts, sourceIds, id, title);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof NewsfeedListFull)) {
            return false;
        }
        NewsfeedListFull newsfeedListFull = (NewsfeedListFull) other;
        return this.noReposts == newsfeedListFull.noReposts && Intrinsics.areEqual(this.sourceIds, newsfeedListFull.sourceIds) && Intrinsics.areEqual(this.id, newsfeedListFull.id) && Intrinsics.areEqual(this.title, newsfeedListFull.title);
    }

    public int hashCode() {
        BaseBoolInt baseBoolInt = this.noReposts;
        int iHashCode = (baseBoolInt == null ? 0 : baseBoolInt.hashCode()) * 31;
        List<Integer> list = this.sourceIds;
        int iHashCode2 = (iHashCode + (list == null ? 0 : list.hashCode())) * 31;
        Integer num = this.id;
        int iHashCode3 = (iHashCode2 + (num == null ? 0 : num.hashCode())) * 31;
        String str = this.title;
        return iHashCode3 + (str != null ? str.hashCode() : 0);
    }

    public String toString() {
        return "NewsfeedListFull(noReposts=" + this.noReposts + ", sourceIds=" + this.sourceIds + ", id=" + this.id + ", title=" + this.title + ')';
    }

    public NewsfeedListFull(BaseBoolInt baseBoolInt, List<Integer> list, Integer num, String str) {
        this.noReposts = baseBoolInt;
        this.sourceIds = list;
        this.id = num;
        this.title = str;
    }

    public /* synthetic */ NewsfeedListFull(BaseBoolInt baseBoolInt, List list, Integer num, String str, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : baseBoolInt, (i & 2) != 0 ? null : list, (i & 4) != 0 ? null : num, (i & 8) != 0 ? null : str);
    }

    public final BaseBoolInt getNoReposts() {
        return this.noReposts;
    }

    public final List<Integer> getSourceIds() {
        return this.sourceIds;
    }

    public final Integer getId() {
        return this.id;
    }

    public final String getTitle() {
        return this.title;
    }
}
