package com.google.android.gms.internal.cast;

import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzry implements zzsf {
    private final zzru zza;
    private final zzsw zzb;
    private final boolean zzc;
    private final zzqc zzd;

    private zzry(zzsw zzswVar, zzqc zzqcVar, zzru zzruVar) {
        this.zzb = zzswVar;
        this.zzc = zzqcVar.zzc(zzruVar);
        this.zzd = zzqcVar;
        this.zza = zzruVar;
    }

    static zzry zzi(zzsw zzswVar, zzqc zzqcVar, zzru zzruVar) {
        return new zzry(zzswVar, zzqcVar, zzruVar);
    }

    @Override // com.google.android.gms.internal.cast.zzsf
    public final int zza(Object obj) {
        zzsw zzswVar = this.zzb;
        int iZzb = zzswVar.zzb(zzswVar.zzc(obj));
        if (!this.zzc) {
            return iZzb;
        }
        this.zzd.zza(obj);
        throw null;
    }

    @Override // com.google.android.gms.internal.cast.zzsf
    public final int zzb(Object obj) {
        int iHashCode = this.zzb.zzc(obj).hashCode();
        if (!this.zzc) {
            return iHashCode;
        }
        this.zzd.zza(obj);
        throw null;
    }

    @Override // com.google.android.gms.internal.cast.zzsf
    public final Object zzc() {
        zzru zzruVar = this.zza;
        return zzruVar instanceof zzqm ? ((zzqm) zzruVar).zzx() : zzruVar.zzC().zzr();
    }

    @Override // com.google.android.gms.internal.cast.zzsf
    public final void zzd(Object obj) {
        this.zzb.zze(obj);
        this.zzd.zzb(obj);
    }

    @Override // com.google.android.gms.internal.cast.zzsf
    public final void zze(Object obj, Object obj2) {
        zzsh.zzD(this.zzb, obj, obj2);
        if (this.zzc) {
            zzsh.zzC(this.zzd, obj, obj2);
        }
    }

    @Override // com.google.android.gms.internal.cast.zzsf
    public final void zzf(Object obj, zztn zztnVar) throws IOException {
        this.zzd.zza(obj);
        throw null;
    }

    @Override // com.google.android.gms.internal.cast.zzsf
    public final boolean zzg(Object obj, Object obj2) {
        if (!this.zzb.zzc(obj).equals(this.zzb.zzc(obj2))) {
            return false;
        }
        if (!this.zzc) {
            return true;
        }
        this.zzd.zza(obj);
        this.zzd.zza(obj2);
        throw null;
    }

    @Override // com.google.android.gms.internal.cast.zzsf
    public final boolean zzh(Object obj) {
        this.zzd.zza(obj);
        throw null;
    }
}
