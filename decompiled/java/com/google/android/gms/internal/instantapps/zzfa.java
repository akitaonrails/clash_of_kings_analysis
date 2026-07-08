package com.google.android.gms.internal.instantapps;

import java.util.Iterator;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzfa implements Iterator<String> {
    final Iterator<String> zza;
    final /* synthetic */ zzfb zzb;

    zzfa(zzfb zzfbVar) {
        this.zzb = zzfbVar;
        this.zza = zzfbVar.zza.iterator();
    }

    @Override // java.util.Iterator
    public final boolean hasNext() {
        return this.zza.hasNext();
    }

    @Override // java.util.Iterator
    public final /* bridge */ /* synthetic */ String next() {
        return this.zza.next();
    }

    @Override // java.util.Iterator
    public final void remove() {
        throw new UnsupportedOperationException();
    }
}
