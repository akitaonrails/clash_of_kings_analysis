package com.google.android.gms.internal.cast;

import java.util.Comparator;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzpj implements Comparator {
    zzpj() {
    }

    @Override // java.util.Comparator
    public final /* synthetic */ int compare(Object obj, Object obj2) {
        zzpr zzprVar = (zzpr) obj;
        zzpr zzprVar2 = (zzpr) obj2;
        zzpi zzpiVar = new zzpi(zzprVar);
        zzpi zzpiVar2 = new zzpi(zzprVar2);
        while (zzpiVar.hasNext() && zzpiVar2.hasNext()) {
            int iCompareTo = Integer.valueOf(zzpiVar.zza() & 255).compareTo(Integer.valueOf(zzpiVar2.zza() & 255));
            if (iCompareTo != 0) {
                return iCompareTo;
            }
        }
        return Integer.valueOf(zzprVar.zzd()).compareTo(Integer.valueOf(zzprVar2.zzd()));
    }
}
