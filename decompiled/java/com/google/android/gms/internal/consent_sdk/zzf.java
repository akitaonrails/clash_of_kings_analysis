package com.google.android.gms.internal.consent_sdk;

import java.util.concurrent.Executor;

/* JADX INFO: compiled from: com.google.android.ump:user-messaging-platform@@2.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzf implements zzdn {
    private final zzdr zza;

    public zzf(zzdr zzdrVar) {
        this.zza = zzdrVar;
    }

    @Override // com.google.android.gms.internal.consent_sdk.zzdr
    public final /* bridge */ /* synthetic */ Object zza() {
        Executor executor = zzcr.zzb;
        zzdp.zza(executor);
        return new zze(executor);
    }
}
