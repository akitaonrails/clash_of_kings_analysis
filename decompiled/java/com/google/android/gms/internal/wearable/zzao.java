package com.google.android.gms.internal.wearable;

import java.util.Comparator;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzao implements Comparator {
    zzao() {
    }

    @Override // java.util.Comparator
    public final /* synthetic */ int compare(Object obj, Object obj2) {
        zzaw zzawVar = (zzaw) obj;
        zzaw zzawVar2 = (zzaw) obj2;
        zzan zzanVar = new zzan(zzawVar);
        zzan zzanVar2 = new zzan(zzawVar2);
        while (zzanVar.hasNext() && zzanVar2.hasNext()) {
            int iCompareTo = Integer.valueOf(zzanVar.zza() & 255).compareTo(Integer.valueOf(zzanVar2.zza() & 255));
            if (iCompareTo != 0) {
                return iCompareTo;
            }
        }
        return Integer.valueOf(zzawVar.zzd()).compareTo(Integer.valueOf(zzawVar2.zzd()));
    }
}
