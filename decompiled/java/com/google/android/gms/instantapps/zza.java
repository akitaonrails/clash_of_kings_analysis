package com.google.android.gms.instantapps;

import com.google.android.gms.common.Feature;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes3.dex */
public final class zza {
    public static final Feature zza;
    public static final Feature zzb;
    public static final Feature zzc;
    public static final Feature zzd;
    public static final Feature[] zze;

    static {
        Feature feature = new Feature("device_enabled_api", 1L);
        zza = feature;
        Feature feature2 = new Feature("instant_app_removed_api", 1L);
        zzb = feature2;
        Feature feature3 = new Feature("instant_app_installed_api", 1L);
        zzc = feature3;
        Feature feature4 = new Feature("instant_app_uninstalled_api", 1L);
        zzd = feature4;
        zze = new Feature[]{feature, feature2, feature3, feature4};
    }
}
