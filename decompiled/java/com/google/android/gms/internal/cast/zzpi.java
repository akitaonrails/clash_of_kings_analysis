package com.google.android.gms.internal.cast;

import java.util.NoSuchElementException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzpi extends zzpk {
    final /* synthetic */ zzpr zza;
    private int zzb = 0;
    private final int zzc;

    zzpi(zzpr zzprVar) {
        this.zza = zzprVar;
        this.zzc = zzprVar.zzd();
    }

    @Override // java.util.Iterator
    public final boolean hasNext() {
        return this.zzb < this.zzc;
    }

    @Override // com.google.android.gms.internal.cast.zzpm
    public final byte zza() {
        int i = this.zzb;
        if (i >= this.zzc) {
            throw new NoSuchElementException();
        }
        this.zzb = i + 1;
        return this.zza.zzb(i);
    }
}
