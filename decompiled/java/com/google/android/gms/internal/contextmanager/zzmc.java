package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzmc implements zzlt<zzmc> {
    final zzpd zzb;
    final int zza = 106879161;
    final boolean zzc = false;

    zzmc(zzmi<?> zzmiVar, int i, zzpd zzpdVar, boolean z, boolean z2) {
        this.zzb = zzpdVar;
    }

    @Override // java.lang.Comparable
    public final /* bridge */ /* synthetic */ int compareTo(Object obj) {
        int i = ((zzmc) obj).zza;
        return 0;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzlt
    public final int zza() {
        return 106879161;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzlt
    public final zznm zzb(zznm zznmVar, zznn zznnVar) {
        ((zzlz) zznmVar).zzp((zzmf) zznnVar);
        return zznmVar;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzlt
    public final zzns zzc(zzns zznsVar, zzns zznsVar2) {
        throw new UnsupportedOperationException();
    }

    @Override // com.google.android.gms.internal.contextmanager.zzlt
    public final zzpd zzd() {
        return this.zzb;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzlt
    public final zzpe zze() {
        return this.zzb.zza();
    }

    @Override // com.google.android.gms.internal.contextmanager.zzlt
    public final boolean zzf() {
        return false;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzlt
    public final boolean zzg() {
        return false;
    }
}
