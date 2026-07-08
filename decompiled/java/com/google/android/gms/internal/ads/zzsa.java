package com.google.android.gms.internal.ads;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzsa {
    public static final boolean zza;

    static {
        boolean z = false;
        if ("Amazon".equals(zzfy.zzc) && ("AFTM".equals(zzfy.zzd) || "AFTB".equals(zzfy.zzd))) {
            z = true;
        }
        zza = z;
    }
}
