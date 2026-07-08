package com.google.android.gms.internal.wearable;

import java.util.Iterator;
import java.util.Map;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzcx {
    zzcx() {
    }

    public static final int zza(int i, Object obj, Object obj2) {
        zzcw zzcwVar = (zzcw) obj;
        if (zzcwVar.isEmpty()) {
            return 0;
        }
        Iterator it = zzcwVar.entrySet().iterator();
        if (!it.hasNext()) {
            return 0;
        }
        Map.Entry entry = (Map.Entry) it.next();
        entry.getKey();
        entry.getValue();
        throw null;
    }

    public static final Object zzb(Object obj, Object obj2) {
        zzcw zzcwVarZzb = (zzcw) obj;
        zzcw zzcwVar = (zzcw) obj2;
        if (!zzcwVar.isEmpty()) {
            if (!zzcwVarZzb.zze()) {
                zzcwVarZzb = zzcwVarZzb.zzb();
            }
            zzcwVarZzb.zzd(zzcwVar);
        }
        return zzcwVarZzb;
    }
}
