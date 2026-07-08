package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzhv extends zzlz<zzhz, zzhv> implements zzno {
    private zzhv() {
        super(zzhz.zza);
    }

    public final zzhv zza(long j) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzhz.zzg((zzhz) this.zza, j);
        return this;
    }

    public final zzhv zzb(long j) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzhz.zzh((zzhz) this.zza, j);
        return this;
    }

    public final zzhv zzc(String str) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzhz.zze((zzhz) this.zza, str);
        return this;
    }

    public final zzhv zzd(zzhy zzhyVar) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzhz.zzc((zzhz) this.zza, zzhyVar);
        return this;
    }

    public final zzhv zze(boolean z) {
        if (this.zzb) {
            zzv();
            this.zzb = false;
        }
        zzhz.zzd((zzhz) this.zza, z);
        return this;
    }

    /* synthetic */ zzhv(zzhu zzhuVar) {
        super(zzhz.zza);
    }
}
