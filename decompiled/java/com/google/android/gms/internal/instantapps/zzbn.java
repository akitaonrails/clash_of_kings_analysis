package com.google.android.gms.internal.instantapps;

import java.util.NoSuchElementException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzbn extends zzbq {
    final /* synthetic */ zzbw zza;
    private int zzb = 0;
    private final int zzc;

    zzbn(zzbw zzbwVar) {
        this.zza = zzbwVar;
        this.zzc = zzbwVar.zzd();
    }

    @Override // java.util.Iterator
    public final boolean hasNext() {
        return this.zzb < this.zzc;
    }

    @Override // com.google.android.gms.internal.instantapps.zzbs
    public final byte zza() {
        int i = this.zzb;
        if (i >= this.zzc) {
            throw new NoSuchElementException();
        }
        this.zzb = i + 1;
        return this.zza.zzb(i);
    }
}
