package com.google.android.gms.internal.panorama;

import android.content.Intent;
import android.os.Bundle;
import android.os.Parcel;
import android.os.RemoteException;

/* JADX INFO: loaded from: classes4.dex */
public abstract class zzf extends zzb implements zze {
    public zzf() {
        super("com.google.android.gms.panorama.internal.IPanoramaCallbacks");
    }

    @Override // com.google.android.gms.internal.panorama.zzb
    protected final boolean dispatchTransaction(int i, Parcel parcel, Parcel parcel2, int i2) throws RemoteException {
        if (i != 1) {
            return false;
        }
        zza(parcel.readInt(), (Bundle) zzc.zza(parcel, Bundle.CREATOR), parcel.readInt(), (Intent) zzc.zza(parcel, Intent.CREATOR));
        parcel2.writeNoException();
        return true;
    }
}
