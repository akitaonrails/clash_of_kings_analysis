package com.google.android.gms.internal.ads;

import java.util.Iterator;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzhgt implements Iterator {
    int zza = 0;
    final /* synthetic */ zzhgu zzb;

    zzhgt(zzhgu zzhguVar) {
        this.zzb = zzhguVar;
    }

    @Override // java.util.Iterator
    public final boolean hasNext() {
        return this.zza < this.zzb.zza.size() || this.zzb.zzb.hasNext();
    }

    @Override // java.util.Iterator
    public final Object next() {
        if (this.zza >= this.zzb.zza.size()) {
            zzhgu zzhguVar = this.zzb;
            zzhguVar.zza.add(zzhguVar.zzb.next());
            return next();
        }
        zzhgu zzhguVar2 = this.zzb;
        int i = this.zza;
        this.zza = i + 1;
        return zzhguVar2.zza.get(i);
    }

    @Override // java.util.Iterator
    public final void remove() {
        throw new UnsupportedOperationException();
    }
}
