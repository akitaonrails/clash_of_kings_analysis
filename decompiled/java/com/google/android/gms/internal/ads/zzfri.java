package com.google.android.gms.internal.ads;

import androidx.exifinterface.media.ExifInterface;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzfri implements zzfrj {
    private static final zzatd zza;

    static {
        zzasg zzasgVarZza = zzatd.zza();
        zzasgVarZza.zzx(ExifInterface.LONGITUDE_EAST);
        zza = (zzatd) zzasgVarZza.zzal();
    }

    zzfri() {
    }

    @Override // com.google.android.gms.internal.ads.zzfrj
    public final zzatd zza() {
        return zza;
    }
}
