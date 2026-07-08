package com.google.android.gms.internal.places;

import java.util.NoSuchElementException;

/* JADX INFO: loaded from: classes4.dex */
final class zzv extends zzx {
    private final int limit;
    private int position = 0;
    private final /* synthetic */ zzw zzef;

    zzv(zzw zzwVar) {
        this.zzef = zzwVar;
        this.limit = zzwVar.size();
    }

    @Override // java.util.Iterator
    public final boolean hasNext() {
        return this.position < this.limit;
    }

    @Override // com.google.android.gms.internal.places.zzab
    public final byte nextByte() {
        int i = this.position;
        if (i >= this.limit) {
            throw new NoSuchElementException();
        }
        this.position = i + 1;
        return this.zzef.zzj(i);
    }
}
