package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public class zzmv {
    private static final zzlp zzb = zzlp.zza();
    protected volatile zznn zza;
    private volatile zzld zzc;

    public boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (!(obj instanceof zzmv)) {
            return false;
        }
        zzmv zzmvVar = (zzmv) obj;
        zznn zznnVar = this.zza;
        zznn zznnVar2 = zzmvVar.zza;
        if (zznnVar == null && zznnVar2 == null) {
            return zzb().equals(zzmvVar.zzb());
        }
        if (zznnVar != null && zznnVar2 != null) {
            return zznnVar.equals(zznnVar2);
        }
        if (zznnVar != null) {
            zzmvVar.zzd(zznnVar.zzu());
            return zznnVar.equals(zzmvVar.zza);
        }
        zzd(zznnVar2.zzu());
        return this.zza.equals(zznnVar2);
    }

    public int hashCode() {
        return 1;
    }

    public final int zza() {
        if (this.zzc != null) {
            return ((zzlb) this.zzc).zza.length;
        }
        if (this.zza != null) {
            return this.zza.zzv();
        }
        return 0;
    }

    public final zzld zzb() {
        if (this.zzc != null) {
            return this.zzc;
        }
        synchronized (this) {
            if (this.zzc != null) {
                return this.zzc;
            }
            if (this.zza == null) {
                this.zzc = zzld.zzb;
            } else {
                this.zzc = this.zza.zzq();
            }
            return this.zzc;
        }
    }

    public final zznn zzc(zznn zznnVar) {
        zznn zznnVar2 = this.zza;
        this.zzc = null;
        this.zza = zznnVar;
        return zznnVar2;
    }

    protected final void zzd(zznn zznnVar) {
        if (this.zza != null) {
            return;
        }
        synchronized (this) {
            if (this.zza == null) {
                try {
                    this.zza = zznnVar;
                    this.zzc = zzld.zzb;
                } catch (zzmp unused) {
                    this.zza = zznnVar;
                    this.zzc = zzld.zzb;
                }
            }
        }
    }
}
