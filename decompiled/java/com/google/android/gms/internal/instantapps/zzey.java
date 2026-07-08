package com.google.android.gms.internal.instantapps;

import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzey extends zzew<zzex, zzex> {
    zzey() {
    }

    @Override // com.google.android.gms.internal.instantapps.zzew
    final /* bridge */ /* synthetic */ int zza(zzex zzexVar) {
        return zzexVar.zza();
    }

    @Override // com.google.android.gms.internal.instantapps.zzew
    final /* bridge */ /* synthetic */ int zzb(zzex zzexVar) {
        return zzexVar.zzb();
    }

    @Override // com.google.android.gms.internal.instantapps.zzew
    final /* bridge */ /* synthetic */ zzex zzc(Object obj) {
        return ((zzcu) obj).zzc;
    }

    @Override // com.google.android.gms.internal.instantapps.zzew
    final /* bridge */ /* synthetic */ zzex zzd(zzex zzexVar, zzex zzexVar2) {
        zzex zzexVar3 = zzexVar2;
        return zzexVar3.equals(zzex.zzc()) ? zzexVar : zzex.zzd(zzexVar, zzexVar3);
    }

    @Override // com.google.android.gms.internal.instantapps.zzew
    final /* bridge */ /* synthetic */ zzex zze() {
        return zzex.zze();
    }

    @Override // com.google.android.gms.internal.instantapps.zzew
    final /* bridge */ /* synthetic */ void zzf(zzex zzexVar, int i, long j) {
        zzexVar.zzh(i << 3, Long.valueOf(j));
    }

    @Override // com.google.android.gms.internal.instantapps.zzew
    final void zzg(Object obj) {
        ((zzcu) obj).zzc.zzf();
    }

    @Override // com.google.android.gms.internal.instantapps.zzew
    final /* bridge */ /* synthetic */ void zzh(Object obj, zzex zzexVar) {
        ((zzcu) obj).zzc = zzexVar;
    }

    @Override // com.google.android.gms.internal.instantapps.zzew
    final /* bridge */ /* synthetic */ void zzi(zzex zzexVar, zzce zzceVar) throws IOException {
        zzexVar.zzi(zzceVar);
    }
}
