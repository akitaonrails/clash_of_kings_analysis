package com.google.android.gms.awareness.fence;

import com.google.android.gms.common.internal.Preconditions;
import com.google.android.gms.common.internal.safeparcel.AbstractSafeParcelable;
import com.google.android.gms.internal.contextmanager.zzbm;
import java.util.Collection;
import java.util.Iterator;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes3.dex */
public abstract class FenceQueryRequest extends AbstractSafeParcelable {
    protected FenceQueryRequest() {
    }

    public static FenceQueryRequest all() {
        return new zzbm();
    }

    public static FenceQueryRequest forFences(Collection<String> collection) {
        Preconditions.checkNotNull(collection);
        Iterator<String> it = collection.iterator();
        while (it.hasNext()) {
            Preconditions.checkNotEmpty(it.next());
        }
        return new zzbm(collection);
    }

    public static FenceQueryRequest forFences(String... strArr) {
        Preconditions.checkNotNull(strArr);
        for (String str : strArr) {
            Preconditions.checkNotEmpty(str);
        }
        return new zzbm(strArr);
    }
}
