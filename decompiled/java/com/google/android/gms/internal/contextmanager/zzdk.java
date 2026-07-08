package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzdk extends zzlz<zzdo, zzdk> implements zzno {
    private zzdk() {
        super(zzdo.zza);
    }

    public final zzdk zza(zzdj zzdjVar) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzdo.zze((zzdo) this.zza, zzdjVar);
        return this;
    }

    public final zzdk zzb(long j) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzdo.zzd((zzdo) this.zza, 3000L);
        return this;
    }

    public final zzdk zzc(zzdn zzdnVar) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzdo.zzc((zzdo) this.zza, zzdnVar);
        return this;
    }

    /* synthetic */ zzdk(zzdh zzdhVar) {
        super(zzdo.zza);
    }
}
