package com.google.android.gms.internal.instantapps;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
abstract class zzdl {
    private static final zzdl zza;
    private static final zzdl zzb;

    static {
        zzdi zzdiVar = null;
        zza = new zzdj(zzdiVar);
        zzb = new zzdk(zzdiVar);
    }

    /* synthetic */ zzdl(zzdi zzdiVar) {
    }

    static zzdl zzc() {
        return zza;
    }

    static zzdl zzd() {
        return zzb;
    }

    abstract void zza(Object obj, long j);

    abstract <L> void zzb(Object obj, Object obj2, long j);
}
