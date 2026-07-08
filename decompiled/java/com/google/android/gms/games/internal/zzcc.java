package com.google.android.gms.games.internal;

import android.os.Parcel;
import android.os.RemoteException;
import com.google.android.gms.internal.games.zzfr;

/* JADX INFO: compiled from: com.google.android.gms:play-services-games@@23.1.0 */
/* JADX INFO: loaded from: classes3.dex */
public abstract class zzcc extends com.google.android.gms.internal.games.zzb implements zzcd {
    public zzcc() {
        super("com.google.android.gms.games.internal.IGamesClient");
    }

    @Override // com.google.android.gms.internal.games.zzb
    protected final boolean zza(int i, Parcel parcel, Parcel parcel2, int i2) throws RemoteException {
        if (i != 1001) {
            return false;
        }
        zzfr zzfrVarZzb = zzb();
        parcel2.writeNoException();
        com.google.android.gms.internal.games.zzc.zze(parcel2, zzfrVarZzb);
        return true;
    }
}
