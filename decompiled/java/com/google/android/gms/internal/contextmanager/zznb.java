package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
abstract class zznb {
    private static final zznb zza;
    private static final zznb zzb;

    static {
        zzmy zzmyVar = null;
        zza = new zzmz(zzmyVar);
        zzb = new zzna(zzmyVar);
    }

    /* synthetic */ zznb(zzmy zzmyVar) {
    }

    static zznb zzc() {
        return zza;
    }

    static zznb zzd() {
        return zzb;
    }

    abstract void zza(Object obj, long j);

    abstract <L> void zzb(Object obj, Object obj2, long j);
}
