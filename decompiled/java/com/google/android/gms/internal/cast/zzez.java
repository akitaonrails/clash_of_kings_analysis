package com.google.android.gms.internal.cast;

import com.google.firebase.analytics.FirebaseAnalytics;
import java.util.AbstractMap;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzez extends zzer {
    final /* synthetic */ zzfa zza;

    zzez(zzfa zzfaVar) {
        this.zza = zzfaVar;
    }

    @Override // java.util.List
    public final /* bridge */ /* synthetic */ Object get(int i) {
        zzef.zza(i, this.zza.zzc, FirebaseAnalytics.Param.INDEX);
        zzfa zzfaVar = this.zza;
        int i2 = i + i;
        Object obj = zzfaVar.zzb[i2];
        obj.getClass();
        Object obj2 = zzfaVar.zzb[i2 + 1];
        obj2.getClass();
        return new AbstractMap.SimpleImmutableEntry(obj, obj2);
    }

    @Override // java.util.AbstractCollection, java.util.Collection, java.util.List
    public final int size() {
        return this.zza.zzc;
    }

    @Override // com.google.android.gms.internal.cast.zzen
    public final boolean zzf() {
        return true;
    }
}
