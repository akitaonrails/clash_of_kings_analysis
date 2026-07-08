package com.google.android.gms.internal.cast;

import java.io.IOException;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzsy extends zzsw {
    zzsy() {
    }

    @Override // com.google.android.gms.internal.cast.zzsw
    final /* synthetic */ int zza(Object obj) {
        return ((zzsx) obj).zza();
    }

    @Override // com.google.android.gms.internal.cast.zzsw
    final /* synthetic */ int zzb(Object obj) {
        return ((zzsx) obj).zzb();
    }

    @Override // com.google.android.gms.internal.cast.zzsw
    final /* synthetic */ Object zzc(Object obj) {
        return ((zzqm) obj).zzc;
    }

    @Override // com.google.android.gms.internal.cast.zzsw
    final /* bridge */ /* synthetic */ Object zzd(Object obj, Object obj2) {
        if (zzsx.zzc().equals(obj2)) {
            return obj;
        }
        if (zzsx.zzc().equals(obj)) {
            return zzsx.zze((zzsx) obj, (zzsx) obj2);
        }
        ((zzsx) obj).zzd((zzsx) obj2);
        return obj;
    }

    @Override // com.google.android.gms.internal.cast.zzsw
    final void zze(Object obj) {
        ((zzqm) obj).zzc.zzf();
    }

    @Override // com.google.android.gms.internal.cast.zzsw
    final /* synthetic */ void zzf(Object obj, Object obj2) {
        ((zzqm) obj).zzc = (zzsx) obj2;
    }

    @Override // com.google.android.gms.internal.cast.zzsw
    final /* synthetic */ void zzg(Object obj, zztn zztnVar) throws IOException {
    }
}
