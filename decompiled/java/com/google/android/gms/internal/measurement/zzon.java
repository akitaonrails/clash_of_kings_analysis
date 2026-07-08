package com.google.android.gms.internal.measurement;

/* JADX INFO: compiled from: com.google.android.gms:play-services-measurement-impl@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzon implements zzom {
    public static final zzib zza;
    public static final zzib zzb;
    public static final zzib zzc;
    public static final zzib zzd;

    static {
        zzhy zzhyVarZza = new zzhy(zzhq.zza("com.google.android.gms.measurement")).zza();
        zza = zzhyVarZza.zzf("measurement.sdk.collection.enable_extend_user_property_size", true);
        zzb = zzhyVarZza.zzf("measurement.sdk.collection.last_deep_link_referrer2", true);
        zzc = zzhyVarZza.zzf("measurement.sdk.collection.last_deep_link_referrer_campaign2", false);
        zzd = zzhyVarZza.zzd("measurement.id.sdk.collection.last_deep_link_referrer2", 0L);
    }

    @Override // com.google.android.gms.internal.measurement.zzom
    public final boolean zza() {
        return ((Boolean) zzc.zzb()).booleanValue();
    }
}
