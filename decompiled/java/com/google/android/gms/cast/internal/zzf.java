package com.google.android.gms.cast.internal;

import android.os.RemoteException;
import com.google.android.gms.common.api.internal.RemoteCall;
import com.google.android.gms.tasks.TaskCompletionSource;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes3.dex */
public final /* synthetic */ class zzf implements RemoteCall {
    public final /* synthetic */ zzn zza;
    public final /* synthetic */ String[] zzb;

    public /* synthetic */ zzf(zzn zznVar, String[] strArr) {
        this.zza = zznVar;
        this.zzb = strArr;
    }

    /* JADX WARN: Multi-variable type inference failed */
    @Override // com.google.android.gms.common.api.internal.RemoteCall
    public final void accept(Object obj, Object obj2) throws RemoteException {
        zzn zznVar = this.zza;
        String[] strArr = this.zzb;
        ((zzak) ((zzo) obj).getService()).zzh(new zzl(zznVar, (TaskCompletionSource) obj2), strArr);
    }
}
