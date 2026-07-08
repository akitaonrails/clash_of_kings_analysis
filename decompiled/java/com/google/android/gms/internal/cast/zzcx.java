package com.google.android.gms.internal.cast;

import android.os.RemoteException;
import com.google.android.gms.common.api.Status;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzcx extends zzcv {
    final /* synthetic */ zzcy zza;

    protected zzcx(zzcy zzcyVar) {
        this.zza = zzcyVar;
    }

    @Override // com.google.android.gms.internal.cast.zzcv, com.google.android.gms.internal.cast.zzdf
    public final void zzd(int i) throws RemoteException {
        zzda.zza.d("onError: %d", Integer.valueOf(i));
        zzda.zzf(this.zza.zzc);
        this.zza.setResult(new zzcz(Status.RESULT_INTERNAL_ERROR));
    }

    @Override // com.google.android.gms.internal.cast.zzcv, com.google.android.gms.internal.cast.zzdf
    public final void zzf() throws RemoteException {
        zzda.zza.d("onDisconnected", new Object[0]);
        zzda.zzf(this.zza.zzc);
        this.zza.setResult(new zzcz(Status.RESULT_SUCCESS));
    }
}
