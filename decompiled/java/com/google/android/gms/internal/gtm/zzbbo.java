package com.google.android.gms.internal.gtm;

import java.util.Comparator;

/* JADX INFO: compiled from: com.google.android.gms:play-services-analytics-impl@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzbbo implements Comparator {
    zzbbo() {
    }

    @Override // java.util.Comparator
    public final /* synthetic */ int compare(Object obj, Object obj2) {
        zzbbw zzbbwVar = (zzbbw) obj;
        zzbbw zzbbwVar2 = (zzbbw) obj2;
        zzbbn zzbbnVar = new zzbbn(zzbbwVar);
        zzbbn zzbbnVar2 = new zzbbn(zzbbwVar2);
        while (zzbbnVar.hasNext() && zzbbnVar2.hasNext()) {
            int iCompareTo = Integer.valueOf(zzbbnVar.zza() & 255).compareTo(Integer.valueOf(zzbbnVar2.zza() & 255));
            if (iCompareTo != 0) {
                return iCompareTo;
            }
        }
        return Integer.valueOf(zzbbwVar.zzd()).compareTo(Integer.valueOf(zzbbwVar2.zzd()));
    }
}
