package com.google.android.gms.internal.contextmanager;

import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzop extends zzon<zzoo, zzoo> {
    zzop() {
    }

    @Override // com.google.android.gms.internal.contextmanager.zzon
    final /* bridge */ /* synthetic */ int zza(zzoo zzooVar) {
        return zzooVar.zza();
    }

    @Override // com.google.android.gms.internal.contextmanager.zzon
    final /* bridge */ /* synthetic */ int zzb(zzoo zzooVar) {
        return zzooVar.zzb();
    }

    @Override // com.google.android.gms.internal.contextmanager.zzon
    final /* bridge */ /* synthetic */ zzoo zzc(Object obj) {
        return ((zzmf) obj).zzc;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzon
    final /* bridge */ /* synthetic */ zzoo zzd(zzoo zzooVar, zzoo zzooVar2) {
        zzoo zzooVar3 = zzooVar2;
        return zzooVar3.equals(zzoo.zzc()) ? zzooVar : zzoo.zzd(zzooVar, zzooVar3);
    }

    @Override // com.google.android.gms.internal.contextmanager.zzon
    final /* bridge */ /* synthetic */ zzoo zze() {
        return zzoo.zze();
    }

    @Override // com.google.android.gms.internal.contextmanager.zzon
    final /* bridge */ /* synthetic */ void zzf(zzoo zzooVar, int i, long j) {
        zzooVar.zzh(i << 3, Long.valueOf(j));
    }

    @Override // com.google.android.gms.internal.contextmanager.zzon
    final void zzg(Object obj) {
        ((zzmf) obj).zzc.zzf();
    }

    @Override // com.google.android.gms.internal.contextmanager.zzon
    final /* bridge */ /* synthetic */ void zzh(Object obj, zzoo zzooVar) {
        ((zzmf) obj).zzc = zzooVar;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzon
    final /* bridge */ /* synthetic */ void zzi(zzoo zzooVar, zzll zzllVar) throws IOException {
        zzooVar.zzi(zzllVar);
    }

    @Override // com.google.android.gms.internal.contextmanager.zzon
    final /* bridge */ /* synthetic */ void zzj(zzoo zzooVar, zzll zzllVar) throws IOException {
        zzooVar.zzj(zzllVar);
    }
}
