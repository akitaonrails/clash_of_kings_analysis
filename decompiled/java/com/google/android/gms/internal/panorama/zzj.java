package com.google.android.gms.internal.panorama;

import android.content.Context;
import android.net.Uri;
import android.os.RemoteException;
import com.google.android.gms.common.api.GoogleApiClient;

/* JADX INFO: loaded from: classes4.dex */
final class zzj extends zzm {
    private final /* synthetic */ Uri zzf;

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    zzj(zzi zziVar, GoogleApiClient googleApiClient, Uri uri) {
        super(googleApiClient);
        this.zzf = uri;
    }

    @Override // com.google.android.gms.internal.panorama.zzo
    protected final void zza(Context context, zzg zzgVar) throws RemoteException {
        zzgVar.zza(new zzn(this), this.zzf, null, false);
    }
}
