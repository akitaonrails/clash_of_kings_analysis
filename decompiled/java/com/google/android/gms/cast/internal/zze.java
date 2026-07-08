package com.google.android.gms.cast.internal;

import android.os.RemoteException;
import com.google.android.gms.common.api.internal.RemoteCall;
import com.google.android.gms.tasks.TaskCompletionSource;
import java.util.List;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes3.dex */
public final /* synthetic */ class zze implements RemoteCall {
    public final /* synthetic */ zzn zza;
    public final /* synthetic */ String[] zzb;
    public final /* synthetic */ String zzc;

    public /* synthetic */ zze(zzn zznVar, String[] strArr, String str, List list) {
        this.zza = zznVar;
        this.zzb = strArr;
        this.zzc = str;
    }

    /* JADX WARN: Multi-variable type inference failed */
    @Override // com.google.android.gms.common.api.internal.RemoteCall
    public final void accept(Object obj, Object obj2) throws RemoteException {
        zzn zznVar = this.zza;
        String[] strArr = this.zzb;
        String str = this.zzc;
        ((zzak) ((zzo) obj).getService()).zze(new zzj(zznVar, (TaskCompletionSource) obj2), strArr, str, null);
    }
}
