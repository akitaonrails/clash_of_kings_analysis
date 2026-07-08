package com.google.android.gms.internal.contextmanager;

import java.util.Iterator;
import java.util.Map;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzni {
    zzni() {
    }

    public static final int zza(int i, Object obj, Object obj2) {
        zznh zznhVar = (zznh) obj;
        if (zznhVar.isEmpty()) {
            return 0;
        }
        Iterator it = zznhVar.entrySet().iterator();
        if (!it.hasNext()) {
            return 0;
        }
        Map.Entry entry = (Map.Entry) it.next();
        entry.getKey();
        entry.getValue();
        throw null;
    }

    public static final Object zzb(Object obj, Object obj2) {
        zznh zznhVarZzb = (zznh) obj;
        zznh zznhVar = (zznh) obj2;
        if (!zznhVar.isEmpty()) {
            if (!zznhVarZzb.zze()) {
                zznhVarZzb = zznhVarZzb.zzb();
            }
            zznhVarZzb.zzd(zznhVar);
        }
        return zznhVarZzb;
    }
}
