package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzdi extends zzlz<zzdj, zzdi> implements zzno {
    private zzdi() {
        super(zzdj.zza);
    }

    public final zzdi zza(zzld zzldVar) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzdj.zzj((zzdj) this.zza, zzldVar);
        return this;
    }

    public final zzdi zzb(String str) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzdj.zzh((zzdj) this.zza, str);
        return this;
    }

    public final zzdi zzc(String str) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzdj.zzi((zzdj) this.zza, str);
        return this;
    }

    /* synthetic */ zzdi(zzdh zzdhVar) {
        super(zzdj.zza);
    }
}
