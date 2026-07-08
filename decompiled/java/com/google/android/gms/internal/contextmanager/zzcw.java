package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzcw extends zzlz<zzda, zzcw> implements zzno {
    private zzcw() {
        super(zzda.zze);
    }

    public final zzcw zza(zzjv zzjvVar) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzda.zze((zzda) this.zza, zzjvVar);
        return this;
    }

    public final zzcw zzb(long j) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzda.zzd((zzda) this.zza, 3000L);
        return this;
    }

    public final zzcw zzc(zzcz zzczVar) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzda.zzc((zzda) this.zza, zzczVar);
        return this;
    }

    /* synthetic */ zzcw(zzcv zzcvVar) {
        super(zzda.zze);
    }
}
