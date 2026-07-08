package com.google.android.gms.internal.wearable;

import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentMap;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzdk {
    private static final zzdk zza = new zzdk();
    private final ConcurrentMap zzc = new ConcurrentHashMap();
    private final zzdo zzb = new zzcu();

    private zzdk() {
    }

    public static zzdk zza() {
        return zza;
    }

    public final zzdn zzb(Class cls) {
        zzcd.zzf(cls, "messageType");
        zzdn zzdnVarZza = (zzdn) this.zzc.get(cls);
        if (zzdnVarZza == null) {
            zzdnVarZza = this.zzb.zza(cls);
            zzcd.zzf(cls, "messageType");
            zzcd.zzf(zzdnVarZza, "schema");
            zzdn zzdnVar = (zzdn) this.zzc.putIfAbsent(cls, zzdnVarZza);
            if (zzdnVar != null) {
                return zzdnVar;
            }
        }
        return zzdnVarZza;
    }
}
