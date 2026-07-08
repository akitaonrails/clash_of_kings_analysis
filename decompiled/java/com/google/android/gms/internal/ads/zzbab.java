package com.google.android.gms.internal.ads;

import java.util.Comparator;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzbab implements Comparator {
    public zzbab(zzbac zzbacVar) {
    }

    @Override // java.util.Comparator
    public final /* bridge */ /* synthetic */ int compare(Object obj, Object obj2) {
        zzazq zzazqVar = (zzazq) obj;
        zzazq zzazqVar2 = (zzazq) obj2;
        if (zzazqVar.zzd() < zzazqVar2.zzd()) {
            return -1;
        }
        if (zzazqVar.zzd() <= zzazqVar2.zzd()) {
            if (zzazqVar.zzb() < zzazqVar2.zzb()) {
                return -1;
            }
            if (zzazqVar.zzb() <= zzazqVar2.zzb()) {
                float fZza = (zzazqVar.zza() - zzazqVar.zzd()) * (zzazqVar.zzc() - zzazqVar.zzb());
                float fZza2 = (zzazqVar2.zza() - zzazqVar2.zzd()) * (zzazqVar2.zzc() - zzazqVar2.zzb());
                if (fZza > fZza2) {
                    return -1;
                }
                if (fZza >= fZza2) {
                    return 0;
                }
            }
        }
        return 1;
    }
}
