package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.common.internal.Preconditions;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzbz {
    private final zzhn zza;

    public zzbz(zzhn zzhnVar) {
        this.zza = (zzhn) Preconditions.checkNotNull(zzhnVar);
    }

    public static zzbz zza(long j, long j2) {
        return new zzbz(zzd(zzhm.AROUND_SUNRISE, j, j2));
    }

    public static zzbz zzb(long j, long j2) {
        return new zzbz(zzd(zzhm.AROUND_SUNSET, j, j2));
    }

    private static zzhn zzd(zzhm zzhmVar, long j, long j2) {
        Preconditions.checkArgument(j2 > j);
        Preconditions.checkArgument(Math.abs(j) <= 86400000);
        Preconditions.checkArgument(Math.abs(j2) <= 86400000);
        zzhj zzhjVarZza = zzhn.zza();
        zzhjVarZza.zzc(zzhmVar);
        zzhjVarZza.zza(j);
        zzhjVarZza.zzb(j2);
        return zzhjVarZza.zzs();
    }

    public final zzhn zzc() {
        return this.zza;
    }
}
