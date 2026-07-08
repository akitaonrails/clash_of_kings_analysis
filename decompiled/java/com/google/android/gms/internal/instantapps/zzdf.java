package com.google.android.gms.internal.instantapps;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
public class zzdf {
    private static final zzci zzb = zzci.zza();
    protected volatile zzdx zza;
    private volatile zzbw zzc;

    public boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (!(obj instanceof zzdf)) {
            return false;
        }
        zzdf zzdfVar = (zzdf) obj;
        zzdx zzdxVar = this.zza;
        zzdx zzdxVar2 = zzdfVar.zza;
        if (zzdxVar == null && zzdxVar2 == null) {
            return zzb().equals(zzdfVar.zzb());
        }
        if (zzdxVar != null && zzdxVar2 != null) {
            return zzdxVar.equals(zzdxVar2);
        }
        if (zzdxVar != null) {
            zzdfVar.zzc(zzdxVar.zzm());
            return zzdxVar.equals(zzdfVar.zza);
        }
        zzc(zzdxVar2.zzm());
        return this.zza.equals(zzdxVar2);
    }

    public int hashCode() {
        return 1;
    }

    public final int zza() {
        if (this.zzc != null) {
            return ((zzbu) this.zzc).zza.length;
        }
        if (this.zza != null) {
            return this.zza.zzj();
        }
        return 0;
    }

    public final zzbw zzb() {
        if (this.zzc != null) {
            return this.zzc;
        }
        synchronized (this) {
            if (this.zzc != null) {
                return this.zzc;
            }
            if (this.zza == null) {
                this.zzc = zzbw.zzb;
            } else {
                this.zzc = this.zza.zzh();
            }
            return this.zzc;
        }
    }

    protected final void zzc(zzdx zzdxVar) {
        if (this.zza != null) {
            return;
        }
        synchronized (this) {
            if (this.zza == null) {
                try {
                    this.zza = zzdxVar;
                    this.zzc = zzbw.zzb;
                } catch (zzdc unused) {
                    this.zza = zzdxVar;
                    this.zzc = zzbw.zzb;
                }
            }
        }
    }
}
