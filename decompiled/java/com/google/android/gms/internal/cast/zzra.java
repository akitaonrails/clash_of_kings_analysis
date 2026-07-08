package com.google.android.gms.internal.cast;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public class zzra {
    private static final zzqb zzb = zzqb.zza;
    protected volatile zzru zza;
    private volatile zzpr zzc;

    public boolean equals(Object obj) {
        if (this == obj) {
            return true;
        }
        if (!(obj instanceof zzra)) {
            return false;
        }
        zzra zzraVar = (zzra) obj;
        zzru zzruVar = this.zza;
        zzru zzruVar2 = zzraVar.zza;
        if (zzruVar == null && zzruVar2 == null) {
            return zzb().equals(zzraVar.zzb());
        }
        if (zzruVar != null && zzruVar2 != null) {
            return zzruVar.equals(zzruVar2);
        }
        if (zzruVar != null) {
            zzraVar.zzc(zzruVar.zzs());
            return zzruVar.equals(zzraVar.zza);
        }
        zzc(zzruVar2.zzs());
        return this.zza.equals(zzruVar2);
    }

    public int hashCode() {
        return 1;
    }

    public final int zza() {
        if (this.zzc != null) {
            return ((zzpo) this.zzc).zza.length;
        }
        if (this.zza != null) {
            return this.zza.zzu();
        }
        return 0;
    }

    public final zzpr zzb() {
        if (this.zzc != null) {
            return this.zzc;
        }
        synchronized (this) {
            if (this.zzc != null) {
                return this.zzc;
            }
            if (this.zza == null) {
                this.zzc = zzpr.zzb;
            } else {
                this.zzc = this.zza.zzq();
            }
            return this.zzc;
        }
    }

    protected final void zzc(zzru zzruVar) {
        if (this.zza != null) {
            return;
        }
        synchronized (this) {
            if (this.zza == null) {
                try {
                    this.zza = zzruVar;
                    this.zzc = zzpr.zzb;
                } catch (zzqx unused) {
                    this.zza = zzruVar;
                    this.zzc = zzpr.zzb;
                }
            }
        }
    }
}
