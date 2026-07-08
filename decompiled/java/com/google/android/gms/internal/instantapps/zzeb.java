package com.google.android.gms.internal.instantapps;

import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzeb<T> implements zzei<T> {
    private final zzdx zza;
    private final zzew<?, ?> zzb;
    private final boolean zzc;
    private final zzcj<?> zzd;

    private zzeb(zzew<?, ?> zzewVar, zzcj<?> zzcjVar, zzdx zzdxVar) {
        this.zzb = zzewVar;
        this.zzc = zzcjVar.zzc(zzdxVar);
        this.zzd = zzcjVar;
        this.zza = zzdxVar;
    }

    static <T> zzeb<T> zzc(zzew<?, ?> zzewVar, zzcj<?> zzcjVar, zzdx zzdxVar) {
        return new zzeb<>(zzewVar, zzcjVar, zzdxVar);
    }

    @Override // com.google.android.gms.internal.instantapps.zzei
    public final int zza(T t) {
        zzew<?, ?> zzewVar = this.zzb;
        int iZzb = zzewVar.zzb(zzewVar.zzc(t));
        if (!this.zzc) {
            return iZzb;
        }
        this.zzd.zza(t);
        throw null;
    }

    @Override // com.google.android.gms.internal.instantapps.zzei
    public final int zzb(T t) {
        int iHashCode = this.zzb.zzc(t).hashCode();
        if (!this.zzc) {
            return iHashCode;
        }
        this.zzd.zza(t);
        throw null;
    }

    @Override // com.google.android.gms.internal.instantapps.zzei
    public final T zze() {
        return (T) this.zza.zzo().zzl();
    }

    @Override // com.google.android.gms.internal.instantapps.zzei
    public final void zzf(T t) {
        this.zzb.zzg(t);
        this.zzd.zzb(t);
    }

    @Override // com.google.android.gms.internal.instantapps.zzei
    public final void zzg(T t, T t2) {
        zzek.zzF(this.zzb, t, t2);
        if (this.zzc) {
            zzek.zzE(this.zzd, t, t2);
        }
    }

    /* JADX WARN: Multi-variable type inference failed */
    @Override // com.google.android.gms.internal.instantapps.zzei
    public final void zzh(T t, byte[] bArr, int i, int i2, zzbj zzbjVar) throws IOException {
        zzcu zzcuVar = (zzcu) t;
        if (zzcuVar.zzc == zzex.zzc()) {
            zzcuVar.zzc = zzex.zze();
        }
        throw null;
    }

    @Override // com.google.android.gms.internal.instantapps.zzei
    public final boolean zzi(T t, T t2) {
        if (!this.zzb.zzc(t).equals(this.zzb.zzc(t2))) {
            return false;
        }
        if (!this.zzc) {
            return true;
        }
        this.zzd.zza(t);
        this.zzd.zza(t2);
        throw null;
    }

    @Override // com.google.android.gms.internal.instantapps.zzei
    public final boolean zzj(T t) {
        this.zzd.zza(t);
        throw null;
    }

    @Override // com.google.android.gms.internal.instantapps.zzei
    public final void zzm(T t, zzce zzceVar) throws IOException {
        this.zzd.zza(t);
        throw null;
    }
}
