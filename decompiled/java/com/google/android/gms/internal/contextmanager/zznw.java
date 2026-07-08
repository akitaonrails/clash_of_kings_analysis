package com.google.android.gms.internal.contextmanager;

import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentMap;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zznw {
    private static final zznw zza = new zznw();
    private final ConcurrentMap<Class<?>, zznz<?>> zzc = new ConcurrentHashMap();
    private final zzoa zzb = new zznf();

    private zznw() {
    }

    public static zznw zza() {
        return zza;
    }

    public final <T> zznz<T> zzb(Class<T> cls) {
        zzmn.zzf(cls, "messageType");
        zznz<T> zznzVarZza = (zznz) this.zzc.get(cls);
        if (zznzVarZza == null) {
            zznzVarZza = this.zzb.zza(cls);
            zzmn.zzf(cls, "messageType");
            zzmn.zzf(zznzVarZza, "schema");
            zznz<T> zznzVar = (zznz) this.zzc.putIfAbsent(cls, zznzVarZza);
            if (zznzVar != null) {
                return zznzVar;
            }
        }
        return zznzVarZza;
    }
}
