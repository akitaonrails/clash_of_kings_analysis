package com.google.android.gms.internal.nearby;

import android.os.IBinder;
import android.os.RemoteException;
import com.google.android.gms.common.api.Status;

/* JADX INFO: compiled from: com.google.android.gms:play-services-nearby@@18.4.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzcm extends zza implements zzco {
    zzcm(IBinder iBinder) {
        super(iBinder, "com.google.android.gms.nearby.exposurenotification.internal.IBooleanCallback");
    }

    @Override // com.google.android.gms.internal.nearby.zzco
    public final void zzb(Status status, boolean z) throws RemoteException {
        throw null;
    }
}
