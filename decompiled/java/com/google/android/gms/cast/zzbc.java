package com.google.android.gms.cast;

import android.os.RemoteException;
import com.google.android.gms.common.api.internal.RemoteCall;
import com.google.android.gms.tasks.TaskCompletionSource;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes3.dex */
public final /* synthetic */ class zzbc implements RemoteCall {
    public final /* synthetic */ zzbt zza;
    public final /* synthetic */ boolean zzb;

    public /* synthetic */ zzbc(zzbt zzbtVar, boolean z) {
        this.zza = zzbtVar;
        this.zzb = z;
    }

    @Override // com.google.android.gms.common.api.internal.RemoteCall
    public final void accept(Object obj, Object obj2) throws RemoteException {
        this.zza.zzL(this.zzb, (com.google.android.gms.cast.internal.zzx) obj, (TaskCompletionSource) obj2);
    }
}
