package com.google.android.gms.internal.measurement;

/* JADX INFO: compiled from: com.google.android.gms:play-services-measurement-base@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
abstract class zzla {
    private static final zzla zza = new zzkw(null);
    private static final zzla zzb = new zzky(0 == true ? 1 : 0);

    /* synthetic */ zzla(zzkz zzkzVar) {
    }

    static zzla zzc() {
        return zza;
    }

    static zzla zzd() {
        return zzb;
    }

    abstract void zza(Object obj, long j);

    abstract void zzb(Object obj, Object obj2, long j);
}
