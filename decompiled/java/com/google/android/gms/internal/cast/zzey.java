package com.google.android.gms.internal.cast;

import com.google.firebase.analytics.FirebaseAnalytics;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzey extends zzer {
    static final zzer zza = new zzey(new Object[0], 0);
    final transient Object[] zzb;
    private final transient int zzc;

    zzey(Object[] objArr, int i) {
        this.zzb = objArr;
        this.zzc = i;
    }

    @Override // java.util.List
    public final Object get(int i) {
        zzef.zza(i, this.zzc, FirebaseAnalytics.Param.INDEX);
        Object obj = this.zzb[i];
        obj.getClass();
        return obj;
    }

    @Override // java.util.AbstractCollection, java.util.Collection, java.util.List
    public final int size() {
        return this.zzc;
    }

    @Override // com.google.android.gms.internal.cast.zzer, com.google.android.gms.internal.cast.zzen
    final int zza(Object[] objArr, int i) {
        System.arraycopy(this.zzb, 0, objArr, 0, this.zzc);
        return this.zzc;
    }

    @Override // com.google.android.gms.internal.cast.zzen
    final int zzb() {
        return this.zzc;
    }

    @Override // com.google.android.gms.internal.cast.zzen
    final int zzc() {
        return 0;
    }

    @Override // com.google.android.gms.internal.cast.zzen
    final boolean zzf() {
        return false;
    }

    @Override // com.google.android.gms.internal.cast.zzen
    final Object[] zzg() {
        return this.zzb;
    }
}
