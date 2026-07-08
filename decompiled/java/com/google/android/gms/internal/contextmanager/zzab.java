package com.google.android.gms.internal.contextmanager;

import android.os.RemoteException;
import com.google.android.gms.common.api.Api;
import com.google.android.gms.common.api.GoogleApiClient;
import com.google.android.gms.games.GamesActivityResultCodes;
import java.util.ArrayList;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
final class zzab extends zzch {
    final /* synthetic */ ArrayList zza;

    /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
    zzab(GoogleApiClient googleApiClient, int i, ArrayList arrayList) {
        super(googleApiClient);
        this.zza = arrayList;
    }

    @Override // com.google.android.gms.common.api.internal.BaseImplementation.ApiMethodImpl
    protected final /* bridge */ /* synthetic */ void doExecute(Api.AnyClient anyClient) throws RemoteException {
        ((zzcj) anyClient).zzp(this, new zzao(GamesActivityResultCodes.RESULT_LICENSE_FAILED, this.zza));
    }
}
