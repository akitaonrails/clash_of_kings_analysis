package com.google.android.gms.internal.cast;

import android.os.RemoteException;
import com.google.android.gms.common.api.Api;
import com.google.android.gms.common.api.GoogleApiClient;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzcu extends zzcy {
    zzcu(zzda zzdaVar, GoogleApiClient googleApiClient) {
        super(zzdaVar, googleApiClient);
    }

    @Override // com.google.android.gms.internal.cast.zzcy, com.google.android.gms.common.api.internal.BaseImplementation.ApiMethodImpl
    public final /* bridge */ /* synthetic */ void doExecute(Api.AnyClient anyClient) throws RemoteException {
        doExecute((zzdd) anyClient);
    }

    @Override // com.google.android.gms.internal.cast.zzcy
    /* JADX INFO: renamed from: zza */
    public final void doExecute(zzdd zzddVar) throws RemoteException {
        zzddVar.zzs(new zzcx(this));
    }
}
