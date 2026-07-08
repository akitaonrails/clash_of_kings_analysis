package com.google.android.gms.internal.contextmanager;

import com.google.android.gms.common.internal.Preconditions;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzaz {
    private final zzda zza;

    public zzaz(zzda zzdaVar) {
        this.zza = (zzda) Preconditions.checkNotNull(zzdaVar);
    }

    public static zzaz zza(int i, int[] iArr) {
        Preconditions.checkArgument(iArr != null && iArr.length > 0);
        zzcw zzcwVarZza = zzda.zza();
        zzcwVarZza.zzc(zzcz.zzb(i));
        zzcwVarZza.zzb(3000L);
        if (iArr != null) {
            for (int i2 : iArr) {
                zzjv zzjvVarZzb = zzjv.zzb(i2);
                if (zzjvVarZzb == null) {
                    zzjvVarZzb = zzjv.UNKNOWN;
                }
                zzcwVarZza.zza(zzjvVarZzb);
            }
        }
        return new zzaz(zzcwVarZza.zzs());
    }

    public final zzda zzb() {
        return this.zza;
    }
}
