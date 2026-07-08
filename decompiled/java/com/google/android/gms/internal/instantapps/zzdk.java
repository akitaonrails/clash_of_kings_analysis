package com.google.android.gms.internal.instantapps;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzdk extends zzdl {
    private zzdk() {
        super(null);
    }

    /* synthetic */ zzdk(zzdi zzdiVar) {
        super(null);
    }

    @Override // com.google.android.gms.internal.instantapps.zzdl
    final void zza(Object obj, long j) {
        ((zzcz) zzfg.zzf(obj, j)).zzb();
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r0v2 */
    /* JADX WARN: Type inference failed for: r0v3, types: [com.google.android.gms.internal.instantapps.zzcz] */
    /* JADX WARN: Type inference failed for: r0v5 */
    /* JADX WARN: Type inference failed for: r0v6 */
    /* JADX WARN: Type inference failed for: r0v7 */
    /* JADX WARN: Type inference failed for: r0v8 */
    /* JADX WARN: Type inference failed for: r0v9 */
    /* JADX WARN: Type inference failed for: r6v2, types: [com.google.android.gms.internal.instantapps.zzcz, java.util.Collection] */
    /* JADX WARN: Type inference failed for: r6v3, types: [java.lang.Object] */
    /* JADX WARN: Type inference failed for: r6v4 */
    @Override // com.google.android.gms.internal.instantapps.zzdl
    final <E> void zzb(Object obj, Object obj2, long j) {
        zzcz zzczVar = (zzcz) zzfg.zzf(obj, j);
        ?? r6 = (zzcz) zzfg.zzf(obj2, j);
        int size = zzczVar.size();
        int size2 = r6.size();
        ?? r0 = zzczVar;
        r0 = zzczVar;
        if (size > 0 && size2 > 0) {
            boolean zZzc = zzczVar.zzc();
            ?? Zzd = zzczVar;
            if (!zZzc) {
                Zzd = zzczVar.zzd(size2 + size);
            }
            Zzd.addAll(r6);
            r0 = Zzd;
        }
        if (size > 0) {
            r6 = r0;
        }
        zzfg.zzs(obj, j, r6);
    }
}
