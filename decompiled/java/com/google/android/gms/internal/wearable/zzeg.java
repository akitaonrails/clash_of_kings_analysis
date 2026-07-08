package com.google.android.gms.internal.wearable;

import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzeg extends zzee {
    zzeg() {
    }

    @Override // com.google.android.gms.internal.wearable.zzee
    final /* synthetic */ int zza(Object obj) {
        return ((zzef) obj).zza();
    }

    @Override // com.google.android.gms.internal.wearable.zzee
    final /* synthetic */ int zzb(Object obj) {
        return ((zzef) obj).zzb();
    }

    @Override // com.google.android.gms.internal.wearable.zzee
    final /* synthetic */ Object zzc(Object obj) {
        return ((zzbv) obj).zzc;
    }

    @Override // com.google.android.gms.internal.wearable.zzee
    final /* bridge */ /* synthetic */ Object zzd(Object obj, Object obj2) {
        zzef zzefVar = (zzef) obj2;
        return zzefVar.equals(zzef.zzc()) ? obj : zzef.zzd((zzef) obj, zzefVar);
    }

    @Override // com.google.android.gms.internal.wearable.zzee
    final /* synthetic */ Object zze() {
        return zzef.zze();
    }

    @Override // com.google.android.gms.internal.wearable.zzee
    final /* bridge */ /* synthetic */ void zzf(Object obj, int i, long j) {
        ((zzef) obj).zzh(i << 3, Long.valueOf(j));
    }

    @Override // com.google.android.gms.internal.wearable.zzee
    final void zzg(Object obj) {
        ((zzbv) obj).zzc.zzf();
    }

    @Override // com.google.android.gms.internal.wearable.zzee
    final /* synthetic */ void zzh(Object obj, Object obj2) {
        ((zzbv) obj).zzc = (zzef) obj2;
    }

    @Override // com.google.android.gms.internal.wearable.zzee
    final /* synthetic */ void zzi(Object obj, zzew zzewVar) throws IOException {
        ((zzef) obj).zzi(zzewVar);
    }
}
