package com.google.android.gms.wearable.internal;

import com.google.android.gms.common.api.Status;
import com.google.android.gms.common.api.internal.BaseImplementation;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes5.dex */
final class zzhs extends zzhn {
    public zzhs(BaseImplementation.ResultHolder resultHolder) {
        super(resultHolder);
    }

    @Override // com.google.android.gms.wearable.internal.zza, com.google.android.gms.wearable.internal.zzex
    public final void zzk(zzdp zzdpVar) {
        Status statusZza = zzhf.zza(zzdpVar.zza);
        zzao zzaoVar = zzdpVar.zzb;
        zzI(new zzae(statusZza, zzaoVar == null ? null : new zzac(zzaoVar)));
    }
}
