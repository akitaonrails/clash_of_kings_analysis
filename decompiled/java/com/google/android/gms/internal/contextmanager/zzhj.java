package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzhj extends zzlz<zzhn, zzhj> implements zzno {
    private zzhj() {
        super(zzhn.zza);
    }

    public final zzhj zza(long j) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzhn.zzd((zzhn) this.zza, j);
        return this;
    }

    public final zzhj zzb(long j) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzhn.zze((zzhn) this.zza, j);
        return this;
    }

    public final zzhj zzc(zzhm zzhmVar) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzhn.zzc((zzhn) this.zza, zzhmVar);
        return this;
    }

    /* synthetic */ zzhj(zzhi zzhiVar) {
        super(zzhn.zza);
    }
}
