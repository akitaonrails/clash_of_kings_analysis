package com.google.android.gms.internal.instantapps;

import android.content.Context;
import android.os.RemoteException;
import com.google.android.gms.common.api.GoogleApiClient;
import com.google.android.gms.common.api.Result;
import com.google.android.gms.common.api.Status;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzw extends zzab<com.google.android.gms.instantapps.zze> {
    final /* synthetic */ String zza;

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    zzw(zzad zzadVar, GoogleApiClient googleApiClient, String str) {
        super(googleApiClient);
        this.zza = str;
    }

    @Override // com.google.android.gms.common.api.internal.BasePendingResult
    protected final /* bridge */ /* synthetic */ Result createFailedResult(Status status) {
        return new zzac(status, null);
    }

    @Override // com.google.android.gms.internal.instantapps.zzab
    protected final void zza(Context context, zzs zzsVar) throws RemoteException {
        zzsVar.zze(new zzv(this), this.zza, new com.google.android.gms.instantapps.zzk());
    }
}
