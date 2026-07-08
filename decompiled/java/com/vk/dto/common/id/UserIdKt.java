package com.vk.dto.common.id;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import kotlin.Deprecated;
import kotlin.Metadata;
import kotlin.ReplaceWith;
import kotlin.collections.CollectionsKt;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: UserId.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0010\b\n\u0000\n\u0002\u0010 \n\u0002\b\u0003\n\u0002\u0010\t\n\u0002\b\u0002\u001a\n\u0010\u0000\u001a\u00020\u0001*\u00020\u0001\u001a\n\u0010\u0002\u001a\u00020\u0003*\u00020\u0001\u001a\n\u0010\u0004\u001a\u00020\u0003*\u00020\u0001\u001a\n\u0010\u0005\u001a\u00020\u0003*\u00020\u0001\u001a\f\u0010\u0006\u001a\u00020\u0007*\u00020\u0001H\u0007\u001a\u0018\u0010\b\u001a\b\u0012\u0004\u0012\u00020\u00070\t*\b\u0012\u0004\u0012\u00020\u00010\tH\u0007\u001a\n\u0010\n\u001a\u00020\u0001*\u00020\u0001\u001a\f\u0010\u000b\u001a\u00020\u0001*\u00020\u0007H\u0007\u001a\n\u0010\f\u001a\u00020\u0001*\u00020\r\u001a\r\u0010\u000e\u001a\u00020\u0001*\u00020\u0001H\u0086\u0002¨\u0006\u000f"}, d2 = {"abs", "Lcom/vk/dto/common/id/UserId;", "isGroupId", "", "isReal", "isUserId", "legacyValue", "", "mapLegacyValues", "", "negative", "toLegacyUserId", "toUserId", "", "unaryMinus", "vkid_release"}, k = 2, mv = {1, 7, 1}, xi = 48)
public final class UserIdKt {
    public static final boolean isReal(UserId userId) {
        Intrinsics.checkNotNullParameter(userId, "<this>");
        return userId.getValue() != 0;
    }

    public static final UserId abs(UserId userId) {
        Intrinsics.checkNotNullParameter(userId, "<this>");
        return userId.copy(Math.abs(userId.getValue()));
    }

    public static final UserId negative(UserId userId) {
        Intrinsics.checkNotNullParameter(userId, "<this>");
        return userId.copy(-userId.getValue());
    }

    public static final UserId unaryMinus(UserId userId) {
        Intrinsics.checkNotNullParameter(userId, "<this>");
        return negative(userId);
    }

    public static final boolean isGroupId(UserId userId) {
        Intrinsics.checkNotNullParameter(userId, "<this>");
        return userId.getValue() < 0;
    }

    public static final boolean isUserId(UserId userId) {
        Intrinsics.checkNotNullParameter(userId, "<this>");
        return userId.getValue() > 0;
    }

    @Deprecated(message = "don't use it in new code", replaceWith = @ReplaceWith(expression = "UserId()", imports = {"com.vk.dto.common.id.UserId"}))
    public static final int legacyValue(UserId userId) {
        Intrinsics.checkNotNullParameter(userId, "<this>");
        return (int) userId.getValue();
    }

    @Deprecated(message = "don't use it in new code", replaceWith = @ReplaceWith(expression = "UserId()", imports = {"com.vk.dto.common.id.UserId"}))
    public static final List<Integer> mapLegacyValues(List<UserId> list) {
        Intrinsics.checkNotNullParameter(list, "<this>");
        List<UserId> list2 = list;
        ArrayList arrayList = new ArrayList(CollectionsKt.collectionSizeOrDefault(list2, 10));
        Iterator<T> it = list2.iterator();
        while (it.hasNext()) {
            arrayList.add(Integer.valueOf(legacyValue((UserId) it.next())));
        }
        return arrayList;
    }

    public static final UserId toUserId(long j) {
        return new UserId(j);
    }

    @Deprecated(message = "don't use it in new code", replaceWith = @ReplaceWith(expression = "toUserId()", imports = {"com.vk.dto.common.id"}))
    public static final UserId toLegacyUserId(int i) {
        return new UserId(i);
    }
}
