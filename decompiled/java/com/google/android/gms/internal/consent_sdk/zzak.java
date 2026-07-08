package com.google.android.gms.internal.consent_sdk;

/* JADX INFO: compiled from: com.google.android.ump:user-messaging-platform@@2.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzak implements zzav {
    private final zzag zza;
    private zzbp zzb;

    @Override // com.google.android.gms.internal.consent_sdk.zzav
    public final /* synthetic */ zzav zza(zzbp zzbpVar) {
        this.zzb = zzbpVar;
        return this;
    }

    @Override // com.google.android.gms.internal.consent_sdk.zzav
    public final zzaw zzb() {
        zzdp.zzb(this.zzb, zzbp.class);
        return new zzam(this.zza, this.zzb, null);
    }
}
