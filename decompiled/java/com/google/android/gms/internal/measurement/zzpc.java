package com.google.android.gms.internal.measurement;

/* JADX INFO: compiled from: com.google.android.gms:play-services-measurement-impl@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzpc implements zzpb {
    public static final zzib zza = new zzhy(zzhq.zza("com.google.android.gms.measurement")).zzb().zza().zzf("measurement.sessionid.enable_client_session_id", true);

    @Override // com.google.android.gms.internal.measurement.zzpb
    public final boolean zza() {
        return true;
    }

    @Override // com.google.android.gms.internal.measurement.zzpb
    public final boolean zzb() {
        return ((Boolean) zza.zzb()).booleanValue();
    }
}
