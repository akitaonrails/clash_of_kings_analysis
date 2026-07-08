package com.google.android.gms.internal.cast;

import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentMap;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzsc {
    private static final zzsc zza = new zzsc();
    private final ConcurrentMap zzc = new ConcurrentHashMap();
    private final zzsg zzb = new zzrm();

    private zzsc() {
    }

    public static zzsc zza() {
        return zza;
    }

    public final zzsf zzb(Class cls) {
        zzqv.zzf(cls, "messageType");
        zzsf zzsfVarZza = (zzsf) this.zzc.get(cls);
        if (zzsfVarZza == null) {
            zzsfVarZza = this.zzb.zza(cls);
            zzqv.zzf(cls, "messageType");
            zzqv.zzf(zzsfVarZza, "schema");
            zzsf zzsfVar = (zzsf) this.zzc.putIfAbsent(cls, zzsfVarZza);
            if (zzsfVar != null) {
                return zzsfVar;
            }
        }
        return zzsfVarZza;
    }
}
