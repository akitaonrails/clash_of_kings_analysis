package com.google.android.gms.internal.instantapps;

import android.content.Context;
import android.os.RemoteException;
import com.google.android.gms.common.api.GoogleApiClient;
import com.google.android.gms.common.api.Result;
import com.google.android.gms.common.api.Status;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzaa extends zzab<com.google.android.gms.instantapps.zzd> {
    zzaa(zzad zzadVar, GoogleApiClient googleApiClient) {
        super(googleApiClient);
    }

    @Override // com.google.android.gms.common.api.internal.BasePendingResult
    protected final /* bridge */ /* synthetic */ Result createFailedResult(Status status) {
        return new zzx(this, status);
    }

    @Override // com.google.android.gms.internal.instantapps.zzab
    protected final void zza(Context context, zzs zzsVar) throws RemoteException {
        zzsVar.zzd(new zzz(this));
    }
}
