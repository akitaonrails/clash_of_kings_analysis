package com.google.android.gms.internal.cast;

import java.util.Iterator;
import java.util.Map;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzrp {
    zzrp() {
    }

    public static final int zza(int i, Object obj, Object obj2) {
        zzro zzroVar = (zzro) obj;
        if (zzroVar.isEmpty()) {
            return 0;
        }
        Iterator it = zzroVar.entrySet().iterator();
        if (!it.hasNext()) {
            return 0;
        }
        Map.Entry entry = (Map.Entry) it.next();
        entry.getKey();
        entry.getValue();
        throw null;
    }
}
