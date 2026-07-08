package com.google.android.gms.internal.instantapps;

import java.util.Comparator;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzbp implements Comparator<zzbw> {
    zzbp() {
    }

    @Override // java.util.Comparator
    public final /* bridge */ /* synthetic */ int compare(zzbw zzbwVar, zzbw zzbwVar2) {
        zzbw zzbwVar3 = zzbwVar;
        zzbw zzbwVar4 = zzbwVar2;
        zzbn zzbnVar = new zzbn(zzbwVar3);
        zzbn zzbnVar2 = new zzbn(zzbwVar4);
        while (zzbnVar.hasNext() && zzbnVar2.hasNext()) {
            int iZza = zzbo.zza(zzbnVar.zza() & 255, zzbnVar2.zza() & 255);
            if (iZza != 0) {
                return iZza;
            }
        }
        return zzbo.zza(zzbwVar3.zzd(), zzbwVar4.zzd());
    }
}
