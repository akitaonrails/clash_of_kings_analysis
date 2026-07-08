package com.google.android.gms.internal.instantapps;

import java.util.Iterator;
import java.util.Map;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzds {
    zzds() {
    }

    public static final int zza(int i, Object obj, Object obj2) {
        zzdr zzdrVar = (zzdr) obj;
        if (zzdrVar.isEmpty()) {
            return 0;
        }
        Iterator it = zzdrVar.entrySet().iterator();
        if (!it.hasNext()) {
            return 0;
        }
        Map.Entry entry = (Map.Entry) it.next();
        entry.getKey();
        entry.getValue();
        throw null;
    }

    public static final Object zzb(Object obj, Object obj2) {
        zzdr zzdrVarZzb = (zzdr) obj;
        zzdr zzdrVar = (zzdr) obj2;
        if (!zzdrVar.isEmpty()) {
            if (!zzdrVarZzb.zze()) {
                zzdrVarZzb = zzdrVarZzb.zzb();
            }
            zzdrVarZzb.zzd(zzdrVar);
        }
        return zzdrVarZzb;
    }
}
