package com.google.android.gms.internal.wearable;

import java.util.Iterator;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzei implements Iterator {
    final Iterator zza;
    final /* synthetic */ zzej zzb;

    zzei(zzej zzejVar) {
        this.zzb = zzejVar;
        this.zza = zzejVar.zza.iterator();
    }

    @Override // java.util.Iterator
    public final boolean hasNext() {
        return this.zza.hasNext();
    }

    @Override // java.util.Iterator
    public final /* bridge */ /* synthetic */ Object next() {
        return (String) this.zza.next();
    }

    @Override // java.util.Iterator
    public final void remove() {
        throw new UnsupportedOperationException();
    }
}
