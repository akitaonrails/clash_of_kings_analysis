package com.google.android.gms.internal.panorama;

import android.content.Context;
import android.os.RemoteException;
import com.google.android.gms.common.api.Api;
import com.google.android.gms.common.api.GoogleApiClient;
import com.google.android.gms.common.api.Result;
import com.google.android.gms.common.api.internal.BaseImplementation;
import com.google.android.gms.panorama.Panorama;

/* JADX INFO: loaded from: classes4.dex */
abstract class zzo<R extends Result> extends BaseImplementation.ApiMethodImpl<R, zzp> {
    protected zzo(GoogleApiClient googleApiClient) {
        super(Panorama.CLIENT_KEY, googleApiClient);
    }

    @Override // com.google.android.gms.common.api.internal.BaseImplementation.ApiMethodImpl
    protected /* synthetic */ void doExecute(Api.AnyClient anyClient) throws RemoteException {
        zzp zzpVar = (zzp) anyClient;
        zza(zzpVar.getContext(), (zzg) zzpVar.getService());
    }

    protected abstract void zza(Context context, zzg zzgVar) throws RemoteException;
}
