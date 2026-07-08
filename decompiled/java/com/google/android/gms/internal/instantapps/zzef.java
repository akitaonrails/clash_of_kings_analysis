package com.google.android.gms.internal.instantapps;

import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentMap;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzef {
    private static final zzef zza = new zzef();
    private final ConcurrentMap<Class<?>, zzei<?>> zzc = new ConcurrentHashMap();
    private final zzej zzb = new zzdp();

    private zzef() {
    }

    public static zzef zza() {
        return zza;
    }

    public final <T> zzei<T> zzb(Class<T> cls) {
        zzda.zzf(cls, "messageType");
        zzei<T> zzeiVarZza = (zzei) this.zzc.get(cls);
        if (zzeiVarZza == null) {
            zzeiVarZza = this.zzb.zza(cls);
            zzda.zzf(cls, "messageType");
            zzda.zzf(zzeiVarZza, "schema");
            zzei<T> zzeiVar = (zzei) this.zzc.putIfAbsent(cls, zzeiVarZza);
            if (zzeiVar != null) {
                return zzeiVar;
            }
        }
        return zzeiVarZza;
    }
}
