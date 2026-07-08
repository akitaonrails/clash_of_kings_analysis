package com.google.android.gms.internal.contextmanager;

import java.util.Iterator;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzor implements Iterator<String> {
    final Iterator<String> zza;
    final /* synthetic */ zzos zzb;

    zzor(zzos zzosVar) {
        this.zzb = zzosVar;
        this.zza = zzosVar.zza.iterator();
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
