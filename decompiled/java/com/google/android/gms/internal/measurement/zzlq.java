package com.google.android.gms.internal.measurement;

import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-measurement-base@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzlq implements zzlx {
    private final zzlm zza;
    private final zzmo zzb;
    private final boolean zzc;
    private final zzjs zzd;

    private zzlq(zzmo zzmoVar, zzjs zzjsVar, zzlm zzlmVar) {
        this.zzb = zzmoVar;
        this.zzc = zzjsVar.zzc(zzlmVar);
        this.zzd = zzjsVar;
        this.zza = zzlmVar;
    }

    static zzlq zzc(zzmo zzmoVar, zzjs zzjsVar, zzlm zzlmVar) {
        return new zzlq(zzmoVar, zzjsVar, zzlmVar);
    }

    @Override // com.google.android.gms.internal.measurement.zzlx
    public final int zza(Object obj) {
        zzmo zzmoVar = this.zzb;
        int iZzb = zzmoVar.zzb(zzmoVar.zzd(obj));
        if (!this.zzc) {
            return iZzb;
        }
        this.zzd.zza(obj);
        throw null;
    }

    @Override // com.google.android.gms.internal.measurement.zzlx
    public final int zzb(Object obj) {
        int iHashCode = this.zzb.zzd(obj).hashCode();
        if (!this.zzc) {
            return iHashCode;
        }
        this.zzd.zza(obj);
        throw null;
    }

    @Override // com.google.android.gms.internal.measurement.zzlx
    public final Object zze() {
        zzlm zzlmVar = this.zza;
        return zzlmVar instanceof zzkf ? ((zzkf) zzlmVar).zzbA() : zzlmVar.zzbG().zzaE();
    }

    @Override // com.google.android.gms.internal.measurement.zzlx
    public final void zzf(Object obj) {
        this.zzb.zzg(obj);
        this.zzd.zzb(obj);
    }

    @Override // com.google.android.gms.internal.measurement.zzlx
    public final void zzg(Object obj, Object obj2) {
        zzlz.zzF(this.zzb, obj, obj2);
        if (this.zzc) {
            zzlz.zzE(this.zzd, obj, obj2);
        }
    }

    @Override // com.google.android.gms.internal.measurement.zzlx
    public final void zzh(Object obj, byte[] bArr, int i, int i2, zzir zzirVar) throws IOException {
        zzkf zzkfVar = (zzkf) obj;
        if (zzkfVar.zzc == zzmp.zzc()) {
            zzkfVar.zzc = zzmp.zzf();
        }
        throw null;
    }

    @Override // com.google.android.gms.internal.measurement.zzlx
    public final void zzi(Object obj, zzng zzngVar) throws IOException {
        this.zzd.zza(obj);
        throw null;
    }

    @Override // com.google.android.gms.internal.measurement.zzlx
    public final boolean zzj(Object obj, Object obj2) {
        if (!this.zzb.zzd(obj).equals(this.zzb.zzd(obj2))) {
            return false;
        }
        if (!this.zzc) {
            return true;
        }
        this.zzd.zza(obj);
        this.zzd.zza(obj2);
        throw null;
    }

    @Override // com.google.android.gms.internal.measurement.zzlx
    public final boolean zzk(Object obj) {
        this.zzd.zza(obj);
        throw null;
    }
}
