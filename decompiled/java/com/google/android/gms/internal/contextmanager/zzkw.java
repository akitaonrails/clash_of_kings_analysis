package com.google.android.gms.internal.contextmanager;

import java.util.Comparator;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzkw implements Comparator<zzld> {
    zzkw() {
    }

    @Override // java.util.Comparator
    public final /* bridge */ /* synthetic */ int compare(zzld zzldVar, zzld zzldVar2) {
        zzld zzldVar3 = zzldVar;
        zzld zzldVar4 = zzldVar2;
        zzku zzkuVar = new zzku(zzldVar3);
        zzku zzkuVar2 = new zzku(zzldVar4);
        while (zzkuVar.hasNext() && zzkuVar2.hasNext()) {
            int iZza = zzkv.zza(zzkuVar.zza() & 255, zzkuVar2.zza() & 255);
            if (iZza != 0) {
                return iZza;
            }
        }
        return zzkv.zza(zzldVar3.zzd(), zzldVar4.zzd());
    }
}
