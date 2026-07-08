package com.google.android.gms.internal.contextmanager;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzna extends zznb {
    private zzna() {
        super(null);
    }

    /* synthetic */ zzna(zzmy zzmyVar) {
        super(null);
    }

    @Override // com.google.android.gms.internal.contextmanager.zznb
    final void zza(Object obj, long j) {
        ((zzmm) zzox.zzf(obj, j)).zzb();
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r0v2 */
    /* JADX WARN: Type inference failed for: r0v3, types: [com.google.android.gms.internal.contextmanager.zzmm] */
    /* JADX WARN: Type inference failed for: r0v5 */
    /* JADX WARN: Type inference failed for: r0v6 */
    /* JADX WARN: Type inference failed for: r0v7 */
    /* JADX WARN: Type inference failed for: r0v8 */
    /* JADX WARN: Type inference failed for: r0v9 */
    /* JADX WARN: Type inference failed for: r6v2, types: [com.google.android.gms.internal.contextmanager.zzmm, java.util.Collection] */
    /* JADX WARN: Type inference failed for: r6v3, types: [java.lang.Object] */
    /* JADX WARN: Type inference failed for: r6v4 */
    @Override // com.google.android.gms.internal.contextmanager.zznb
    final <E> void zzb(Object obj, Object obj2, long j) {
        zzmm zzmmVar = (zzmm) zzox.zzf(obj, j);
        ?? r6 = (zzmm) zzox.zzf(obj2, j);
        int size = zzmmVar.size();
        int size2 = r6.size();
        ?? r0 = zzmmVar;
        r0 = zzmmVar;
        if (size > 0 && size2 > 0) {
            boolean zZzc = zzmmVar.zzc();
            ?? Zzd = zzmmVar;
            if (!zZzc) {
                Zzd = zzmmVar.zzd(size2 + size);
            }
            Zzd.addAll(r6);
            r0 = Zzd;
        }
        if (size > 0) {
            r6 = r0;
        }
        zzox.zzs(obj, j, r6);
    }
}
